import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../core/network/api_client.dart';
import '../core/network/api_endpoints.dart';
import '../core/network/token_store.dart';
import '../models/message_model.dart';

class ChatService {
  final ApiClient _apiClient;
  IO.Socket? _socket;

  ChatService(this._apiClient);

  // Initialize socket connection
  void initSocket(
      String conversationId, Function(MessageModel) onMessageReceived,
      {Function(Map<String, dynamic>)? onMessagesRead}) {
    if (_socket != null) {
      _socket?.disconnect();
      _socket?.dispose();
    }

    _socket = IO.io(
      ApiEndpoints.socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': TokenStore.token})
          .enableAutoConnect()
          .enableForceNewConnection() // Fix socket caching issues
          .build(),
    );

    _socket?.onConnect((_) {
      print('Socket Connected to Server');
      // Join conversation room
      _socket?.emit('join', {'conversationId': conversationId});
    });

    if (_socket?.connected == true) {
      print('Socket already connected, joining room');
      _socket?.emit('join', {'conversationId': conversationId});
    }

    // Handle receiving messages in real-time
    _socket?.on('message', (data) {
      if (data != null) {
        final message = MessageModel.fromJson(data);
        onMessageReceived(message);
      }
    });

    // Handle read receipts
    _socket?.on('messagesRead', (data) {
      if (data != null && onMessagesRead != null) {
        onMessagesRead(data);
      }
    });

    _socket?.onDisconnect((_) => print('Socket Disconnected'));
    _socket?.onConnectError((err) => print('Socket Connect Error: $err'));
  }

  // Send a real-time message through the socket connection
  void sendSocketMessage({
    required String conversationId,
    required String senderId,
    required String messageText,
    String type = 'Text',
  }) {
    _socket?.emit('sendMessage', {
      'conversationId': conversationId,
      'senderId': senderId,
      'messageText': messageText,
      'messageType': type,
    });
  }

  // Close socket session
  void disconnectSocket() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  // Get active conversations list
  Future<List<ConversationModel>> getConversations() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.conversations);
      final List list = response.data['data'] ?? [];
      return list.map((item) => ConversationModel.fromJson(item)).toList();
    } catch (e) {
      rethrow;
    }
  }

  // Get historic messages for room
  Future<List<MessageModel>> getMessages(String conversationId) async {
    try {
      final response =
          await _apiClient.get(ApiEndpoints.messages(conversationId));
      final List list = response.data['data'] ?? [];
      return list.map((item) => MessageModel.fromJson(item)).toList();
    } catch (e) {
      rethrow;
    }
  }

  // Mark all messages as read
  Future<void> markMessagesRead(String conversationId) async {
    try {
      await _apiClient.put('${ApiEndpoints.messages(conversationId)}/read');
    } catch (e) {
      print('Failed to mark messages as read: $e');
    }
  }
}
