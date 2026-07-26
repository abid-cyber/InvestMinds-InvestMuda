import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String _tokenKey = 'auth_token';

  static const String baseUrl = 'https://deviation-spur-founding.ngrok-free.dev/api';

  late final Dio _dio;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      ),
    );

    _dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;
        return client;
      },
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.headers['ngrok-skip-browser-warning'] = 'true';
          final token = await getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phoneNumber,
  }) async {
    try {
      final response = await _dio.post(
        '/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
          if (phoneNumber != null && phoneNumber.isNotEmpty)
            'phone_number': phoneNumber,
        },
      );

      final data = response.data as Map<String, dynamic>;

      final token = data['data']?['token'] as String?;
      if (token != null) {
        await saveToken(token);
      }

      return data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/login',
        data: {'email': email, 'password': password},
      );

      final data = response.data as Map<String, dynamic>;

      final token = data['data']?['token'] as String?;
      if (token != null) {
        await saveToken(token);
      }

      return data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/logout');
    } catch (_) {
    } finally {
      await removeToken();
    }
  }

  Future<Map<String, dynamic>> getUser() async {
    try {
      final response = await _dio.get('/user');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getDashboard() async {
    try {
      final response = await _dio.get('/dashboard');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getRiskQuestions() async {
    try {
      final response = await _dio.get('/risk/questions');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> submitRiskProfile(int totalScore) async {
    try {
      final response = await _dio.post(
        '/risk/submit',
        data: {'total_score': totalScore},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getFintechPartners() async {
    try {
      final response = await _dio.get('/fintech');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> connectFintechAccount({
    required int fintechPartnerId,
    required String accountName,
  }) async {
    try {
      final response = await _dio.post(
        '/fintech/connect',
        data: {
          'fintech_partner_id': fintechPartnerId,
          'account_name': accountName,
        },
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> updateRoundUpSettings({
    int? roundupMultiple,
    bool? isRoundUpActive,
  }) async {
    try {
      final payload = <String, dynamic>{};
      if (roundupMultiple != null) payload['roundup_multiple'] = roundupMultiple;
      if (isRoundUpActive != null) payload['is_roundup_active'] = isRoundUpActive;

      final response = await _dio.put(
        '/user/roundup-settings',
        data: payload,
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> sendMockTransaction({
    required String merchantName,
    required double amount,
  }) async {
    try {
      final response = await _dio.post(
        '/webhook/mock-transaction',
        data: {'merchant_name': merchantName, 'amount': amount},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> setInvestmentTarget({
    required double targetAmount,
  }) async {
    try {
      final response = await _dio.post(
        '/investment/target',
        data: {'target_amount': targetAmount},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getInvestmentProducts() async {
    try {
      final response = await _dio.get('/investment/products');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> buyInvestmentProduct({
    required int productId,
    required double amount,
  }) async {
    try {
      final response = await _dio.post(
        '/investment/buy',
        data: {'product_id': productId, 'amount': amount},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> sendAiChatMessage({
    required String message,
  }) async {
    try {
      final response = await _dio.post('/ai/chat', data: {'message': message});
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getAiChatHistory() async {
    try {
      final response = await _dio.get('/ai/history');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getInvestmentRecommendations() async {
    try {
      final response = await _dio.get('/investment/recommendation');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getGamificationStatus() async {
    try {
      final response = await _dio.get('/gamification/status');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getPortfolio() async {
    try {
      final response = await _dio.get('/investment/portfolio');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dio.get('/profile');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  String _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Koneksi timeout. Periksa koneksi internet Anda.';

      case DioExceptionType.connectionError:
        return 'Tidak dapat terhubung ke server. Pastikan backend sudah berjalan.';

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final responseData = e.response?.data;

        if (responseData is Map<String, dynamic>) {
          final message = responseData['message'] as String?;

          final errors = responseData['errors'] as Map<String, dynamic>?;
          if (errors != null) {
            final firstError = errors.values.first;
            if (firstError is List && firstError.isNotEmpty) {
              return firstError.first.toString();
            }
          }

          if (message != null) return message;
        }

        switch (statusCode) {
          case 401:
            return 'Email atau password salah.';
          case 403:
            return 'Akun Anda tidak aktif. Hubungi support.';
          case 422:
            return 'Data yang dikirim tidak valid.';
          case 500:
            return 'Terjadi kesalahan pada server.';
          default:
            return 'Terjadi kesalahan. Kode: $statusCode';
        }

      case DioExceptionType.cancel:
        return 'Request dibatalkan.';

      default:
        return 'Terjadi kesalahan yang tidak diketahui.';
    }
  }
}