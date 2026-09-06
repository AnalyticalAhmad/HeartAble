import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_colors.dart';
import 'core/navigation/notification_launch_state.dart';
import 'core/network/api_endpoints.dart';
import 'core/theme/light_theme.dart';
import 'core/theme/dark_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/proposal_provider.dart';
import 'routes/app_routes.dart';
import 'routes/route_names.dart';
import 'views/home/home_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

class HeartAbleApp extends ConsumerStatefulWidget {
  const HeartAbleApp({super.key, this.initialNotification});

  final RemoteMessage? initialNotification;

  @override
  ConsumerState<HeartAbleApp> createState() => _HeartAbleAppState();
}

class _HeartAbleAppState extends ConsumerState<HeartAbleApp> {
  OverlayEntry? _notificationBanner;
  Timer? _bannerTimer;
  RemoteMessage? _pendingNotification;
  bool _pendingRequiresFreshStack = false;

  @override
  void initState() {
    super.initState();
    _pendingNotification = widget.initialNotification;
    _pendingRequiresFreshStack = widget.initialNotification != null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifications = ref.read(pushNotificationServiceProvider);
      notifications.configureHandlers(
        onForegroundMessage: _showForegroundNotification,
        onNotificationTap: (message) => _queueNotificationNavigation(
          message,
          requiresFreshStack: true,
        ),
      );
      unawaited(() async {
        await notifications.initialize();
        await notifications.requestPermissionOnFirstLaunch();
      }());
      _openPendingNotification();
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    if (_notificationBanner?.mounted ?? false) {
      _notificationBanner!.remove();
    }
    super.dispose();
  }

  void _showForegroundNotification(RemoteMessage message) {
    final type = message.data['type'];
    if (type == 'chat') {
      unawaited(
        ref.read(conversationListProvider.notifier).fetchConversations(),
      );
    } else if (type == 'proposal' ||
        type == 'proposal_response' ||
        type == 'interest_response') {
      unawaited(ref.read(proposalInboxProvider.notifier).fetchInbox());
    }

    final overlay = rootNavigatorKey.currentState?.overlay;
    if (overlay == null) return;

    _bannerTimer?.cancel();
    if (_notificationBanner?.mounted ?? false) {
      _notificationBanner!.remove();
    }

    final title = message.notification?.title ??
        message.data['senderName'] ??
        'HeartAble';
    final body = message.notification?.body ?? message.data['body'] ?? '';
    final senderPhoto = message.data['senderPhoto'] ?? '';

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.paddingOf(context).top + 10,
        left: 12,
        right: 12,
        child: Material(
          color: Colors.transparent,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: -1, end: 0),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (context, offset, child) => Transform.translate(
              offset: Offset(0, offset * 110),
              child: child,
            ),
            child: GestureDetector(
              onTap: () {
                _dismissNotificationBanner(entry);
                _queueNotificationNavigation(
                  message,
                  requiresFreshStack: false,
                );
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 22,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 23,
                      backgroundColor:
                          AppColors.primary.withValues(alpha: 0.12),
                      backgroundImage: senderPhoto.isNotEmpty
                          ? NetworkImage(
                              '${ApiEndpoints.serverUrl}$senderPhoto',
                            )
                          : null,
                      child: senderPhoto.isEmpty
                          ? const Icon(
                              Icons.favorite_rounded,
                              color: AppColors.primary,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'HeartAble',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (body.isNotEmpty)
                            Text(
                              body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    _notificationBanner = entry;
    overlay.insert(entry);
    _bannerTimer = Timer(
      const Duration(seconds: 4),
      () => _dismissNotificationBanner(entry),
    );
  }

  void _dismissNotificationBanner(OverlayEntry entry) {
    if (entry.mounted) entry.remove();
    if (identical(_notificationBanner, entry)) {
      _notificationBanner = null;
      _bannerTimer?.cancel();
      _bannerTimer = null;
    }
  }

  void _queueNotificationNavigation(
    RemoteMessage message, {
    required bool requiresFreshStack,
  }) {
    _pendingNotification = message;
    _pendingRequiresFreshStack = requiresFreshStack;
    if (requiresFreshStack) {
      NotificationLaunchState.hasPendingNotification = true;
    }
    _openPendingNotification();
  }

  void _openPendingNotification() {
    final message = _pendingNotification;
    final navigator = rootNavigatorKey.currentState;
    final authState = ref.read(authProvider);
    if (message == null ||
        navigator == null ||
        authState.isLoading ||
        !authState.isAuthenticated) {
      return;
    }

    _pendingNotification = null;
    NotificationLaunchState.hasPendingNotification = false;
    final requiresFreshStack = _pendingRequiresFreshStack;
    final type = message.data['type'];

    if (type == 'chat' && message.data['conversationId']?.isNotEmpty == true) {
      final arguments = <String, dynamic>{
        'conversationId': message.data['conversationId'],
        'recipientId': message.data['senderId'] ?? '',
        'recipientName': message.data['senderName'] ??
            message.notification?.title ??
            'Member',
        'recipientPhoto': message.data['senderPhoto'] ?? '',
      };
      if (requiresFreshStack) {
        navigator.pushNamedAndRemoveUntil(
          RouteNames.chatRoom,
          (_) => false,
          arguments: arguments,
        );
        return;
      }
      navigator.pushNamed(RouteNames.chatRoom, arguments: arguments);
      return;
    }

    if (type == 'proposal' ||
        type == 'proposal_response' ||
        type == 'interest_response') {
      if (requiresFreshStack) {
        navigator.pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => const HomeScreen(initialTabIndex: 2),
          ),
          (_) => false,
        );
      } else {
        navigator.pushNamed(RouteNames.proposals);
      }
      return;
    }

    if (requiresFreshStack) {
      navigator.pushNamedAndRemoveUntil(RouteNames.home, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (_, next) {
      if (!next.isLoading && next.isAuthenticated) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openPendingNotification();
        });
      }
    });

    return MaterialApp(
      navigatorKey: rootNavigatorKey,
      title: 'HeartAble ❤️',
      debugShowCheckedModeBanner: false,
      theme: getLightTheme(),
      darkTheme: getDarkTheme(),
      themeMode: ThemeMode.light, // Default light theme
      initialRoute: RouteNames.splash,
      routes: AppRoutes.getRoutes(),
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
