import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import '../services/chat_service.dart';
import '../models/message_model.dart';

// 1. Chat Service Provider
final chatServiceProvider = Provider<ChatService>((ref) {
  return ChatService(ref.watch(apiClientProvider));
});

// 2. Active Conversations List Provider
class ConversationListNotifier
    extends StateNotifier<AsyncValue<List<ConversationModel>>> {
  final ChatService _chatService;

  ConversationListNotifier(this._chatService)
      : super(const AsyncValue.loading()) {
    fetchConversations();
  }

  Future<void> fetchConversations() async {
    state = const AsyncValue.loading();
    try {
      final list = await _chatService.getConversations();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final conversationListProvider = StateNotifierProvider<ConversationListNotifier,
    AsyncValue<List<ConversationModel>>>((ref) {
  return ConversationListNotifier(ref.watch(chatServiceProvider));
});

final totalUnreadMessagesProvider = Provider<int>((ref) {
  final asyncConversations = ref.watch(conversationListProvider);
  return asyncConversations.maybeWhen(
    data: (list) => list.fold(0, (sum, conv) => sum + conv.unreadCount),
    orElse: () => 0,
  );
});

// 3. Current Active Chat Room State Class
class ActiveChatState {
  final List<MessageModel> messages;
  final bool isLoading;
  final String? error;

  ActiveChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
  });

  ActiveChatState copyWith({
    List<MessageModel>? messages,
    bool? isLoading,
    String? error,
  }) {
    return ActiveChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// 4. Current Active Chat Room Notifier
class ActiveChatNotifier extends StateNotifier<ActiveChatState> {
  final ChatService _chatService;
  final Ref _ref;
  String? _currentConversationId;

  ActiveChatNotifier(this._chatService, this._ref) : super(ActiveChatState());

  // Load chat room messages & start Socket connectivity
  Future<void> enterChatRoom(String conversationId) async {
    _currentConversationId = conversationId;
    state = state.copyWith(isLoading: true);

    try {
      // Fetch historic messages
      final history = await _chatService.getMessages(conversationId);
      state = ActiveChatState(messages: history, isLoading: false);

      // Connect socket with callback
      _chatService.initSocket(conversationId, (MessageModel newMessage) {
        if (!mounted) return;
        // Only append if it belongs to current active chat
        if (_currentConversationId == conversationId) {
          final isDuplicate = state.messages.any((m) =>
              m.id == newMessage.id ||
              (m.id.startsWith('temp_') &&
                  m.messageText == newMessage.messageText &&
                  m.senderId == newMessage.senderId));

          if (!isDuplicate) {
            state = state.copyWith(
              messages: [...state.messages, newMessage],
            );
          } else {
            // Replace the temp message with the real one from the server
            final updatedMessages = state.messages
                .map((m) => (m.id.startsWith('temp_') &&
                        m.messageText == newMessage.messageText &&
                        m.senderId == newMessage.senderId)
                    ? newMessage
                    : m)
                .toList();
            state = state.copyWith(messages: updatedMessages);
          }
        }
      }, onMessagesRead: (data) {
        if (!mounted) return;
        if (_currentConversationId == conversationId) {
          final readerId = data['readerId'];
          final updatedMessages = state.messages.map((m) {
            if (m.senderId != readerId) {
              return m.copyWith(readStatus: true);
            }
            return m;
          }).toList();
          state = state.copyWith(messages: updatedMessages);
        }
      });
    } catch (e) {
      if (mounted) {
        state = state.copyWith(error: e.toString(), isLoading: false);
      }
    }
  }

  // Send a message
  void sendMessage(
      {required String senderId, required String text, String type = 'Text'}) {
    if (_currentConversationId == null) return;

    // Optimistic update: Show message instantly in UI
    final optimisticMsg = MessageModel(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: _currentConversationId!,
      senderId: senderId,
      messageText: text,
      messageType: type,
      readStatus: false,
      createdDate: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, optimisticMsg],
    );

    final conversations = _ref.read(conversationListProvider).value;
    if (conversations != null) {
      final updatedConversations = conversations.map((conversation) {
        if (conversation.id != _currentConversationId) return conversation;
        return conversation.copyWith(
          lastMessage: text,
          lastMessageTime: optimisticMsg.createdDate,
          lastMessageSenderId: senderId,
          unreadCount: 0,
        );
      }).toList()
        ..sort((first, second) =>
            second.lastMessageTime.compareTo(first.lastMessageTime));
      _ref.read(conversationListProvider.notifier).state =
          AsyncValue.data(updatedConversations);
    }

    _chatService.sendSocketMessage(
      conversationId: _currentConversationId!,
      senderId: senderId,
      messageText: text,
      type: type,
    );
  }

  // Exit room
  void leaveChatRoom() {
    _currentConversationId = null;
    _chatService.disconnectSocket();
    state = ActiveChatState();
  }

  // Mark current conversation messages as read
  Future<void> markAsRead() async {
    if (_currentConversationId == null) return;
    await _chatService.markMessagesRead(_currentConversationId!);

    // Clear unread count locally for this conversation
    final conversations = _ref.read(conversationListProvider).value;
    if (conversations != null) {
      final updatedList = conversations.map((conv) {
        if (conv.id == _currentConversationId) {
          return conv.copyWith(unreadCount: 0);
        }
        return conv;
      }).toList();
      _ref.read(conversationListProvider.notifier).state =
          AsyncValue.data(updatedList);
    }
  }

  @override
  void dispose() {
    leaveChatRoom();
    super.dispose();
  }
}

final activeChatProvider =
    StateNotifierProvider<ActiveChatNotifier, ActiveChatState>((ref) {
  return ActiveChatNotifier(ref.watch(chatServiceProvider), ref);
});
