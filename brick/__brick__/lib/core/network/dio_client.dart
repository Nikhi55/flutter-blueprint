import 'package:dio/dio.dart';
// CACHE_START
import 'package:{{project_name.snakeCase()}}/core/cache/cache_interceptor.dart';
import 'package:{{project_name.snakeCase()}}/core/cache/sync_queue.dart';
// CACHE_END
import 'package:{{project_name.snakeCase()}}/core/constants/api_constants.dart';
// DEBUG_START
import 'package:flutter/foundation.dart';
import 'package:{{project_name.snakeCase()}}/core/debug/api_log_interceptor.dart';
// DEBUG_END
import 'package:{{project_name.snakeCase()}}/core/network/api_interceptor.dart';
import 'package:{{project_name.snakeCase()}}/core/network/auth_interceptor.dart';
import 'package:{{project_name.snakeCase()}}/core/network/error_interceptor.dart';

class DioClient {
  DioClient._();

  static Dio createDio({
    required AuthInterceptor authInterceptor,
    // CACHE_START
    CacheInterceptor? cacheInterceptor,
    SyncQueueInterceptor? syncQueueInterceptor,
    // CACHE_END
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

    dio.interceptors.add(ApiInterceptor());
    // CACHE_START
    if (cacheInterceptor != null) {
      dio.interceptors.add(cacheInterceptor);
    }
    // CACHE_END
    dio.interceptors.add(authInterceptor);
    dio.interceptors.add(ErrorInterceptor());
    // CACHE_START
    if (syncQueueInterceptor != null) {
      dio.interceptors.add(syncQueueInterceptor);
    }
    // CACHE_END
    // DEBUG_START
    if (kDebugMode) {
      dio.interceptors.add(ApiLogInterceptor());
    }
    // DEBUG_END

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
