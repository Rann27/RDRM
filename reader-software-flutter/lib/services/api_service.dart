import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8000/api/v1';
  late Dio _dio;
  String? _token;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Token expired, try refresh
          await _refreshToken();
          // Retry request
          return handler.resolve(await _retry(error.requestOptions));
        }
        return handler.next(error);
      },
    ));

    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('access_token');
  }

  Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);
  }

  Future<void> _clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('user');
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    return _dio.request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  // Authentication
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post('/login', data: {
        'email': email,
        'password': password,
      });

      final data = response.data as Map<String, dynamic>;
      await _saveToken(data['access_token'] as String);

      // Save user data
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', jsonEncode(data['user']));

      return data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await _dio.post('/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      });

      final data = response.data as Map<String, dynamic>;
      await _saveToken(data['access_token'] as String);

      // Save user data
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', jsonEncode(data['user']));

      return data;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/logout');
    } catch (e) {
      // Ignore logout errors
    } finally {
      await _clearToken();
    }
  }

  Future<void> _refreshToken() async {
    try {
      final response = await _dio.post('/refresh');
      final data = response.data as Map<String, dynamic>;
      await _saveToken(data['access_token'] as String);
    } catch (e) {
      await _clearToken();
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _dio.get('/me');
    return response.data as Map<String, dynamic>;
  }

  // DRM APIs
  Future<bool> checkAccess(int productId) async {
    try {
      final response = await _dio.post('/drm/check-access', data: {
        'product_id': productId,
      });
      final data = response.data as Map<String, dynamic>;
      return data['has_access'] as bool;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> getDecryptionKey(
    int productId, {
    String? deviceId,
  }) async {
    final response = await _dio.post('/drm/decrypt-key', data: {
      'product_id': productId,
      'device_id': deviceId,
    });
    return response.data as Map<String, dynamic>;
  }

  Future<void> logRead(int productId, {String? deviceId}) async {
    await _dio.post('/drm/log/read', data: {
      'product_id': productId,
      'device_id': deviceId,
    });
  }

  Future<void> logPlay(int productId, {String? deviceId}) async {
    await _dio.post('/drm/log/play', data: {
      'product_id': productId,
      'device_id': deviceId,
    });
  }

  Future<List<Map<String, dynamic>>> getMyProducts() async {
    final response = await _dio.get('/drm/my-products');
    final data = response.data as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['products'] as List);
  }

  bool get isLoggedIn => _token != null;
}
