import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/formatters.dart';
import '../../providers/chat_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../core/network/api_endpoints.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsAsync = ref.watch(conversationListProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Chats', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(conversationListProvider.notifier).fetchConversations(),
          child: conversationsAsync.when(
            data: (conversations) {
              if (conversations.isEmpty) {
                return ListView(
                  children: [
                    SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                    const Center(
                      child: Column(
                        children: [
                          Icon(Icons.chat_bubble_outline_rounded, size: 64, color: AppColors.textSecondary),
                          SizedBox(height: 16),
                          Text('No active conversations yet.', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
                          SizedBox(height: 8),
                          Text('Send proposals and accept requests to start chats.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(AppSizes.p16),
                itemCount: conversations.length,
                itemBuilder: (context, index) {
                  final conv = conversations[index];
                  final initials = conv.recipientName.isNotEmpty ? conv.recipientName.substring(0, 2).toUpperCase() : 'US';

                  return Card(
                    margin: const EdgeInsets.only(bottom: AppSizes.p12),
                    child: ListTile(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          RouteNames.chatRoom,
                          arguments: {
                            'conversationId': conv.id,
                            'recipientId': conv.recipientId,
                            'recipientName': conv.recipientName,
                            'recipientPhoto': conv.recipientPhoto,
                          },
                        ).then((_) {
                          // Refresh lists when coming back
                          ref.read(conversationListProvider.notifier).fetchConversations();
                        });
                      },
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                        backgroundImage: conv.recipientPhoto.isNotEmpty
                            ? NetworkImage('${ApiEndpoints.serverUrl}${conv.recipientPhoto}')
                            : null,
                        child: conv.recipientPhoto.isEmpty
                            ? Text(initials, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold))
                            : null,
                      ),
                      title: Row(
                        children: [
                          Text(conv.recipientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          if (conv.verificationStatus == 'Verified') ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.all(1.5),
                              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.verifiedBg),
                              child: const Icon(Icons.check, color: AppColors.verifiedText, size: 10),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Text(
                        conv.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      trailing: Text(
                        Formatters.timeAgo(conv.lastMessageTime),
                        style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const LoadingWidget(message: 'Loading conversations...'),
            error: (err, _) => CustomErrorWidget(
              message: err.toString(),
              onRetry: () => ref.read(conversationListProvider.notifier).fetchConversations(),
            ),
          ),
        ),
      ),
    );
  }
}
