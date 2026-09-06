import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/helpers.dart';
import '../../models/proposal_model.dart';
import '../../providers/proposal_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/loading_widget.dart';
import '../../core/network/api_endpoints.dart';
import '../../providers/profile_provider.dart';

class ProposalInboxScreen extends ConsumerStatefulWidget {
  final int initialTabIndex;
  const ProposalInboxScreen({super.key, this.initialTabIndex = 0});

  @override
  ConsumerState<ProposalInboxScreen> createState() =>
      _ProposalInboxScreenState();
}

class _ProposalInboxScreenState extends ConsumerState<ProposalInboxScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
        length: 2, vsync: this, initialIndex: widget.initialTabIndex);
  }

  @override
  void didUpdateWidget(ProposalInboxScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTabIndex != oldWidget.initialTabIndex) {
      _tabController.animateTo(widget.initialTabIndex);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _respond(String proposalId, String status) async {
    final success =
        await ref.read(proposalInboxProvider.notifier).respondToProposal(
              proposalId: proposalId,
              status: status,
            );

    if (success && mounted) {
      Helpers.showSnackBar(
          context, 'Proposal ${status.toLowerCase()} successfully!');
    } else if (mounted) {
      final error =
          ref.read(proposalInboxProvider).error ?? 'Failed to respond';
      Helpers.showSnackBar(context, error, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final proposalInbox = ref.watch(proposalInboxProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Proposal Inbox',
            style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Received'),
            Tab(text: 'Sent'),
          ],
        ),
      ),
      body: SafeArea(
        child: proposalInbox.isLoading
            ? const LoadingWidget(message: 'Loading proposals...')
            : TabBarView(
                controller: _tabController,
                children: [
                  // Received Proposals
                  RefreshIndicator(
                    onRefresh: () =>
                        ref.read(proposalInboxProvider.notifier).fetchInbox(),
                    child: _buildProposalsList(proposalInbox.received,
                        isReceived: true),
                  ),

                  // Sent Proposals
                  RefreshIndicator(
                    onRefresh: () =>
                        ref.read(proposalInboxProvider.notifier).fetchInbox(),
                    child: _buildProposalsList(proposalInbox.sent,
                        isReceived: false),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildProposalsList(List<ProposalModel> proposals,
      {required bool isReceived}) {
    if (proposals.isEmpty) {
      return ListView(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.25),
          const Center(
            child: Column(
              children: [
                Icon(Icons.mail_outline_rounded,
                    size: 64, color: AppColors.textSecondary),
                SizedBox(height: 16),
                Text('No proposals in this folder.',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 16)),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSizes.p24),
      itemCount: proposals.length,
      itemBuilder: (context, index) {
        final prop = proposals[index];
        final otherName = isReceived ? prop.senderName : prop.receiverName;
        final initials = otherName.isNotEmpty
            ? otherName.substring(0, 2).toUpperCase()
            : 'AK';

        Color badgeColor = AppColors.pendingBg;
        Color badgeTextColor = AppColors.pendingText;

        if (prop.status == 'Accepted') {
          badgeColor = AppColors.verifiedBg;
          badgeTextColor = AppColors.verifiedText;
        } else if (prop.status == 'Rejected') {
          badgeColor = AppColors.rejectedBg;
          badgeTextColor = AppColors.rejectedText;
        }

        return Card(
          margin: const EdgeInsets.only(bottom: AppSizes.p16),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.p16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Small photo/initials preview
                    CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      backgroundImage: prop.profilePicture.isNotEmpty
                          ? NetworkImage(
                              '${ApiEndpoints.serverUrl}${prop.profilePicture}')
                          : null,
                      child: prop.profilePicture.isEmpty
                          ? Text(initials,
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold))
                          : null,
                    ),
                    const SizedBox(width: AppSizes.p12),

                    // Name and Date
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              otherName.isNotEmpty ? otherName : 'Unknown User',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(
                            Formatters.timeAgo(prop.createdDate),
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),

                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(AppSizes.r8),
                      ),
                      child: Text(
                        prop.status,
                        style: TextStyle(
                            color: badgeTextColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p16),

                // Proposal Message
                Text(
                  prop.proposalMessage,
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.textPrimary, height: 1.4),
                ),
                const SizedBox(height: AppSizes.p16),

                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, RouteNames.profile,
                            arguments:
                                isReceived ? prop.senderId : prop.receiverId);
                      },
                      child: const Text('View Profile',
                          style: TextStyle(color: AppColors.textSecondary)),
                    ),
                    if (isReceived && prop.status == 'Pending') ...[
                      const SizedBox(width: AppSizes.p8),
                      OutlinedButton(
                        onPressed: () => _respond(prop.id, 'Rejected'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.rejectedText,
                          side: const BorderSide(color: AppColors.rejectedBg),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppSizes.r8)),
                        ),
                        child: const Text('Reject'),
                      ),
                      const SizedBox(width: AppSizes.p8),
                      ElevatedButton(
                        onPressed: () => _respond(prop.id, 'Accepted'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppSizes.r8)),
                        ),
                        child: const Text('Accept'),
                      ),
                    ],
                    if (prop.status == 'Accepted') ...[
                      const SizedBox(width: AppSizes.p8),
                      ElevatedButton.icon(
                        onPressed: () {
                          if (prop.conversationId != null) {
                            Navigator.pushNamed(context, RouteNames.chatRoom,
                                arguments: {
                                  'conversationId': prop.conversationId,
                                  'recipientId': isReceived
                                      ? prop.senderId
                                      : prop.receiverId,
                                  'recipientName': isReceived
                                      ? prop.senderName
                                      : prop.receiverName,
                                  'recipientPhoto': prop.profilePicture,
                                });
                          } else {
                            Helpers.showSnackBar(
                              context,
                              'Chat is not available yet. Try refreshing.',
                              isError: true,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppSizes.r8)),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline_rounded,
                            size: 16),
                        label: const Text('Message'),
                      ),
                    ],
                    if (!isReceived &&
                        (prop.status == 'Pending' ||
                            prop.status == 'Request')) ...[
                      const SizedBox(width: AppSizes.p8),
                      OutlinedButton(
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Cancel Request?',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              content: const Text(
                                  'Are you sure you want to cancel this request?'),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppSizes.r12)),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('No')),
                                TextButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Yes, Cancel',
                                        style: TextStyle(
                                            color: AppColors.rejectedText,
                                            fontWeight: FontWeight.bold))),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            if (prop.status == 'Request') {
                              // Cancel interest request
                              try {
                                await ref
                                    .read(profileServiceProvider)
                                    .cancelInterest(prop.receiverId);
                                ref
                                    .read(proposalInboxProvider.notifier)
                                    .fetchInbox();
                                if (context.mounted) {
                                  Helpers.showSnackBar(
                                      context, 'Request cancelled');
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  Helpers.showSnackBar(context, e.toString(),
                                      isError: true);
                                }
                              }
                            } else {
                              // Withdraw proposal
                              final success = await ref
                                  .read(proposalInboxProvider.notifier)
                                  .withdrawProposal(proposalId: prop.id);
                              if (success && context.mounted) {
                                Helpers.showSnackBar(
                                    context, 'Proposal withdrawn');
                              }
                            }
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.rejectedText,
                          side: const BorderSide(color: AppColors.rejectedBg),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppSizes.r8)),
                        ),
                        child: Text(prop.status == 'Request'
                            ? 'Cancel Request'
                            : 'Withdraw Proposal'),
                      ),
                    ],
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
