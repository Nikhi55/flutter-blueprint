import 'dart:async';

import 'package:dio/dio.dart';
import 'package:{{project_name.snakeCase()}}/core/constants/api_constants.dart';
import 'package:{{project_name.snakeCase()}}/core/constants/app_constants.dart';
import 'package:{{project_name.snakeCase()}}/core/network/dio_client.dart';
import 'package:{{project_name.snakeCase()}}/core/utils/app_logger.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required FlutterSecureStorage secureStorage,
  }) : _secureStorage = secureStorage;

  final FlutterSecureStorage _secureStorage;
  Completer<void>? _refreshCompleter;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.read(key: AppConstants.accessTokenKey);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    // Avoid refreshing for the refresh endpoint itself
    if (err.requestOptions.path == ApiConstants.refreshToken) {
      return handler.next(err);
    }

    try {
      await _refreshToken();

      // Retry the original request with new token
      final token = await _secureStorage.read(key: AppConstants.accessTokenKey);
      final options = err.requestOptions;
      options.headers['Authorization'] = 'Bearer $token';

      final response = await DioClient.createPlainDio().fetch<dynamic>(options);
      return handler.resolve(response);
    } on Object catch (_) {
      // Refresh failed — clear tokens and reject
      await _secureStorage.delete(key: AppConstants.accessTokenKey);
      await _secureStorage.delete(key: AppConstants.refreshTokenKey);
      return handler.next(err);
    }
  }

  Future<void> _refreshToken() async {
    // If a refresh is already in progress, wait for it
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<void>();

    try {
      final refreshToken = await _secureStorage.read(
        key: AppConstants.refreshTokenKey,
      );

      if (refreshToken == null) {
        throw Exception('No refresh token available');
      }

      final dio = DioClient.createPlainDio();
      final response = await dio.post<Map<String, dynamic>>(
        ApiConstants.refreshToken,
        data: {'refresh_token': refreshToken},
      );

      final data = response.data;
      if (data != null) {
        await _secureStorage.write(
          key: AppConstants.accessTokenKey,
          value: data['access_token'] as String?,
        );
        await _secureStorage.write(
          key: AppConstants.refreshTokenKey,
          value: data['refresh_token'] as String?,
        );
      }

      _refreshCompleter!.complete();
    } on Object catch (e) {
      AppLogger.error('Token refresh failed', e);
      _refreshCompleter!.completeError(e);
      rethrow;
    } finally {
      _refreshCompleter = null;
    }
  }
}
