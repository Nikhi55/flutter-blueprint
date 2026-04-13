import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/error/exceptions.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw const NetworkException(message: 'Connection timed out');

      case DioExceptionType.connectionError:
        throw const NetworkException(message: 'No internet connection');

      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        final data = err.response?.data;
        final message = data is Map<String, dynamic>
            ? (data['message'] as String?) ?? 'Server error'
            : 'Server error';

        if (statusCode == 401) {
          throw AuthException(message: message);
        }

        throw ServerException(
          message: message,
          statusCode: statusCode,
        );

      case DioExceptionType.cancel:
        throw const ServerException(message: 'Request cancelled');

      case DioExceptionType.badCertificate:
        throw const ServerException(message: 'Bad certificate');

      case DioExceptionType.unknown:
        if (err.error != null && err.error is NetworkException) {
          throw err.error! as NetworkException;
        }
        throw ServerException(
          message: err.message ?? 'An unexpected error occurred',
        );
    }
  }
}
