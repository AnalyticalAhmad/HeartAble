import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/network/api_client.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../models/profile_model.dart';
import 'profile_provider.dart';
import 'proposal_provider.dart';

// 1. ApiClient Provider
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

// 2. Services Providers
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(apiClientProvider));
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
      isOnboardingCompleted: isOnboardingCompleted ?? this.isOnboardingCompleted,
    );
  }
}

// 4. Auth State Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;
  Ref? _ref;

  AuthNotifier(this._authService) : super(AuthState()) {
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
        final data = await _authService.fetchMe();
        final user = data['user'] as UserModel;
        final profile = data['profile'] as ProfileModel?;
        
        state = AuthState(
          user: user,
          isAuthenticated: true,
          isOnboardingCompleted: profile != null && profile.city.isNotEmpty,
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
      state = AuthState(user: user, isAuthenticated: true, isOnboardingCompleted: false, isLoading: false);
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
      final user = await _authService.login(
        loginKey: loginKey,
        password: password,
      );
      
      // Fetch details to check onboarding status
      final data = await _authService.fetchMe();
      final profile = data['profile'] as ProfileModel?;

      state = AuthState(
        user: user,
        isAuthenticated: true,
        isOnboardingCompleted: profile != null && profile.city.isNotEmpty,
        isLoading: false,
      );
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
  Future<bool> socialLogin(String provider, {required String idToken, required String email, required String fullName}) async {
    state = state.copyWith(isLoading: true);
    try {
      UserModel user;
      if (provider == 'google') {
        user = await _authService.googleLogin(idToken: idToken, email: email, fullName: fullName);
      } else {
        user = await _authService.appleLogin(identityToken: idToken, email: email, fullName: fullName);
      }
      
      final data = await _authService.fetchMe();
      final profile = data['profile'] as ProfileModel?;

      state = AuthState(
        user: user,
        isAuthenticated: true,
        isOnboardingCompleted: profile != null && profile.city.isNotEmpty,
        isLoading: false,
      );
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
    await _authService.logout();
    
    // Invalidate cached providers to prevent data leaking between accounts
    if (_ref != null) {
      _ref!.invalidate(currentProfileProvider);
      _ref!.invalidate(suggestedMatchesProvider);
      _ref!.invalidate(proposalInboxProvider);
    }
    
    state = AuthState();
  }
}

// 5. Global Auth State Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final notifier = AuthNotifier(ref.watch(authServiceProvider));
  notifier.setRef(ref);
  return notifier;
});
