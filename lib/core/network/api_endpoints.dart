import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

class ApiEndpoints {
  /// Overrides the local server for a physical device during development.
  ///
  /// Example: --dart-define=HEARTABLE_SERVER_URL=http://192.168.100.2:5001
  static const String _configuredServerUrl = String.fromEnvironment(
    'HEARTABLE_SERVER_URL',
  );

  static String get serverUrl {
    if (_configuredServerUrl.isNotEmpty) {
      return _configuredServerUrl.endsWith('/')
          ? _configuredServerUrl.substring(0, _configuredServerUrl.length - 1)
          : _configuredServerUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:5001';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:5001';
    }
    return 'http://localhost:5001'; // iOS Simulator and others
  }

  static String get baseUrl => '$serverUrl/api';
  static String get socketUrl => serverUrl;

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String googleLogin = '/auth/google';
  static const String appleLogin = '/auth/apple';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String account = '/auth/account';
  static const String me = '/auth/me';

  // Profile Setup
  static const String setupProfile = '/profiles/setup';
  static const String setupDisability = '/profiles/disability';
  static const String setupPreferences = '/profiles/preferences';
  static const String setupPrivacy = '/profiles/privacy';
  static const String uploadPhoto = '/profiles/photo';
  static const String updateName = '/profiles/name';
  static const String suggested = '/profiles/suggested';
  static const String interest = '/profiles/interest';
  static String cancelInterest(String receiverId) =>
      '/profiles/interest/$receiverId';
  static String unfriend(String userId) => '/profiles/unfriend/$userId';
  static String userProfile(String userId) => '/profiles/user/$userId';

  // Proposals
  static const String getProposals = '/proposals/inbox';
  static const String sendProposal = '/proposals/send';
  static const String respondProposal = '/proposals/respond';
  static String withdrawProposal(String proposalId) =>
      '/proposals/withdraw/$proposalId';

  // Chat
  static const String conversations = '/chat/conversations';
  static String messages(String convId) => '/chat/messages/$convId';

  // Reports
  static const String reports = '/reports';
}
