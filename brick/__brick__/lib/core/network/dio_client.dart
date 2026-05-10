import 'package:dio/dio.dart';
{{#include_cache}}
import 'package:{{project_name.snakeCase()}}/core/cache/cache_interceptor.dart';
import 'package:{{project_name.snakeCase()}}/core/cache/sync_queue.dart';
{{/include_cache}}
import 'package:{{project_name.snakeCase()}}/core/constants/api_constants.dart';
{{#include_debug}}
import 'package:flutter/foundation.dart';
import 'package:{{project_name.snakeCase()}}/core/debug/api_log_interceptor.dart';
{{/include_debug}}
import 'package:{{project_name.snakeCase()}}/core/network/api_interceptor.dart';
import 'package:{{project_name.snakeCase()}}/core/network/auth_interceptor.dart';
import 'package:{{project_name.snakeCase()}}/core/network/error_interceptor.dart';

class DioClient {
  DioClient._();

  static Dio createDio({
    required AuthInterceptor authInterceptor,
{{#include_cache}}
    CacheInterceptor? cacheInterceptor,
    SyncQueueInterceptor? syncQueueInterceptor,
{{/include_cache}}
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
{{#include_cache}}
    if (cacheInterceptor != null) {
      dio.interceptors.add(cacheInterceptor);
    }
{{/include_cache}}
    dio.interceptors.add(authInterceptor);
    dio.interceptors.add(ErrorInterceptor());
{{#include_cache}}
    if (syncQueueInterceptor != null) {
      dio.interceptors.add(syncQueueInterceptor);
    }
{{/include_cache}}
{{#include_debug}}
    if (kDebugMode) {
      dio.interceptors.add(ApiLogInterceptor());
    }
{{/include_debug}}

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
