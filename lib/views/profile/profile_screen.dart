import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/profile_provider.dart';
import '../../providers/proposal_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../core/network/api_endpoints.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final String userId;

  const ProfileScreen({super.key, required this.userId});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final FutureProvider<Map<String, dynamic>> _profileDetailsProvider;

  @override
  void initState() {
    super.initState();
    // Fetch profile dynamically
    _profileDetailsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
      return await ref.read(profileServiceProvider).getProfileById(widget.userId);
    });
  }



  @override
  Widget build(BuildContext context) {
    final detailsAsync = ref.watch(_profileDetailsProvider);

    return detailsAsync.when(
      data: (data) {
        final user = data['user'];
        final profile = data['profile'];
        final disability = data['disability'];
        final preferences = data['preferences'];
        final privacy = data['privacy'];
        final isLiked = data['isLiked'] ?? false;
        final hasLikedMe = data['hasLikedMe'] ?? false;
        final isProposed = data['isProposed'] ?? false;

        final fullName = user.fullName;
        final initials = fullName.isNotEmpty ? fullName.substring(0, 2).toUpperCase() : 'AK';

        return Scaffold(
          body: Stack(
            children: [
              // Scrollable Details
              CustomScrollView(
                slivers: [
                  // App Bar Hero Photo (matches specs)
                  SliverAppBar(
                    expandedHeight: 350.0,
                    pinned: true,
                    backgroundColor: AppColors.primary,
                    flexibleSpace: FlexibleSpaceBar(
                      background: profile?.profilePicture != null && profile.profilePicture.isNotEmpty
                          ? Image.network(
                              '${ApiEndpoints.serverUrl}${profile.profilePicture}',
                              fit: BoxFit.cover,
                            )
                          : Container(
                              color: AppColors.secondary.withValues(alpha: 0.5),
                              child: Center(
                                child: Text(
                                  initials,
                                  style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ),
                            ),
                    ),
                  ),

                  // Profile Contents
                  SliverList(
                    delegate: SliverChildListDelegate([
                      Padding(
                        padding: const EdgeInsets.all(AppSizes.p20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Basic Information Header
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        fullName,
                                        style: const TextStyle(
                                          fontSize: AppSizes.f24,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${profile?.age ?? 25} • ${profile?.city ?? "Unknown"}, ${profile?.country ?? "Unknown"}',
                                        style: const TextStyle(fontSize: AppSizes.f16, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                if (user.verificationStatus == 'Verified')
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.p8, vertical: AppSizes.p4),
                                    decoration: BoxDecoration(
                                      color: AppColors.verifiedBg,
                                      borderRadius: BorderRadius.circular(AppSizes.rFull),
                                    ),
                                    child: const Row(
                                      children: [
                                        Icon(Icons.check_circle, color: AppColors.verifiedText, size: 16),
                                        SizedBox(width: 4),
                                        Text('Verified', style: TextStyle(fontSize: 12, color: AppColors.verifiedText, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSizes.p16),
                            const Divider(),
                            
                            // Work and Education
                            _buildSectionHeader('Education & Profession 🎓'),
                            _buildInfoRow(Icons.school_outlined, 'Education: ${profile?.education ?? "Graduate"}'),
                            _buildInfoRow(Icons.work_outline, 'Profession: ${profile?.profession ?? "Teacher"}'),
                            _buildInfoRow(Icons.height, 'Height: ${profile?.height ?? "5'6\""}'),
                            _buildInfoRow(Icons.translate, 'Languages: ${(profile?.languagesSpoken as List?)?.join(', ') ?? "English, Urdu"}'),
                            const SizedBox(height: AppSizes.p16),
                            const Divider(),

                            // Disability / Access Parameters (empowering layout specs)
                            _buildSectionHeader('Ability Info & Support ♿'),
                            if (disability != null) ...[
                              _buildInfoRow(Icons.accessibility_new_outlined, 'Category: ${(disability.disabilityCategory as List).join(', ')}'),
                              _buildInfoRow(Icons.accessible_forward, 'Wheelchair User: ${disability.wheelchairUser ? "Yes" : "No"}'),
                              _buildInfoRow(Icons.home_work_outlined, 'Independent Living: ${disability.independentLiving ? "Yes" : "No"}'),
                              if (disability.disabilityDescription.isNotEmpty)
                                _buildInfoRow(Icons.description_outlined, 'Description: ${disability.disabilityDescription}'),
                            ] else
                              const Text('Not specified.', style: TextStyle(color: AppColors.textSecondary)),
                            const SizedBox(height: AppSizes.p16),
                            const Divider(),

                            // About Me & Story
                            _buildSectionHeader('About Me ✨'),
                            Text(
                              profile?.aboutMe ?? 'No description provided.',
                              style: const TextStyle(fontSize: AppSizes.f16, color: AppColors.textPrimary, height: 1.5),
                            ),
                            const SizedBox(height: AppSizes.p16),
                            const Divider(),

                            _buildSectionHeader('My Story 📖'),
                            Text(
                              profile?.myStory ?? 'No story provided.',
                              style: const TextStyle(fontSize: AppSizes.f16, color: AppColors.textPrimary, height: 1.5),
                            ),
                            const SizedBox(height: AppSizes.p16),
                            const Divider(),

                            // Partner Preferences
                            _buildSectionHeader('Partner Preferences 🎯'),
                            if (preferences != null) ...[
                              _buildInfoRow(Icons.calendar_month_outlined, 'Age: ${preferences.minAge} - ${preferences.maxAge} years'),
                              _buildInfoRow(Icons.location_on_outlined, 'Preferred Location: ${preferences.preferredCity}, ${preferences.preferredCountry}'),
                              _buildInfoRow(Icons.church_outlined, 'Religion: ${preferences.religionPreference}'),
                              _buildInfoRow(Icons.accessible_rounded, 'Ability open to: ${(preferences.disabilityPreference as List).join(', ')}'),
                              const SizedBox(height: 8),
                              Text('Important Qualities:\n"${preferences.importantQualities}"'),
                            ] else
                              const Text('No preferences stated.', style: TextStyle(color: AppColors.textSecondary)),
                            
                            // Bottom spacing padding for action bar overlap
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ]),
                  ),
                ],
              ),

              // Fixed Bottom Action Bar
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(AppSizes.p16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      // Send Request / Sent / Accept Request Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final isMatched = data['isMatched'] ?? false;
                            final conversationId = data['conversationId'];
                            if (isMatched) {
                              if (conversationId != null) {
                                Navigator.pushNamed(
                                  context, 
                                  RouteNames.chatRoom,
                                  arguments: {
                                    'conversationId': conversationId,
                                    'recipientId': data['user']['_id'],
                                    'recipientName': data['user']['fullName'],
                                    'recipientPhoto': data['profile']['profilePicture'] ?? '',
                                  }
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Chat is not available yet. Try refreshing.'))
                                );
                              }
                            } else if (hasLikedMe) {
                              final id = data['requestToMeId'];
                              if (id != null) {
                                final success = await ref.read(proposalInboxProvider.notifier).respondToProposal(proposalId: id, status: 'Accepted');
                                if (success && context.mounted) {
                                  Helpers.showSnackBar(context, 'Request Accepted! 💖');
                                  ref.invalidate(_profileDetailsProvider);
                                }
                              }
                            } else if (isLiked) {
                              // Already sent — confirm cancel
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.r12)),
                                  title: const Text('Cancel Request?', style: TextStyle(fontWeight: FontWeight.bold)),
                                  content: const Text('Are you sure you want to cancel this request? It will be removed from the other user as well.'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, false),
                                      child: const Text('No', style: TextStyle(color: AppColors.textSecondary)),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Yes, Cancel', style: TextStyle(color: AppColors.rejectedText, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                try {
                                  await ref.read(profileServiceProvider).cancelInterest(widget.userId);
                                  if (context.mounted) {
                                    Helpers.showSnackBar(context, 'Request cancelled');
                                  }
                                  ref.invalidate(_profileDetailsProvider);
                                } catch (e) {
                                  if (context.mounted) {
                                    Helpers.showSnackBar(context, e.toString().replaceAll('Exception: ', ''), isError: true);
                                  }
                                }
                              }
                            } else {
                              // Send new request
                              try {
                                await ref.read(profileServiceProvider).expressInterest(widget.userId);
                                if (context.mounted) {
                                  Helpers.showSnackBar(context, 'Request sent! ❤️');
                                }
                                ref.invalidate(_profileDetailsProvider);
                              } catch (e) {
                                if (context.mounted) {
                                  Helpers.showSnackBar(context, e.toString().replaceAll('Exception: ', ''), isError: true);
                                }
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: (data['isMatched'] == true) || hasLikedMe ? AppColors.primary : (isLiked ? Colors.grey.shade100 : AppColors.primary),
                            foregroundColor: (data['isMatched'] == true) || hasLikedMe ? Colors.white : (isLiked ? AppColors.textPrimary : Colors.white),
                            minimumSize: const Size(120, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.r12)),
                            side: isLiked && !hasLikedMe && (data['isMatched'] != true) ? BorderSide(color: Colors.grey.shade300) : BorderSide.none,
                          ),
                          icon: Icon(
                            (data['isMatched'] == true) ? Icons.chat_bubble_outline_rounded : (hasLikedMe ? Icons.mail_rounded : (isLiked ? Icons.check_circle : Icons.favorite_border_rounded)),
                            color: (data['isMatched'] == true) || hasLikedMe ? Colors.white : (isLiked ? Colors.teal : Colors.white),
                          ),
                          label: Text(
                            (data['isMatched'] == true) ? 'Message' : (hasLikedMe ? 'Accept Request' : (isLiked ? 'Sent' : 'Send Request')),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: (data['isMatched'] == true) || hasLikedMe ? Colors.white : (isLiked ? AppColors.textPrimary : Colors.white),
                            ),
                          ),
                        ),
                      ),
                      if (data['isMatched'] != true) ...[
                        const SizedBox(width: AppSizes.p12),

                        // Proposal Button
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: isProposed
                                ? null
                                : () async {
                                    await Navigator.pushNamed(
                                      context,
                                      RouteNames.sendProposal,
                                      arguments: {
                                        'receiverId': widget.userId,
                                        'receiverName': fullName,
                                      },
                                    );
                                    // Refresh after returning from send proposal screen
                                    ref.invalidate(_profileDetailsProvider);
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              minimumSize: const Size(120, 50),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.r12)),
                            ),
                            icon: const Icon(Icons.mail_outline_rounded, color: Colors.white),
                            label: Text(isProposed ? 'Proposal Sent' : 'Send Proposal', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                      const SizedBox(width: AppSizes.p12),

                      // Contact details button
                      ElevatedButton(
                        onPressed: () {
                          if (privacy != null && privacy.hideContactDetails) {
                            Helpers.showSnackBar(
                              context,
                              'Contact details hidden. Send a Proposal instead of direct contact.',
                              isError: false,
                            );
                          } else {
                            showModalBottomSheet(
                              context: context,
                              builder: (ctx) => Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Contact Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 16),
                                    ListTile(
                                      leading: const Icon(Icons.email_outlined, color: AppColors.primary),
                                      title: const Text('Email Address'),
                                      subtitle: Text(user.email == 'Hidden' ? 'Hidden by user' : user.email),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.phone_android_outlined, color: AppColors.primary),
                                      title: const Text('Mobile Number'),
                                      subtitle: Text(user.mobileNumber == 'Hidden' ? 'Hidden by user' : user.mobileNumber),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary, width: 1.5),
                          minimumSize: const Size(80, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.r12)),
                        ),
                        child: const Icon(Icons.phone),
                      ),
                    ],
                  ),
                ),
              )
            ],
          ),
        );
      },
      loading: () => const Scaffold(body: LoadingWidget(message: 'Loading detailed profile...')),
      error: (err, _) => Scaffold(
        body: CustomErrorWidget(
          message: err.toString(),
          onRetry: () => ref.refresh(_profileDetailsProvider),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.p12, bottom: AppSizes.p12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: AppSizes.f18,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.p8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: AppSizes.p12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: AppSizes.f16, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
