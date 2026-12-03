import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

class ApiService {
  late final Dio dio;

  // Reuse SharedPreferences initialization.
  late final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();

  ApiService() {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,

        // Faster failure detection when the backend is unreachable.
        connectTimeout: const Duration(seconds: 5),

        // Maximum time to wait for the server response.
        receiveTimeout: const Duration(seconds: 10),

        // Maximum time allowed to send request data.
        sendTimeout: const Duration(seconds: 10),

        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final prefs = await _prefs;
            final token = prefs.getString('token');

            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }

            handler.next(options);
          } catch (e) {
            handler.reject(
              DioException(
                requestOptions: options,
                error: e,
                type: DioExceptionType.unknown,
              ),
            );
          }
        },
      ),
    );
  }

  // ============================================
  // GET
  // ============================================

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await dio.get(path, queryParameters: queryParameters);

    return response.data;
  }

  // ============================================
  // POST
  // ============================================

  Future<dynamic> post(String path, {Map<String, dynamic>? data}) async {
    final response = await dio.post(path, data: data);

    return response.data;
  }

  // ============================================
  // PUT
  // ============================================

  Future<dynamic> put(String path, {Map<String, dynamic>? data}) async {
    final response = await dio.put(path, data: data);

    return response.data;
  }

  // ============================================
  // DELETE
  // ============================================

  Future<dynamic> delete(String path) async {
    final response = await dio.delete(path);

    return response.data;
  }
}
