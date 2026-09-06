import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_endpoints.dart';
import 'token_store.dart';

class ApiClient {
  late final Dio _dio;
  String? _cachedToken;
  Future<String?>? _refreshInFlight;

  static const _tokenKey = 'token';
  static const _refreshTokenKey = 'refreshToken';
  static const _lastActivityKey = 'lastActivityAt';

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Bypass-Tunnel-Reminder': 'true', // Needed for localtunnel
          'ngrok-skip-browser-warning': 'true', // Needed for ngrok
        },
      ),
    );

    // Attach Interceptor for auto Authorization headers
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.path == ApiEndpoints.refresh) {
            return handler.next(options);
          }

          String? token = TokenStore.token ?? _cachedToken;
          if (token == null) {
            final prefs = await SharedPreferences.getInstance();
            token = prefs.getString(_tokenKey);
            if (token != null) {
              _cachedToken = token;
              TokenStore.setToken(token);
            }
          }

          if (token != null && _isExpiringSoon(token)) {
            token = await _refreshAccessToken();
          }

          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
            final prefs = await SharedPreferences.getInstance();
            await prefs.setInt(
                _lastActivityKey, DateTime.now().millisecondsSinceEpoch);
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          final options = error.requestOptions;
          final hasNotRetried = options.extra['retriedAfterRefresh'] != true;
          if (error.response?.statusCode == 401 &&
              hasNotRetried &&
              options.path != ApiEndpoints.refresh) {
            final token = await _refreshAccessToken(force: true);
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
              options.extra['retriedAfterRefresh'] = true;
              try {
                return handler.resolve(await _dio.fetch(options));
              } on DioException catch (retryError) {
                return handler.next(retryError);
              }
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  /// Call this right after saving token to SharedPreferences
  void setToken(String? token) {
    _cachedToken = token;
  }

  Future<String?> _refreshAccessToken({bool force = false}) {
    if (!force && _refreshInFlight != null) return _refreshInFlight!;
    _refreshInFlight ??= _requestTokenRefresh();
    return _refreshInFlight!.whenComplete(() => _refreshInFlight = null);
  }

  Future<String?> _requestTokenRefresh() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString(_refreshTokenKey);
    if (refreshToken == null || refreshToken.isEmpty) return null;

    try {
      final response = await _dio.post(
        ApiEndpoints.refresh,
        data: {'refreshToken': refreshToken},
      );
      final data = response.data['data'];
      final token = data['token'] as String?;
      final nextRefreshToken = data['refreshToken'] as String?;
      if (token == null || nextRefreshToken == null) return null;

      _cachedToken = token;
      TokenStore.setToken(token);
      await prefs.setString(_tokenKey, token);
      await prefs.setString(_refreshTokenKey, nextRefreshToken);
      await prefs.setInt(
          _lastActivityKey, DateTime.now().millisecondsSinceEpoch);
      return token;
    } on DioException {
      return null;
    }
  }

  bool _isExpiringSoon(String token) {
    try {
      final payload = token.split('.')[1];
      final normalizedPayload = base64Url.normalize(payload);
      final payloadData =
          jsonDecode(utf8.decode(base64Url.decode(normalizedPayload)));
      final expiry = payloadData['exp'] as int?;
      return expiry != null &&
          expiry * 1000 <=
              DateTime.now().millisecondsSinceEpoch +
                  const Duration(minutes: 1).inMilliseconds;
    } catch (_) {
      return false;
    }
  }

  // Generic Request Helper Methods
  Future<Response> get(String path,
      {Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> post(String path,
      {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.post(path,
          data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> put(String path,
      {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.put(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> delete(String path,
      {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.delete(path,
          data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Handle network exceptions
  Exception _handleError(DioException error) {
    String errorMsg = 'Something went wrong';
    if (error.response != null && error.response?.data != null) {
      final data = error.response?.data;
      if (data is Map && data.containsKey('message')) {
        errorMsg = data['message'];
      }
    } else {
      errorMsg = error.message ?? 'Network connection error';
    }
    return Exception(errorMsg);
  }
}
