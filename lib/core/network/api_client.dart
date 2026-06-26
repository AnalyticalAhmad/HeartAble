import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_endpoints.dart';
import 'token_store.dart';

class ApiClient {
  late final Dio _dio;
  String? _cachedToken; // In-memory token cache for Flutter Web reliability

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Bypass-Tunnel-Reminder': 'true', // Needed for localtunnel
        },
      ),
    );

    // Attach Interceptor for auto Authorization headers
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Try: 1) TokenStore static, 2) in-memory cache, 3) SharedPreferences
          String? token = TokenStore.token ?? _cachedToken;
          if (token == null) {
            final prefs = await SharedPreferences.getInstance();
            token = prefs.getString('token');
            if (token != null) {
              _cachedToken = token;
              TokenStore.setToken(token);
            }
          }
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          print('API ERROR: ${e.response?.statusCode} - ${e.response?.data}');
          return handler.next(e);
        },
      ),
    );
  }

  Dio get dio => _dio;

  /// Call this right after saving token to SharedPreferences
  void setToken(String? token) {
    _cachedToken = token;
  }

  // Generic Request Helper Methods
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> post(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.post(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> put(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.put(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> delete(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.delete(path, data: data, queryParameters: queryParameters);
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
