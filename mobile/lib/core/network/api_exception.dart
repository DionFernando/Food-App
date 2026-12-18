import 'dart:io';

import 'package:dio/dio.dart';

enum ApiErrorType {
  network,   
  timeout,   
  unauthorized,
  notFound,    
  conflict,    
  validation,  
  server,      
  invalidResponse,
  unknown,
}

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.type = ApiErrorType.unknown,
    this.statusCode,
    this.data,
  });

  final String message;
  final ApiErrorType type;
  final int? statusCode;
  final Map<String, dynamic>? data; 

  bool get isConnectionProblem =>
      type == ApiErrorType.network || type == ApiErrorType.timeout;

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          'The server took too long to respond',
          type: ApiErrorType.timeout,
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          'Cannot reach the server. Check your internet connection.',
          type: ApiErrorType.network,
        );
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final body = e.response?.data;
        final map = body is Map<String, dynamic> ? body : null;
        return ApiException(
          map?['message']?.toString() ?? 'Request failed ($status)',
          type: _typeForStatus(status),
          statusCode: status,
          data: map,
        );
      default:
        if (e.error is SocketException) {
          return const ApiException(
            'Cannot reach the server. Check your internet connection.',
            type: ApiErrorType.network,
          );
        }
        return ApiException(e.message ?? 'Something went wrong');
    }
  }

  static ApiErrorType _typeForStatus(int? status) {
    if (status == null) return ApiErrorType.unknown;
    if (status == 400) return ApiErrorType.validation;
    if (status == 401) return ApiErrorType.unauthorized;
    if (status == 404) return ApiErrorType.notFound;
    if (status == 409) return ApiErrorType.conflict;
    if (status >= 500) return ApiErrorType.server;
    return ApiErrorType.unknown;
  }

  @override
  String toString() => message;
}
