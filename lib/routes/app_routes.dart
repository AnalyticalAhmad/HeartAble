import 'package:flutter/material.dart';
import 'route_names.dart';

// Import Views
import '../views/auth/splash_screen.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/signup_screen.dart';
import '../views/onboarding/basic_profile_screen.dart';
import '../views/onboarding/disability_info_screen.dart';
import '../views/onboarding/personal_details_screen.dart';
import '../views/onboarding/partner_preferences_screen.dart';
import '../views/onboarding/privacy_settings_screen.dart';
import '../views/onboarding/intro_slides_screen.dart';
import '../views/onboarding/creator_type_screen.dart';
import '../views/onboarding/lifestyle_personality_screen.dart';
import '../views/onboarding/photos_visibility_screen.dart';
import '../views/onboarding/profile_complete_screen.dart';
import '../views/home/home_screen.dart';
import '../views/profile/profile_screen.dart';
import '../views/profile/edit_profile_screen.dart';
import '../views/search/search_screen.dart';
import '../views/proposals/proposal_inbox_screen.dart';
import '../views/proposals/send_proposal_screen.dart';
import '../views/chat/chat_list_screen.dart';
import '../views/chat/chat_screen.dart';

class AppRoutes {
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      RouteNames.splash: (context) => const SplashScreen(),
      RouteNames.login: (context) => const LoginScreen(),
      RouteNames.signup: (context) => const SignupScreen(),
      
      // Onboarding Stages
      RouteNames.onboardingIntro: (context) => const IntroSlidesScreen(),
      RouteNames.onboardingCreator: (context) => const CreatorTypeScreen(),
      RouteNames.onboardingBasic: (context) => const BasicProfileScreen(),
      RouteNames.onboardingDisability: (context) => const DisabilityInfoScreen(),
      RouteNames.onboardingLifestyle: (context) => const LifestylePersonalityScreen(),
      RouteNames.onboardingPersonal: (context) => const PersonalDetailsScreen(),
      RouteNames.onboardingPreferences: (context) => const PartnerPreferencesScreen(),
      RouteNames.onboardingPhotos: (context) => const PhotosVisibilityScreen(),
      RouteNames.onboardingPrivacy: (context) => const PrivacySettingsScreen(),
      RouteNames.onboardingComplete: (context) => const ProfileCompleteScreen(),
      
      // Main Views
      RouteNames.home: (context) => const HomeScreen(),
      RouteNames.search: (context) => const SearchScreen(),
      RouteNames.proposals: (context) => const ProposalInboxScreen(),
      RouteNames.conversations: (context) => const ChatListScreen(),
      RouteNames.editProfile: (context) => const EditProfileScreen(),
    };
  }

  // Handle routes with dynamic arguments (e.g., passing profile data to detailed profile / send proposal)
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.profile:
        final userId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (context) => ProfileScreen(userId: userId),
        );
      case RouteNames.sendProposal:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (context) => SendProposalScreen(
            receiverId: args['receiverId'],
            receiverName: args['receiverName'],
          ),
        );
      case RouteNames.chatRoom:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (context) => ChatScreen(
            conversationId: args['conversationId'],
            recipientId: args['recipientId'],
            recipientName: args['recipientName'],
            recipientPhoto: args['recipientPhoto'] ?? '',
          ),
        );
      default:
        return null;
    }
  }
}
