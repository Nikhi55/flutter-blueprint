// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  HTTP CLIENT (Dio)                                                        ║
// ║                                                                            ║
// ║  One Dio instance for the whole app, with interceptors in order:          ║
// ║    1. ApiInterceptor       (adds API key + logs)                          ║
// ║    {{#include_cache}}2. CacheInterceptor     (read/write cache, offline fallback)    {{/include_cache}}{{^include_cache}}—{{/include_cache}}
// ║    {{#include_cache}}3{{/include_cache}}{{^include_cache}}2{{/include_cache}}. AuthInterceptor      (adds bearer token, 401 → token refresh)   ║
// ║    {{#include_cache}}4{{/include_cache}}{{^include_cache}}3{{/include_cache}}. ErrorInterceptor     (DioException → typed Exception)            ║
// ║    {{#include_cache}}5. SyncQueueInterceptor (queues failed mutations for replay)    {{/include_cache}}{{^include_cache}}—{{/include_cache}}
// ║    {{#include_debug}}6. ApiLogInterceptor    (records every request for the debug overlay){{/include_debug}}{{^include_debug}}—{{/include_debug}}
// ║                                                                            ║
// ║  Order matters: interceptors run top-down on request and bottom-up on     ║
// ║  response. The cache and sync-queue interceptors sit around the auth      ║
// ║  layer so cached responses don't trigger 401 refreshes.                   ║
// ║                                                                            ║
// ║  createPlainDio() is used inside the auth refresh flow to avoid           ║
// ║  re-triggering the AuthInterceptor recursively.                           ║
// ╚══════════════════════════════════════════════════════════════════════════╝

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
