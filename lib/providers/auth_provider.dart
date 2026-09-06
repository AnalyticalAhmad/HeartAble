import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/network/api_client.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import 'profile_provider.dart';
import 'proposal_provider.dart';
import '../services/push_notification_service.dart';

// 1. ApiClient Provider
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

// 2. Services Providers
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(apiClientProvider));
});

final pushNotificationServiceProvider =
    Provider<PushNotificationService>((ref) {
  return PushNotificationService(ref.watch(apiClientProvider));
});

// 3. Auth State Class
class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? errorMessage;
  final bool isAuthenticated;
  final bool isOnboardingCompleted;

  AuthState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
    this.isAuthenticated = false,
    this.isOnboardingCompleted = false,
  });

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? errorMessage,
    bool? isAuthenticated,
    bool? isOnboardingCompleted,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage, // Reset if null
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isOnboardingCompleted:
          isOnboardingCompleted ?? this.isOnboardingCompleted,
    );
  }
}

// 4. Auth State Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;
  final PushNotificationService _pushNotifications;
  Ref? _ref;

  AuthNotifier(this._authService, this._pushNotifications)
      : super(AuthState()) {
    checkAuthSession();
  }

  void setRef(Ref ref) {
    _ref = ref;
  }

  // Session check on app start
  Future<void> checkAuthSession() async {
    state = state.copyWith(isLoading: true);
    try {
      final token = await _authService.getToken();
      if (token != null) {
        Map<String, dynamic> data;
        try {
          data = await _authService.fetchMe();
        } catch (_) {
          final refreshed = await _authService.refreshSession();
          if (!refreshed) rethrow;
          data = await _authService.fetchMe();
        }
        final user = data['user'] as UserModel;
        await _authService.recordActivity();
        await _pushNotifications.initialize();
        await _pushNotifications.registerCurrentDevice();
        state = AuthState(
          user: user,
          isAuthenticated: true,
          isOnboardingCompleted: user.onboardingStep == 'complete',
          isLoading: false,
        );
      } else {
        state = AuthState(isLoading: false);
      }
    } catch (e) {
      // Clear token if invalid session
      await _authService.logout();
      state = AuthState(
        errorMessage: e.toString().replaceAll('Exception: ', ''),
        isLoading: false,
      );
    }
  }

  // Register
  Future<bool> register({
    required String fullName,
    required String email,
    required String mobileNumber,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = await _authService.register(
        fullName: fullName,
        email: email,
        mobileNumber: mobileNumber,
        password: password,
      );
      state = AuthState(
          user: user,
          isAuthenticated: true,
          isOnboardingCompleted: false,
          isLoading: false);
      await _pushNotifications.initialize();
      await _pushNotifications.registerCurrentDevice();
      return true;
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString().replaceAll('Exception: ', ''),
        isLoading: false,
      );
      return false;
    }
  }

  // Login
  Future<bool> login({
    required String loginKey,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      await _authService.login(
        loginKey: loginKey,
        password: password,
      );

      // Fetch details to check onboarding status
      final session = await _authService.fetchMe();
      final resumedUser = session['user'] as UserModel;

      state = AuthState(
        user: resumedUser,
        isAuthenticated: true,
        isOnboardingCompleted: resumedUser.onboardingStep == 'complete',
        isLoading: false,
      );
      await _pushNotifications.initialize();
      await _pushNotifications.registerCurrentDevice();
      return true;
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString().replaceAll('Exception: ', ''),
        isLoading: false,
      );
      return false;
    }
  }

  // Social Sign Ins
  Future<bool> socialLogin(String provider,
      {required String idToken,
      required String email,
      required String fullName}) async {
    state = state.copyWith(isLoading: true);
    try {
      if (provider == 'google') {
        await _authService.googleLogin(
            idToken: idToken, email: email, fullName: fullName);
      } else {
        await _authService.appleLogin(
            identityToken: idToken, email: email, fullName: fullName);
      }

      final session = await _authService.fetchMe();
      final resumedUser = session['user'] as UserModel;

      state = AuthState(
        user: resumedUser,
        isAuthenticated: true,
        isOnboardingCompleted: resumedUser.onboardingStep == 'complete',
        isLoading: false,
      );
      await _pushNotifications.initialize();
      await _pushNotifications.registerCurrentDevice();
      return true;
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString().replaceAll('Exception: ', ''),
        isLoading: false,
      );
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    await _pushNotifications.unregisterCurrentDevice();
    await _authService.logout();

    // Invalidate cached providers to prevent data leaking between accounts
    if (_ref != null) {
      _ref!.invalidate(currentProfileProvider);
      _ref!.invalidate(suggestedMatchesProvider);
      _ref!.invalidate(proposalInboxProvider);
    }

    state = AuthState();
  }

  Future<bool> deleteAccount() async {
    state = state.copyWith(isLoading: true);
    try {
      await _authService.deleteAccount();

      if (_ref != null) {
        _ref!.invalidate(currentProfileProvider);
        _ref!.invalidate(suggestedMatchesProvider);
        _ref!.invalidate(proposalInboxProvider);
      }

      state = AuthState();
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  Future<void> updateOnboardingProgress(String step) async {
    await _authService.updateOnboardingProgress(step);
  }
}

// 5. Global Auth State Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final notifier = AuthNotifier(
    ref.watch(authServiceProvider),
    ref.watch(pushNotificationServiceProvider),
  );
  notifier.setRef(ref);
  return notifier;
});
