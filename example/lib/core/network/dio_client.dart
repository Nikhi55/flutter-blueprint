// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  HTTP CLIENT (Dio)                                                        ║
// ║                                                                            ║
// ║  One Dio instance for the whole app, with interceptors in order:          ║
// ║    1. ApiInterceptor       (adds API key + logs)                          ║
// ║    2. CacheInterceptor     (read/write cache, offline fallback)
// ║    3. AuthInterceptor      (adds bearer token, 401 → token refresh)   ║
// ║    4. ErrorInterceptor     (DioException → typed Exception)            ║
// ║    5. SyncQueueInterceptor (queues failed mutations for replay)
// ║    6. ApiLogInterceptor    (records every request for the debug overlay)
// ║                                                                            ║
// ║  Order matters: interceptors run top-down on request and bottom-up on     ║
// ║  response. The cache and sync-queue interceptors sit around the auth      ║
// ║  layer so cached responses don't trigger 401 refreshes.                   ║
// ║                                                                            ║
// ║  createPlainDio() is used inside the auth refresh flow to avoid           ║
// ║  re-triggering the AuthInterceptor recursively.                           ║
// ╚══════════════════════════════════════════════════════════════════════════╝

import 'package:dio/dio.dart';

import 'package:flutter_blueprint_example/core/cache/cache_interceptor.dart';
import 'package:flutter_blueprint_example/core/cache/sync_queue.dart';

import 'package:flutter_blueprint_example/core/constants/api_constants.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter_blueprint_example/core/debug/api_log_interceptor.dart';

import 'package:flutter_blueprint_example/core/network/api_interceptor.dart';
import 'package:flutter_blueprint_example/core/network/auth_interceptor.dart';
import 'package:flutter_blueprint_example/core/network/error_interceptor.dart';

class DioClient {
  DioClient._();

  static Dio createDio({
    required AuthInterceptor authInterceptor,

    CacheInterceptor? cacheInterceptor,
    SyncQueueInterceptor? syncQueueInterceptor,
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

    if (cacheInterceptor != null) {
      dio.interceptors.add(cacheInterceptor);
    }

    dio.interceptors.add(authInterceptor);
    dio.interceptors.add(ErrorInterceptor());

    if (syncQueueInterceptor != null) {
      dio.interceptors.add(syncQueueInterceptor);
    }

    if (kDebugMode) {
      dio.interceptors.add(ApiLogInterceptor());
    }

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
