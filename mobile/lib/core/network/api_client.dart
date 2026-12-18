import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient()
      : _dio = Dio(
          BaseOptions(
            baseUrl: AppConstants.baseUrl,
            connectTimeout: const Duration(seconds: 8),
            receiveTimeout: const Duration(seconds: 8),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_token != null) {
            options.headers['Authorization'] = 'Bearer $_token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          final path = error.requestOptions.path;
          if (error.response?.statusCode == 401 && !path.startsWith('/auth')) {
            onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  String? _token;

  void Function()? onUnauthorized;

  void setToken(String? token) => _token = token;

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get(path, queryParameters: query));

  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? body}) =>
      _send(() => _dio.post(path, data: body));

  Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? body}) =>
      _send(() => _dio.put(path, data: body));

  Future<Map<String, dynamic>> delete(String path) =>
      _send(() => _dio.delete(path));

  Future<Map<String, dynamic>> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final response = await request();
      final data = response.data;
      if (data is Map<String, dynamic>) return data;
      throw const ApiException(
        'Unexpected response from the server',
        type: ApiErrorType.invalidResponse,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
