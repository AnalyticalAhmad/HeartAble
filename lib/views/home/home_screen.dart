import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_settings/app_settings.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/proposal_provider.dart';
import '../../services/push_notification_service.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/circular_profile_photo_preview.dart';
import '../../models/profile_model.dart';
import 'widgets/profile_card.dart';

// Import target sub-views for bottom bar swaps
import '../search/search_screen.dart';
import '../proposals/proposal_inbox_screen.dart';
import '../chat/chat_list_screen.dart';
import '../profile/profile_menu_screen.dart';
import '../onboarding/lifestyle_personality_screen.dart';
import '../profile/personal_story_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late int _currentTabIndex;

  int _proposalInboxTabIndex = 0;

  List<Widget> get _views => [
        SuggestedMatchesFeed(
          onSeeAllPressed: () {
            setState(() {
              _currentTabIndex = 1; // 1 is the Search tab
            });
          },
          onNavigateToInbox: (int index) {
            setState(() {
              _proposalInboxTabIndex = index;
              _currentTabIndex = 2;
            });
          },
        ),
        const SearchScreen(),
        ProposalInboxScreen(initialTabIndex: _proposalInboxTabIndex),
        const ChatListScreen(),
        const ProfileMenuScreen(),
      ];

  @override
  void initState() {
    super.initState();
    _currentTabIndex = widget.initialTabIndex.clamp(0, 4);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authProvider).user;
      if (user != null) {
        ref.read(proposalInboxProvider.notifier).fetchInbox();
        ref.read(proposalInboxProvider.notifier).initRealTimeUpdates(user.id,
            onProfileUpdate: () {
          ref.read(currentProfileProvider.notifier).loadCurrentProfile();
        }, onMessageAlert: () {
          ref.read(conversationListProvider.notifier).fetchConversations();
        }, onMatchRemoved: (data) {
          final userId = data['userId']?.toString();
          if (userId != null && userId.isNotEmpty) {
            ref.read(suggestedMatchesProvider.notifier).markUnmatched(userId);
          } else {
            ref.read(suggestedMatchesProvider.notifier).loadSuggestions();
          }
        });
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
      bottomNavigationBar: Builder(builder: (context) {
        final unreadCount = ref.watch(totalUnreadMessagesProvider);
        return BottomNavigationBar(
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
          items: [
            const BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded), label: 'Home'),
            const BottomNavigationBarItem(
                icon: Icon(Icons.search_rounded), label: 'Search'),
            const BottomNavigationBarItem(
                icon: Icon(Icons.favorite_outline_rounded), label: 'Matches'),
            BottomNavigationBarItem(
                icon: unreadCount > 0
                    ? Badge(
                        backgroundColor: Colors.pink,
                        label: Text(unreadCount.toString(),
                            style: const TextStyle(
                                color: Colors.white, fontSize: 10)),
                        child: const Icon(Icons.chat_bubble_outline_rounded),
                      )
                    : const Icon(Icons.chat_bubble_outline_rounded),
                label: 'Chat'),
            const BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
          ],
        );
      }),
    );
  }
}

// Sub-widget: Suggested Match Feed tab
class SuggestedMatchesFeed extends ConsumerStatefulWidget {
  final VoidCallback onSeeAllPressed;
  final Function(int) onNavigateToInbox;
  const SuggestedMatchesFeed(
      {super.key,
      required this.onSeeAllPressed,
      required this.onNavigateToInbox});

  @override
  ConsumerState<SuggestedMatchesFeed> createState() =>
      _SuggestedMatchesFeedState();
}

class _SuggestedMatchesFeedState extends ConsumerState<SuggestedMatchesFeed>
    with WidgetsBindingObserver {
  String? _genderFilter;
  bool _notificationsEnabled = false;
  bool _notificationBusy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshNotificationState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshNotificationState(registerIfEnabled: true);
      ref.read(suggestedMatchesProvider.notifier).loadSuggestions();
      ref.read(proposalInboxProvider.notifier).fetchInbox();
    }
  }

  Future<void> _refreshNotificationState(
      {bool registerIfEnabled = false}) async {
    final service = ref.read(pushNotificationServiceProvider);
    final enabled = await service.notificationsEnabled();
    if (registerIfEnabled && enabled) {
      await service.registerCurrentDevice();
    }
    if (mounted) setState(() => _notificationsEnabled = enabled);
  }

  Future<void> _toggleNotifications() async {
    if (_notificationBusy) return;
    final service = ref.read(pushNotificationServiceProvider);
    setState(() => _notificationBusy = true);

    try {
      if (_notificationsEnabled) {
        await service.disableNotifications();
        if (!mounted) return;
        setState(() => _notificationsEnabled = false);
        Helpers.showSnackBar(context, 'Notifications turned off');
        return;
      }

      final shouldAllow = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Allow notifications?'),
          content: const Text(
            'Get notified about requests, proposal updates, matches, and new chat messages.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Don't allow"),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Allow'),
            ),
          ],
        ),
      );
      if (shouldAllow != true || !mounted) return;

      final result = await service.enableNotifications();
      if (!mounted) return;
      if (result == NotificationEnableResult.enabled) {
        setState(() => _notificationsEnabled = true);
        Helpers.showSnackBar(context, 'Notifications turned on');
        return;
      }

      if (kIsWeb) {
        Helpers.showSnackBar(
          context,
          'Allow notifications in Chrome site settings, then try again.',
          isError: true,
        );
        return;
      }

      final openSettings = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Notifications are blocked'),
          content: const Text(
            'Your phone will not show the permission prompt again. Open notification settings to allow HeartAble notifications.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Open settings'),
            ),
          ],
        ),
      );
      if (openSettings == true) {
        await AppSettings.openAppSettings(type: AppSettingsType.notification);
      }
    } finally {
      if (mounted) setState(() => _notificationBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final suggestedMatches = ref.watch(suggestedMatchesProvider);
    final proposalInboxState = ref.watch(proposalInboxProvider);

    final int newRequestsCount = proposalInboxState.received
        .where((p) => p.status == 'Pending' || p.status == 'Request')
        .length;
    final int pendingSentCount = proposalInboxState.sent
        .where((p) => p.status == 'Pending' || p.status == 'Request')
        .length;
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
            GestureDetector(
              onTap: () {
                if (photoUrl.isNotEmpty) {
                  showCircularProfilePhotoPreview(context, photoUrl);
                }
              },
              child: CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                backgroundImage:
                    photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                child: photoUrl.isEmpty
                    ? Text(
                        fullName.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary),
                      )
                    : null,
              ),
            ),
            const SizedBox(width: AppSizes.p12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  style: const TextStyle(
                      fontSize: AppSizes.f16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary),
                ),
              ],
            )
          ],
        ),
        actions: [
          IconButton(
            tooltip: _notificationsEnabled
                ? 'Turn off notifications'
                : 'Turn on notifications',
            icon: _notificationBusy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    _notificationsEnabled
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_off_outlined,
                    color: AppColors.textPrimary,
                  ),
            onPressed: _notificationBusy ? null : _toggleNotifications,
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
              Builder(builder: (context) {
                final bool isVerified =
                    profileState.profile?.isVerified == true;
                final bool hasLifestyle =
                    (profileState.profile?.familyValues.isNotEmpty == true) ||
                        (profileState.profile?.interests.isNotEmpty == true);
                final bool hasStory =
                    profileState.profile?.myStory.isNotEmpty == true;

                int completionPercent = 75;
                String statusText = isVerified
                    ? 'Profile verified by admin'
                    : 'Waiting for admin approval';
                Widget? actionButton;

                if (isVerified) {
                  if (!hasLifestyle) {
                    completionPercent = 75;
                    actionButton = ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const LifestylePersonalityScreen()));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size(double.infinity, 36),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppSizes.r8)),
                      ),
                      child: const Text(
                          'Complete Lifestyle & Personality (+10%)',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12)),
                    );
                  } else if (!hasStory) {
                    completionPercent = 85;
                    statusText = 'Just one more step!';
                    actionButton = ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const PersonalStoryScreen()));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size(double.infinity, 36),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppSizes.r8)),
                      ),
                      child: const Text('Complete Personal Info (+15%)',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12)),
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
                            child: const Icon(Icons.auto_awesome,
                                color: Colors.white, size: 16),
                          )
                        ],
                      ),
                      const SizedBox(height: AppSizes.p4),
                      Text(
                        statusText,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: AppSizes.f12),
                      ),
                      const SizedBox(height: AppSizes.p12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: completionPercent / 100.0,
                          backgroundColor: Colors.white24,
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                      if (actionButton != null) ...[
                        const SizedBox(height: AppSizes.p16),
                        actionButton,
                      ]
                    ],
                  ),
                );
              }),
              const SizedBox(height: AppSizes.p16),

              // Stats Row (matches screenshot 28)
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () =>
                          widget.onNavigateToInbox(0), // 0 is Received Tab
                      child: Container(
                        padding: const EdgeInsets.all(AppSizes.p12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(AppSizes.r12),
                          border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.1)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.favorite_border_rounded,
                                color: AppColors.primary, size: 20),
                            const SizedBox(height: 8),
                            Text('$newRequestsCount',
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary)),
                            const Text('New requests',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => widget.onNavigateToInbox(1), // 1 is Sent Tab
                      child: Container(
                        padding: const EdgeInsets.all(AppSizes.p12),
                        decoration: BoxDecoration(
                          color: Colors.teal.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(AppSizes.r12),
                          border: Border.all(
                              color: Colors.teal.withValues(alpha: 0.1)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.send_rounded,
                                color: Colors.teal, size: 20),
                            const SizedBox(height: 8),
                            Text('$pendingSentCount',
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.teal)),
                            const Text('Sent proposals',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _genderFilter =
                                _genderFilter == 'Male' ? null : 'Male';
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: _genderFilter == 'Male'
                                ? Colors.blue.withValues(alpha: 0.1)
                                : Colors.transparent,
                            border: Border.all(
                                color: _genderFilter == 'Male'
                                    ? Colors.blue
                                    : Colors.grey.withValues(alpha: 0.3)),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.man_rounded,
                              size: 24,
                              color: _genderFilter == 'Male'
                                  ? Colors.blue
                                  : Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _genderFilter =
                                _genderFilter == 'Female' ? null : 'Female';
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: _genderFilter == 'Female'
                                ? Colors.pink.withValues(alpha: 0.1)
                                : Colors.transparent,
                            border: Border.all(
                                color: _genderFilter == 'Female'
                                    ? Colors.pink
                                    : Colors.grey.withValues(alpha: 0.3)),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.woman_rounded,
                              size: 24,
                              color: _genderFilter == 'Female'
                                  ? Colors.pink
                                  : Colors.grey),
                        ),
                      ),
                    ],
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
                    style: TextStyle(
                        fontSize: AppSizes.f18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                  ),
                  TextButton(
                    onPressed: widget.onSeeAllPressed,
                    child: const Text('See all',
                        style: TextStyle(
                            color: AppColors.primary, fontSize: AppSizes.f12)),
                  )
                ],
              ),
              const SizedBox(height: AppSizes.p4),

              suggestedMatches.when(
                data: (list) {
                  final filteredList = list.where((item) {
                    final profile = item['profile'];
                    if (profile != null) {
                      if (_genderFilter != null &&
                          profile.gender != _genderFilter) {
                        return false;
                      }
                    }
                    return true;
                  }).toList();

                  if (filteredList.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.p32),
                        child: Text(
                          _genderFilter != null
                              ? 'No $_genderFilter suggested matches found.'
                              : 'No suggested matches found yet. Try modifying your Partner Preferences.',
                          textAlign: TextAlign.center,
                          style:
                              const TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final item = filteredList[index];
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
                          ref
                              .read(suggestedMatchesProvider.notifier)
                              .likeProfile(profile.userId);
                        },
                        onCancelPressed: () {
                          final profile = item['profile'] as ProfileModel;
                          ref
                              .read(suggestedMatchesProvider.notifier)
                              .cancelInterest(profile.userId);
                        },
                        onUnfriendPressed: () async {
                          final profile = item['profile'] as ProfileModel;
                          final success = await ref
                              .read(suggestedMatchesProvider.notifier)
                              .unfriend(profile.userId);
                          if (!context.mounted) return;
                          Helpers.showSnackBar(
                            context,
                            success
                                ? 'You are no longer matched with ${profile.fullName}.'
                                : 'Could not unfriend this user. Please try again.',
                            isError: !success,
                          );
                        },
                        onAcceptPressed: () async {
                          final id = item['requestToMeId'];
                          if (id != null) {
                            final success = await ref
                                .read(proposalInboxProvider.notifier)
                                .respondToProposal(
                                    proposalId: id, status: 'Accepted');
                            if (success && context.mounted) {
                              Helpers.showSnackBar(
                                  context, 'Request Accepted! 💖');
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
                  onRetry: () => ref
                      .read(suggestedMatchesProvider.notifier)
                      .loadSuggestions(),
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
