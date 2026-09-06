import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';
import '../core/network/api_endpoints.dart';
import '../core/network/token_store.dart';
import '../models/user_model.dart';
import '../models/profile_model.dart';

class AuthService {
  final ApiClient _apiClient;

  static const _tokenKey = 'token';
  static const _refreshTokenKey = 'refreshToken';
  static const _lastActivityKey = 'lastActivityAt';
  static const _sessionInactivityLimit = Duration(days: 7);

  AuthService(this._apiClient);

  // Check if token exists
  Future<String?> getToken() async {
    if (!await hasActiveSession()) return null;
    if (TokenStore.token != null) return TokenStore.token;
    final prefs = await SharedPreferences.getInstance();
    final t = prefs.getString(_tokenKey);
    if (t != null) TokenStore.setToken(t);
    return t;
  }

  Future<bool> hasActiveSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_tokenKey)) return false;

    final lastActivity = prefs.getInt(_lastActivityKey);
    if (lastActivity == null) {
      await recordActivity();
      return true;
    }

    final elapsed = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(lastActivity),
    );
    if (elapsed <= _sessionInactivityLimit) return true;

    await _clearSession();
    return false;
  }

  Future<void> recordActivity() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastActivityKey, DateTime.now().millisecondsSinceEpoch);
  }

  // Clear preferences (logout)
  Future<void> logout() async {
    try {
      await _apiClient.post(ApiEndpoints.logout);
    } catch (_) {
      // Local logout must still complete when the device is offline.
    }
    await _clearSession();
  }

  Future<void> deleteAccount() async {
    await _apiClient.delete(ApiEndpoints.account);
    await _clearSession();
  }

  Future<void> _clearSession() async {
    TokenStore.setToken(null);
    _apiClient.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_lastActivityKey);
  }

  Future<bool> refreshSession() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString(_refreshTokenKey);
    if (refreshToken == null || refreshToken.isEmpty) return false;

    try {
      final response = await _apiClient.post(
        ApiEndpoints.refresh,
        data: {'refreshToken': refreshToken},
      );
      final data = response.data['data'];
      final token = data['token'] as String?;
      final nextRefreshToken = data['refreshToken'] as String?;
      if (token == null || nextRefreshToken == null) return false;
      await _saveSession(token, nextRefreshToken);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> updateOnboardingProgress(String step) async {
    await _apiClient
        .put('/auth/onboarding-progress', data: {'onboardingStep': step});
  }

  Future<void> _saveSession(String token, String? refreshToken) async {
    TokenStore.setToken(token);
    _apiClient.setToken(token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await prefs.setString(_refreshTokenKey, refreshToken);
    }
    await recordActivity();
  }

  // Register Email/Mobile User
  Future<UserModel> register({
    required String fullName,
    required String email,
    required String mobileNumber,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.register,
        data: {
          'fullName': fullName,
          'email': email,
          'mobileNumber': mobileNumber,
          'password': password,
        },
      );

      final userData = response.data['data'];
      final user = UserModel.fromJson(userData);

      await _saveSession(userData['token'], userData['refreshToken']);

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Login Email/Mobile
  Future<UserModel> login({
    required String loginKey,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.login,
        data: {
          'loginKey': loginKey,
          'password': password,
        },
      );

      final userData = response.data['data'];
      final user = UserModel.fromJson(userData);

      await _saveSession(userData['token'], userData['refreshToken']);

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Google Sign In
  Future<UserModel> googleLogin({
    required String idToken,
    required String email,
    required String fullName,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.googleLogin,
        data: {
          'idToken': idToken,
          'email': email,
          'fullName': fullName,
        },
      );

      final userData = response.data['data'];
      final user = UserModel.fromJson(userData);

      await _saveSession(userData['token'], userData['refreshToken']);

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Apple Sign In
  Future<UserModel> appleLogin({
    required String identityToken,
    required String email,
    required String fullName,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.appleLogin,
        data: {
          'identityToken': identityToken,
          'email': email,
          'fullName': fullName,
        },
      );

      final userData = response.data['data'];
      final user = UserModel.fromJson(userData);

      await _saveSession(userData['token'], userData['refreshToken']);

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Fetch current session detail profile
  Future<Map<String, dynamic>> fetchMe() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.me);
      final data = response.data['data'];

      return {
        'user': UserModel.fromJson(data['user']),
        'profile': data['profile'] != null
            ? ProfileModel.fromJson(data['profile'])
            : null,
        'disability': data['disability'] != null
            ? DisabilityInfoModel.fromJson(data['disability'])
            : null,
        'preferences': data['preferences'] != null
            ? PartnerPreferencesModel.fromJson(data['preferences'])
            : null,
        'privacy': data['privacy'] != null
            ? PrivacySettingsModel.fromJson(data['privacy'])
            : null,
      };
    } catch (e) {
      rethrow;
    }
  }
}
