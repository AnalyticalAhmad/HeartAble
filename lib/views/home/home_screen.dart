import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/proposal_provider.dart';
import '../../routes/app_routes.dart';
import '../../routes/route_names.dart';
import '../../widgets/error_widget.dart';
import '../../models/profile_model.dart';
import 'widgets/profile_card.dart';

// Import target sub-views for bottom bar swaps
import '../search/search_screen.dart';
import '../proposals/proposal_inbox_screen.dart';
import '../chat/chat_list_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../onboarding/lifestyle_personality_screen.dart';
import '../profile/personal_story_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentTabIndex = 0;

  // Swappable view tabs
  late final List<Widget> _views;

  @override
  void initState() {
    super.initState();
    _views = [
      const SuggestedMatchesFeed(),
      const SearchScreen(),
      const ProposalInboxScreen(),
      const ChatListScreen(),
      const EditProfileScreen(),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authProvider).user;
      if (user != null) {
        ref.read(proposalInboxProvider.notifier).fetchInbox();
        ref.read(proposalInboxProvider.notifier).initRealTimeUpdates(
          user.id,
          onProfileUpdate: () {
            ref.read(currentProfileProvider.notifier).loadCurrentProfile();
          }
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentTabIndex,
        children: _views,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTabIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        onTap: (index) {
          setState(() {
            _currentTabIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_outline_rounded), label: 'Matches'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline_rounded), label: 'Chat'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}

// Sub-widget: Suggested Match Feed tab
class SuggestedMatchesFeed extends ConsumerWidget {
  const SuggestedMatchesFeed({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final suggestedMatches = ref.watch(suggestedMatchesProvider);
    final proposalInboxState = ref.watch(proposalInboxProvider);
    
    final int newRequestsCount = proposalInboxState.received.length;
    final int verifiedCount = suggestedMatches.value?.where((match) {
      final profile = match['profile'] as ProfileModel?;
      return profile?.isVerified == true;
    }).length ?? 0;
    
    final String fullName = authState.user?.fullName.split(' ').first ?? 'User';

    final profileState = ref.watch(currentProfileProvider);
    final String? photoPath = profileState.profile?.profilePicture;
    final String photoUrl = (photoPath != null && photoPath.isNotEmpty)
        ? '${ApiEndpoints.serverUrl}$photoPath'
        : '';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            // Profile Picture Avatar
            CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
              child: photoUrl.isEmpty
                  ? Text(
                      fullName.substring(0, 1).toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                    )
                  : null,
            ),
            const SizedBox(width: AppSizes.p12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Assalam-o-Alaikum 🌸',
                  style: TextStyle(fontSize: AppSizes.f12, color: AppColors.textSecondary),
                ),
                Text(
                  fullName,
                  style: const TextStyle(fontSize: AppSizes.f16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ],
            )
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
            onPressed: () {
              // Notification details triggered
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(currentProfileProvider.notifier).loadCurrentProfile();
          await ref.read(suggestedMatchesProvider.notifier).loadSuggestions();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSizes.p8),
              
              // Profile Progress Completeness Container
              Builder(
                builder: (context) {
                  final bool isVerified = profileState.profile?.isVerified == true;
                  final bool hasLifestyle = (profileState.profile?.familyValues.isNotEmpty == true) || (profileState.profile?.interests.isNotEmpty == true);
                  final bool hasStory = profileState.profile?.myStory.isNotEmpty == true;

                  int completionPercent = 75;
                  String statusText = isVerified ? 'Profile verified by admin' : 'Waiting for admin approval';
                  Widget? actionButton;

                  if (isVerified) {
                    if (!hasLifestyle) {
                      completionPercent = 75;
                      actionButton = ElevatedButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const LifestylePersonalityScreen()));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          minimumSize: const Size(double.infinity, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.r8)),
                        ),
                        child: const Text('Complete Lifestyle & Personality (+10%)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      );
                    } else if (!hasStory) {
                      completionPercent = 85;
                      statusText = 'Just one more step!';
                      actionButton = ElevatedButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const PersonalStoryScreen()));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          minimumSize: const Size(double.infinity, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.r8)),
                        ),
                        child: const Text('Complete Personal Info (+15%)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      );
                    } else {
                      completionPercent = 100;
                      statusText = 'Profile verified by admin';
                    }
                  }

                  return Container(
                    padding: const EdgeInsets.all(AppSizes.p16),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(AppSizes.r16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Profile $completionPercent% complete',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: AppSizes.f14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(4),
                              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
                            )
                          ],
                        ),
                        const SizedBox(height: AppSizes.p4),
                        Text(
                          statusText,
                          style: const TextStyle(color: Colors.white70, fontSize: AppSizes.f12),
                        ),
                        const SizedBox(height: AppSizes.p12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: completionPercent / 100.0,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        if (actionButton != null) ...[
                          const SizedBox(height: AppSizes.p16),
                          actionButton,
                        ]
                      ],
                    ),
                  );
                }
              ),
              const SizedBox(height: AppSizes.p16),
              
              // Stats Row (matches screenshot 28)
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppSizes.p12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.favorite_border_rounded, color: AppColors.primary, size: 20),
                          const SizedBox(height: 8),
                          Text('$newRequestsCount', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          const Text('New requests', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppSizes.p12),
                      decoration: BoxDecoration(
                        color: Colors.teal.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                        border: Border.all(color: Colors.teal.withValues(alpha: 0.1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.send_rounded, color: Colors.teal, size: 20),
                          const SizedBox(height: 8),
                          Text('${proposalInboxState.sent.length}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
                          const Text('Sent proposals', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p24),
              
              // Match Feed Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Suggested For you',
                    style: TextStyle(fontSize: AppSizes.f18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('See all', style: TextStyle(color: AppColors.primary, fontSize: AppSizes.f12)),
                  )
                ],
              ),
              const SizedBox(height: AppSizes.p4),

              suggestedMatches.when(
                data: (list) {
                  if (list.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSizes.p32),
                        child: Text(
                          'No suggested matches found yet. Try modifying your Partner Preferences.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final item = list[index];
                      return ProfileCard(
                        profile: item['profile'],
                        disability: item['disability'],
                        matchPercentage: item['matchPercentage'],
                        isLiked: item['isLiked'] ?? false,
                        hasLikedMe: item['hasLikedMe'] ?? false,
                        isProposed: item['isProposed'] ?? false,
                        isMatched: item['isMatched'] ?? false,
                        conversationId: item['conversationId'],
                        requestToMeId: item['requestToMeId'],
                        onLikePressed: () {
                          final profile = item['profile'] as ProfileModel;
                          ref.read(suggestedMatchesProvider.notifier).likeProfile(profile.userId);
                        },
                        onCancelPressed: () {
                          final profile = item['profile'] as ProfileModel;
                          ref.read(suggestedMatchesProvider.notifier).cancelInterest(profile.userId);
                        },
                        onAcceptPressed: () async {
                          final id = item['requestToMeId'];
                          if (id != null) {
                            final success = await ref.read(proposalInboxProvider.notifier).respondToProposal(proposalId: id, status: 'Accepted');
                            if (success && context.mounted) {
                              Helpers.showSnackBar(context, 'Request Accepted! 💖');
                              ref.invalidate(suggestedMatchesProvider);
                            }
                          }
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, _) => CustomErrorWidget(
                  message: error.toString(),
                  onRetry: () => ref.read(suggestedMatchesProvider.notifier).loadSuggestions(),
                ),
              ),
              const SizedBox(height: AppSizes.p32),
            ],
          ),
        ),
      ),
    );
  }
}
