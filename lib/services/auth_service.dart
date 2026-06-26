import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';
import '../core/network/api_endpoints.dart';
import '../core/network/token_store.dart';
import '../models/user_model.dart';
import '../models/profile_model.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  // Check if token exists
  Future<String?> getToken() async {
    // Check in-memory first
    if (TokenStore.token != null) return TokenStore.token;
    final prefs = await SharedPreferences.getInstance();
    final t = prefs.getString('token');
    if (t != null) TokenStore.setToken(t);
    return t;
  }

  // Clear preferences (logout)
  Future<void> logout() async {
    TokenStore.setToken(null);
    _apiClient.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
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
      
      // Save JWT token
      final token = userData['token'];
      TokenStore.setToken(token);
      _apiClient.setToken(token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);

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
      
      // Save JWT token
      final token = userData['token'];
      TokenStore.setToken(token);
      _apiClient.setToken(token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);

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
      
      final token = userData['token'];
      TokenStore.setToken(token);
      _apiClient.setToken(token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);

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
      
      final token = userData['token'];
      TokenStore.setToken(token);
      _apiClient.setToken(token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);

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
        'profile': data['profile'] != null ? ProfileModel.fromJson(data['profile']) : null,
        'disability': data['disability'] != null ? DisabilityInfoModel.fromJson(data['disability']) : null,
        'preferences': data['preferences'] != null ? PartnerPreferencesModel.fromJson(data['preferences']) : null,
        'privacy': data['privacy'] != null ? PrivacySettingsModel.fromJson(data['privacy']) : null,
      };
    } catch (e) {
      rethrow;
    }
  }
}
