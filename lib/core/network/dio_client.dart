import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/constants/api_constants.dart';
import 'package:flutter_blueprint/core/network/api_interceptor.dart';
import 'package:flutter_blueprint/core/network/auth_interceptor.dart';
import 'package:flutter_blueprint/core/network/error_interceptor.dart';

class DioClient {
  DioClient._();

  static Dio createDio({
    required AuthInterceptor authInterceptor,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: ApiConstants.sendTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      ApiInterceptor(),
      authInterceptor,
      ErrorInterceptor(),
    ]);

    return dio;
  }

  /// Creates a plain Dio instance without auth interceptor.
  /// Used for token refresh to avoid circular interceptor calls.
  static Dio createPlainDio() {
    return Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: ApiConstants.sendTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
  }
}
