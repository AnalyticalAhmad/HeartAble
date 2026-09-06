class RouteNames {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';

  // Onboarding
  static const String onboardingIntro = '/onboarding/intro';
  static const String onboardingCreator = '/onboarding/creator';
  static const String onboardingBasic = '/onboarding/basic';
  static const String onboardingDisability = '/onboarding/disability';
  static const String onboardingLifestyle = '/onboarding/lifestyle';
  static const String onboardingPersonal = '/onboarding/personal';
  static const String onboardingPreferences = '/onboarding/preferences';
  static const String onboardingPhotos = '/onboarding/photos';
  static const String onboardingPrivacy = '/onboarding/privacy';
  static const String onboardingComplete = '/onboarding/complete';

  static String routeForOnboardingStep(String step) {
    switch (step) {
      case 'disability':
        return onboardingDisability;
      case 'preferences':
        return onboardingPreferences;
      case 'photos':
        return onboardingPhotos;
      case 'privacy':
        return onboardingPrivacy;
      case 'complete':
        return onboardingComplete;
      case 'basic':
      default:
        return onboardingBasic;
    }
  }

  // Main
  static const String home = '/home';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String search = '/search';

  // Proposals
  static const String proposals = '/proposals';
  static const String sendProposal = '/proposals/send';

  // Chat
  static const String conversations = '/conversations';
  static const String chatRoom = '/chat/room';
}
