import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_blueprint_example/core/network/network_info.dart';
import 'package:flutter_blueprint_example/core/utils/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SyncQueueStatus {
  const SyncQueueStatus({
    required this.pendingCount,
    required this.isSyncing,
  });

  final int pendingCount;
  final bool isSyncing;
}

class SyncQueue {
  SyncQueue({
    required SharedPreferences prefs,
    required NetworkInfo networkInfo,
  }) : _prefs = prefs,
       _networkInfo = networkInfo;

  final SharedPreferences _prefs;
  final NetworkInfo _networkInfo;

  static const String _queueKey = 'sync_queue_pending';
  final StreamController<SyncQueueStatus> _statusController =
      StreamController<SyncQueueStatus>.broadcast();
  bool _syncing = false;

  Stream<SyncQueueStatus> get statusStream => _statusController.stream;

  int get pendingCount => _read().length;

  List<Map<String, dynamic>> _read() {
    final raw = _prefs.getString(_queueKey);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } on Object catch (_) {
      return [];
    }
  }

  Future<void> _write(List<Map<String, dynamic>> queue) async {
    await _prefs.setString(_queueKey, jsonEncode(queue));
    _emit();
  }

  void _emit() {
    _statusController.add(
      SyncQueueStatus(pendingCount: pendingCount, isSyncing: _syncing),
    );
  }

  Future<void> enqueue(RequestOptions options) async {
    final queue = _read()
      ..add({
        'method': options.method,
        'path': options.path,
        'baseUrl': options.baseUrl,
        'headers': options.headers,
        'data': options.data,
        'queryParameters': options.queryParameters,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    await _write(queue);
    AppLogger.info('SyncQueue: enqueued ${options.method} ${options.path}');
  }

  Future<void> processQueue(Dio dio) async {
    if (_syncing) return;
    final queue = _read();
    if (queue.isEmpty) return;

    _syncing = true;
    _emit();

    final remaining = <Map<String, dynamic>>[];

    for (final entry in queue) {
      try {
        await dio.request<dynamic>(
          entry['path'] as String,
          data: entry['data'],
          queryParameters: (entry['queryParameters'] as Map?)
              ?.cast<String, dynamic>(),
          options: Options(
            method: entry['method'] as String,
            headers: (entry['headers'] as Map?)?.cast<String, dynamic>(),
          ),
        );
        AppLogger.info(
          'SyncQueue: replayed ${entry['method']} ${entry['path']}',
        );
      } on Object catch (e) {
        AppLogger.warning('SyncQueue: replay failed, will retry: $e');
        remaining.add(entry);
      }
    }

    await _write(remaining);
    _syncing = false;
    _emit();
  }

  Future<void> clear() async {
    await _prefs.remove(_queueKey);
    _emit();
  }

  void dispose() {
    _statusController.close();
  }

  /// Convenience: listen for connectivity changes and auto-process.
  /// Caller supplies the Dio instance lazily to avoid circular DI.
  StreamSubscription<bool> watchConnectivity(Dio Function() dioProvider) {
    return _networkInfo.onConnectivityChanged.listen((connected) {
      if (connected) {
        processQueue(dioProvider());
      }
    });
  }
}

/// Dio interceptor that enqueues mutating requests on network failure.
/// Does NOT depend on Dio to avoid circular DI.
/// Call [SyncQueue.watchConnectivity] separately to trigger replays.
class SyncQueueInterceptor extends Interceptor {
  SyncQueueInterceptor({required SyncQueue syncQueue}) : _syncQueue = syncQueue;

  final SyncQueue _syncQueue;

  static const Set<String> _mutatingMethods = {
    'POST',
    'PUT',
    'PATCH',
    'DELETE',
  };

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isMutating = _mutatingMethods.contains(options.method.toUpperCase());
    final isNetworkError =
        err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout;

    if (isMutating && isNetworkError) {
      await _syncQueue.enqueue(options);
      return handler.resolve(
        Response<dynamic>(
          requestOptions: options,
          statusCode: 202,
          data: {'queued': true, 'message': 'Request queued for sync'},
        ),
      );
    }

    handler.next(err);
  }
}
