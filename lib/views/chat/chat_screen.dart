import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/loading_widget.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/utils/helpers.dart';
import 'dart:async';

class ChatScreen extends ConsumerStatefulWidget {
  final String conversationId;
  final String recipientId;
  final String recipientName;
  final String recipientPhoto;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.recipientId,
    required this.recipientName,
    required this.recipientPhoto,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Load historical sync and open Socket room connection
    Future.microtask(() {
      ref
          .read(activeChatProvider.notifier)
          .enterChatRoom(widget.conversationId)
          .then((_) {
        // Mark messages as read immediately when entering
        ref.read(activeChatProvider.notifier).markAsRead();
      });
    });

    // Refresh UI every minute for real-time "Seen" timestamps
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    // Safely exit chat room to clean up Socket connections
    ref.read(activeChatProvider.notifier).leaveChatRoom();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 60.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _handleSend() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final myUser = ref.read(authProvider).user;
    if (myUser == null) return;

    ref.read(activeChatProvider.notifier).sendMessage(
          senderId: myUser.id,
          text: text,
        );

    _messageController.clear();
    // Delay scroll slightly to wait for layout rebuild
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(activeChatProvider);
    final myUser = ref.watch(authProvider).user;
    final initials = widget.recipientName.isNotEmpty
        ? widget.recipientName.substring(0, 2).toUpperCase()
        : 'US';

    // Auto-scroll when new messages land
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (chatState.messages.isNotEmpty) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pushReplacementNamed(RouteNames.home);
            }
          },
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              backgroundImage: widget.recipientPhoto.isNotEmpty
                  ? NetworkImage(
                      '${ApiEndpoints.serverUrl}${widget.recipientPhoto}')
                  : null,
              child: widget.recipientPhoto.isEmpty
                  ? Text(initials,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold))
                  : null,
            ),
            const SizedBox(width: AppSizes.p8),
            Text(widget.recipientName,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Messages list area
            Expanded(
              child: chatState.isLoading
                  ? const LoadingWidget(message: 'Loading chat room...')
                  : chatState.messages.isEmpty
                      ? Center(
                          child: Text(
                            'Say hello to ${widget.recipientName}! 👋',
                            style:
                                const TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(AppSizes.p16),
                          itemCount: chatState.messages.length,
                          itemBuilder: (context, index) {
                            final msg = chatState.messages[index];
                            final isMe = msg.senderId == myUser?.id;

                            return Align(
                              alignment: isMe
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Column(
                                crossAxisAlignment: isMe
                                    ? CrossAxisAlignment.end
                                    : CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    constraints: BoxConstraints(
                                        maxWidth:
                                            MediaQuery.of(context).size.width *
                                                0.75),
                                    margin: const EdgeInsets.only(
                                        bottom: AppSizes.p4),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: AppSizes.p16,
                                        vertical: AppSizes.p12),
                                    decoration: BoxDecoration(
                                      gradient: isMe
                                          ? AppColors.primaryGradient
                                          : null,
                                      color:
                                          isMe ? null : const Color(0xFFEEEEF0),
                                      borderRadius: BorderRadius.only(
                                        topLeft:
                                            const Radius.circular(AppSizes.r16),
                                        topRight:
                                            const Radius.circular(AppSizes.r16),
                                        bottomLeft: isMe
                                            ? const Radius.circular(
                                                AppSizes.r16)
                                            : Radius.zero,
                                        bottomRight: isMe
                                            ? Radius.zero
                                            : const Radius.circular(
                                                AppSizes.r16),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: isMe
                                          ? CrossAxisAlignment.end
                                          : CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          msg.messageText,
                                          style: TextStyle(
                                            color: isMe
                                                ? Colors.white
                                                : AppColors.textPrimary,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          Formatters.formatTime(
                                              msg.createdDate),
                                          style: TextStyle(
                                            color: isMe
                                                ? Colors.white60
                                                : AppColors.textSecondary,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isMe &&
                                      index == chatState.messages.length - 1 &&
                                      msg.readStatus)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          right: 8.0, bottom: 8.0),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.done_all,
                                              size: 14,
                                              color: AppColors.primary),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Seen ${Helpers.getTimeAgo(msg.createdDate)}',
                                            style: const TextStyle(
                                                fontSize: 10,
                                                color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
            ),

            // Input Controls bar
            Container(
              padding: const EdgeInsets.all(AppSizes.p12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _messageController,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSizes.rFull),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onFieldSubmitted: (_) => _handleSend(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.primaryGradient,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 20),
                      onPressed: _handleSend,
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
