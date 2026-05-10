import 'package:dio/dio.dart';
import 'package:flutter_blueprint_example/core/env/env_config.dart';
import 'package:flutter_blueprint_example/core/utils/app_logger.dart';

class ApiInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add API key if configured
    final apiKey = EnvConfig.apiKey;
    if (apiKey.isNotEmpty) {
      options.headers['X-API-Key'] = apiKey;
    }

    AppLogger.debug(
      '${options.method} ${options.uri}',
    );

    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    AppLogger.debug(
      '${response.statusCode} ${response.requestOptions.uri}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.error(
      '${err.response?.statusCode ?? 'N/A'} ${err.requestOptions.uri}',
      err,
    );
    handler.next(err);
  }
}
