// DEBUG_FILE
import 'dart:async';

import 'package:dio/dio.dart';

enum ApiLogStatus { pending, success, error }

class ApiLogEntry {
  ApiLogEntry({
    required this.id,
    required this.timestamp,
    required this.method,
    required this.url,
    this.requestHeaders,
    this.requestBody,
    this.statusCode,
    this.responseBody,
    this.error,
    this.duration,
    this.status = ApiLogStatus.pending,
  });

  final String id;
  final DateTime timestamp;
  final String method;
  final String url;
  final Map<String, dynamic>? requestHeaders;
  final dynamic requestBody;
  int? statusCode;
  dynamic responseBody;
  String? error;
  Duration? duration;
  ApiLogStatus status;
}

class ApiLogInterceptor extends Interceptor {
  static const int maxEntries = 100;

  static final List<ApiLogEntry> _logs = [];
  static final StreamController<List<ApiLogEntry>> _controller =
      StreamController<List<ApiLogEntry>>.broadcast();

  static List<ApiLogEntry> get logs => List.unmodifiable(_logs.reversed);
  static Stream<List<ApiLogEntry>> get logStream => _controller.stream;

  static void clear() {
    _logs.clear();
    _controller.add(logs);
  }

  String _entryIdFor(RequestOptions options) {
    return '${options.hashCode}_${DateTime.now().microsecondsSinceEpoch}';
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final id = _entryIdFor(options);
    options.extra['_apiLogId'] = id;
    options.extra['_apiLogStart'] = DateTime.now();

    final entry = ApiLogEntry(
      id: id,
      timestamp: DateTime.now(),
      method: options.method,
      url: options.uri.toString(),
      requestHeaders: Map<String, dynamic>.from(options.headers),
      requestBody: options.data,
    );

    _logs.add(entry);
    if (_logs.length > maxEntries) _logs.removeAt(0);
    _controller.add(logs);

    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _finalize(
      response.requestOptions,
      statusCode: response.statusCode,
      responseBody: response.data,
      status: ApiLogStatus.success,
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _finalize(
      err.requestOptions,
      statusCode: err.response?.statusCode,
      responseBody: err.response?.data,
      error: err.message ?? err.toString(),
      status: ApiLogStatus.error,
    );
    handler.next(err);
  }

  void _finalize(
    RequestOptions options, {
    int? statusCode,
    dynamic responseBody,
    String? error,
    required ApiLogStatus status,
  }) {
    final id = options.extra['_apiLogId'] as String?;
    final start = options.extra['_apiLogStart'] as DateTime?;
    if (id == null) return;

    for (final entry in _logs) {
      if (entry.id == id) {
        entry
          ..statusCode = statusCode
          ..responseBody = responseBody
          ..error = error
          ..status = status
          ..duration =
              start != null ? DateTime.now().difference(start) : null;
        break;
      }
    }
    _controller.add(logs);
  }
}
