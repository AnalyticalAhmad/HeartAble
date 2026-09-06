import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';

enum NotificationEnableResult { enabled, denied }

class PushNotificationService {
  PushNotificationService(this._apiClient);
  final ApiClient _apiClient;
  static const _notificationsEnabledKey = 'notifications_enabled';
  static const _permissionPromptedKey = 'notification_permission_prompted';
  static const _webVapidKey =
      'BBpDT6lEQufRHdCJmBLcaRLIYbO8PgeWIh8cWc8tvFUVRtvBy6xU-_5V2P-_v8pjfZmMmo3ocJ_g4_Ee53M53V0';
  bool _initialized = false;
  void Function(RemoteMessage message)? _onForegroundMessage;
  void Function(RemoteMessage message)? _onNotificationTap;
  RemoteMessage? _pendingNotificationTap;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _tapSubscription;

  bool get _isSupportedPlatform =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  Future<bool> _canUseMessaging() async {
    if (!_isSupportedPlatform) return false;
    if (!kIsWeb) return true;
    return FirebaseMessaging.instance.isSupported();
  }

  Future<String?> _getToken() => FirebaseMessaging.instance.getToken(
        vapidKey: kIsWeb ? _webVapidKey : null,
        serviceWorkerScriptPath: kIsWeb ? 'firebase-messaging-sw.js' : null,
      );

  void configureHandlers({
    required void Function(RemoteMessage message) onForegroundMessage,
    required void Function(RemoteMessage message) onNotificationTap,
  }) {
    _onForegroundMessage = onForegroundMessage;
    _onNotificationTap = onNotificationTap;

    final pendingTap = _pendingNotificationTap;
    if (pendingTap != null) {
      _pendingNotificationTap = null;
      onNotificationTap(pendingTap);
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
    final handler = _onNotificationTap;
    if (handler == null) {
      _pendingNotificationTap = message;
      return;
    }
    handler(message);
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    if (!await _canUseMessaging()) return;
    if (!kIsWeb) {
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
              alert: false, badge: true, sound: true);
    }
    _foregroundSubscription ??= FirebaseMessaging.onMessage.listen((message) {
      _onForegroundMessage?.call(message);
    });
    _tapSubscription ??=
        FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
    FirebaseMessaging.instance.onTokenRefresh.listen((_) {
      notificationsEnabled().then((enabled) {
        if (enabled) registerCurrentDevice().catchError((_) {});
      }).catchError((_) {});
    });
  }

  Future<void> requestPermissionOnFirstLaunch() async {
    // Browser permission requests must be triggered by an explicit user
    // gesture, so the automatic first-launch prompt is mobile-only.
    if (kIsWeb || !await _canUseMessaging()) return;

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_permissionPromptedKey) == true) return;

    // Persist before opening the system sheet so lifecycle changes cannot
    // accidentally display it twice.
    await prefs.setBool(_permissionPromptedKey, true);

    final currentSettings =
        await FirebaseMessaging.instance.getNotificationSettings();
    var status = currentSettings.authorizationStatus;
    if (status != AuthorizationStatus.authorized &&
        status != AuthorizationStatus.provisional) {
      final requestedSettings =
          await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      status = requestedSettings.authorizationStatus;
    }

    final enabled = status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional;
    await prefs.setBool(_notificationsEnabledKey, enabled);
    if (enabled) {
      await FirebaseMessaging.instance.setAutoInitEnabled(true);
      await registerCurrentDevice();
    }
  }

  Future<bool> notificationsEnabled() async {
    if (!await _canUseMessaging()) return false;
    final prefs = await SharedPreferences.getInstance();
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    final systemAllowsNotifications =
        settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;
    final userChoice = prefs.getBool(_notificationsEnabledKey);

    // Preserve notifications for existing users who already granted system
    // permission before this in-app toggle was introduced.
    return systemAllowsNotifications &&
        (userChoice ?? systemAllowsNotifications);
  }

  Future<NotificationEnableResult> enableNotifications() async {
    if (!await _canUseMessaging()) return NotificationEnableResult.denied;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, true);

    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    final enabled =
        settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;
    if (!enabled) return NotificationEnableResult.denied;

    await FirebaseMessaging.instance.setAutoInitEnabled(true);
    await registerCurrentDevice();
    return NotificationEnableResult.enabled;
  }

  Future<void> disableNotifications() async {
    if (!await _canUseMessaging()) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, false);

    await unregisterCurrentDevice();
    await FirebaseMessaging.instance.setAutoInitEnabled(false);
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
  }

  Future<void> registerCurrentDevice() async {
    if (!await _canUseMessaging()) return;
    if (!await notificationsEnabled()) return;
    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) return;
      await _apiClient.post('/auth/device-token', data: {
        'token': token,
        'platform': kIsWeb
            ? 'web'
            : defaultTargetPlatform == TargetPlatform.iOS
                ? 'ios'
                : 'android'
      });
    } catch (_) {
      // iOS can grant permission before an APNs token is available. Token
      // refresh will retry registration once APNs/FCM finishes configuring.
    }
  }

  Future<void> unregisterCurrentDevice() async {
    if (!await _canUseMessaging()) return;
    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) return;
      await _apiClient.delete('/auth/device-token', data: {'token': token});
    } catch (_) {}
  }
}
