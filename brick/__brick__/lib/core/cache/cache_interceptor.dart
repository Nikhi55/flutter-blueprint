// CACHE_FILE
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:{{project_name.snakeCase()}}/core/cache/cache_manager.dart';
import 'package:{{project_name.snakeCase()}}/core/cache/cache_policy.dart';
import 'package:{{project_name.snakeCase()}}/core/error/exceptions.dart';
import 'package:{{project_name.snakeCase()}}/core/network/network_info.dart';

class CacheInterceptor extends Interceptor {
  CacheInterceptor({
    required CacheManager cacheManager,
    required NetworkInfo networkInfo,
  })  : _cache = cacheManager,
        _networkInfo = networkInfo;

  final CacheManager _cache;
  final NetworkInfo _networkInfo;

  static const String _cacheHitHeader = 'x-cache';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Only cache GET requests
    if (options.method.toUpperCase() != 'GET') {
      return handler.next(options);
    }

    final policy = options.cachePolicy;

    if (policy == CachePolicy.networkOnly) {
      return handler.next(options);
    }

    final key = CacheManager.cacheKey(options);
    final cached = await _cache.get(key);

    switch (policy) {
      case CachePolicy.cacheOnly:
        if (cached != null) {
          return handler.resolve(_buildCachedResponse(options, cached));
        }
        return handler.reject(
          DioException(
            requestOptions: options,
            error: const CacheException(message: 'No cached data available'),
          ),
        );

      case CachePolicy.cacheFirst:
        if (cached != null) {
          return handler.resolve(_buildCachedResponse(options, cached));
        }
        return handler.next(options);

      case CachePolicy.networkFirst:
        final connected = await _networkInfo.isConnected;
        if (!connected && cached != null) {
          return handler.resolve(_buildCachedResponse(options, cached));
        }
        return handler.next(options);

      case CachePolicy.networkOnly:
        return handler.next(options);
    }
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final options = response.requestOptions;
    final policy = options.cachePolicy;

    if (options.method.toUpperCase() == 'GET' &&
        policy != CachePolicy.networkOnly &&
        policy != CachePolicy.cacheOnly) {
      try {
        final body = jsonEncode(response.data);
        await _cache.put(
          CacheManager.cacheKey(options),
          body,
          maxAge: options.cacheMaxAge,
        );
      } on Object catch (_) {
        // Non-JSON responses are skipped silently.
      }
    }

    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final policy = options.cachePolicy;

    final isNetworkError = err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout;

    if (options.method.toUpperCase() == 'GET' &&
        isNetworkError &&
        (policy == CachePolicy.cacheFirst ||
            policy == CachePolicy.networkFirst)) {
      final cached = await _cache.get(CacheManager.cacheKey(options));
      if (cached != null) {
        return handler.resolve(_buildCachedResponse(options, cached));
      }
    }

    handler.next(err);
  }

  Response<dynamic> _buildCachedResponse(
    RequestOptions options,
    String cachedData,
  ) {
    dynamic decoded;
    try {
      decoded = jsonDecode(cachedData);
    } on Object catch (_) {
      decoded = cachedData;
    }
    return Response<dynamic>(
      requestOptions: options,
      statusCode: 200,
      data: decoded,
      headers: Headers.fromMap({
        _cacheHitHeader: ['HIT'],
      }),
    );
  }
}
