import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';
  static ApiService? _instance;
  static Dio? _dio;
  static PersistCookieJar? _cookieJar;
  static bool _initialized = false;
  static Future<void>? _initFuture;

  // Private constructor
  ApiService._();

  // Singleton factory
  factory ApiService() {
    _instance ??= ApiService._();
    return _instance!;
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;

    // Prevent multiple simultaneous initializations
    if (_initFuture != null) {
      await _initFuture;
      return;
    }

    _initFuture = _initializeDio();
    await _initFuture;
  }

  Future<void> _initializeDio() async {
    if (_initialized) return;

    // Use persistent cookie jar to save cookies to disk
    final appDocDir = await getApplicationDocumentsDirectory();
    final cookiePath = '${appDocDir.path}/.cookies/';
    _cookieJar = PersistCookieJar(
      storage: FileStorage(cookiePath),
    );

    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ));

    // Add cookie manager for session handling
    _dio!.interceptors.add(CookieManager(_cookieJar!));

    _dio!.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        print('🌐 ${options.method} ${options.uri}');
        final cookies = await _cookieJar!.loadForRequest(options.uri);
        print('   Cookies: ${cookies.length} cookies');
        for (var cookie in cookies) {
          print('      ${cookie.name} = ${cookie.value}');
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Session expired, need to re-login
          print('❌ 401 Unauthorized - Session expired');
          await _clearSession();
        }
        return handler.next(error);
      },
    ));

    _initialized = true;
  }

  Future<void> _clearSession() async {
    await _cookieJar?.deleteAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
  }

  // Authentication
  Future<Map<String, dynamic>> login(String email, String password) async {
    await _ensureInitialized();

    try {
      print('🔐 Logging in as $email...');
      final response = await _dio!.post('/login', data: {
        'email': email,
        'password': password,
        'remember': true, // Permanent session
      });

      print('✅ Login successful!');
      final data = response.data as Map<String, dynamic>;

      // Save user data (session cookie is handled automatically by CookieManager)
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', jsonEncode(data['user']));

      return data;
    } catch (e) {
      print('❌ Login failed: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    await _ensureInitialized();

    try {
      final response = await _dio!.post('/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      });

      final data = response.data as Map<String, dynamic>;

      // Save user data (session cookie is handled automatically by CookieManager)
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', jsonEncode(data['user']));

      return data;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await _ensureInitialized();

    try {
      await _dio!.post('/logout');
    } catch (e) {
      // Ignore logout errors
    } finally {
      await _clearSession();
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    await _ensureInitialized();
    final response = await _dio!.get('/me');
    return response.data as Map<String, dynamic>;
  }

  // DRM APIs
  Future<bool> checkAccess(int productId) async {
    await _ensureInitialized();

    try {
      print('🔍 Checking access for product $productId...');

      final response = await _dio!.post('/drm/check-access', data: {
        'product_id': productId,
      });

      print('   Response status: ${response.statusCode}');
      print('   Response data: ${response.data}');

      final data = response.data as Map<String, dynamic>;
      final hasAccess = data['has_access'] as bool;

      print('   Has access: $hasAccess');
      return hasAccess;
    } catch (e) {
      print('❌ Error checking access: $e');
      if (e is DioException) {
        print('   Status code: ${e.response?.statusCode}');
        print('   Response: ${e.response?.data}');
      }
      return false;
    }
  }

  Future<Map<String, dynamic>> getDecryptionKey(
    int productId, {
    String? deviceId,
  }) async {
    await _ensureInitialized();
    final response = await _dio!.post('/drm/decrypt-key', data: {
      'product_id': productId,
      'device_id': deviceId,
    });
    return response.data as Map<String, dynamic>;
  }

  Future<void> logRead(int productId, {String? deviceId}) async {
    await _ensureInitialized();
    await _dio!.post('/drm/log/read', data: {
      'product_id': productId,
      'device_id': deviceId,
    });
  }

  Future<void> logPlay(int productId, {String? deviceId}) async {
    await _ensureInitialized();
    await _dio!.post('/drm/log/play', data: {
      'product_id': productId,
      'device_id': deviceId,
    });
  }

  Future<List<Map<String, dynamic>>> getMyProducts() async {
    await _ensureInitialized();
    final response = await _dio!.get('/drm/my-products');
    final data = response.data as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['products'] as List);
  }

  Future<bool> get isLoggedIn async {
    // Check if we have a saved user (session cookie is managed automatically)
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('user');
  }
}
