import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

class ApiEndpoints {
  static String get serverUrl {
    if (kIsWeb) {
      return 'http://localhost:5001';
    }
    // Use 10.0.2.2 for Android emulator, or localhost for iOS simulator
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:5001';
    } catch (e) {
      // Ignore Platform error on Web
    }
    return 'http://localhost:5001';
  }

  static String get baseUrl => '$serverUrl/api'; 
  static String get socketUrl => serverUrl;  
  
  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String googleLogin = '/auth/google';
  static const String appleLogin = '/auth/apple';
  static const String me = '/auth/me';
  
  // Profile Setup
  static const String setupProfile = '/profiles/setup';
  static const String setupDisability = '/profiles/disability';
  static const String setupPreferences = '/profiles/preferences';
  static const String setupPrivacy = '/profiles/privacy';
  static const String uploadPhoto = '/profiles/photo';
  static const String suggested = '/profiles/suggested';
  static const String interest = '/profiles/interest';
  static String cancelInterest(String receiverId) => '/profiles/interest/$receiverId';
  static String userProfile(String userId) => '/profiles/user/$userId';
  
  // Proposals
  static const String getProposals = '/proposals/inbox';
  static const String sendProposal = '/proposals/send';
  static const String respondProposal = '/proposals/respond';
  static String withdrawProposal(String proposalId) => '/proposals/withdraw/$proposalId';
  
  // Chat
  static const String conversations = '/chat/conversations';
  static String messages(String convId) => '/chat/messages/$convId';
  
  // Reports
  static const String reports = '/reports';
}
