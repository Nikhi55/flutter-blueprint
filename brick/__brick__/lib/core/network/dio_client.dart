import 'package:dio/dio.dart';
// CACHE_START
import 'package:flutter_blueprint/core/cache/cache_interceptor.dart';
import 'package:flutter_blueprint/core/cache/sync_queue.dart';
// CACHE_END
import 'package:flutter_blueprint/core/constants/api_constants.dart';
// DEBUG_START
import 'package:flutter/foundation.dart';
import 'package:flutter_blueprint/core/debug/api_log_interceptor.dart';
// DEBUG_END
import 'package:flutter_blueprint/core/network/api_interceptor.dart';
import 'package:flutter_blueprint/core/network/auth_interceptor.dart';
import 'package:flutter_blueprint/core/network/error_interceptor.dart';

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
