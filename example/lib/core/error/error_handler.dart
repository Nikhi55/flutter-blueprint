import 'package:flutter/foundation.dart';
import 'package:flutter_blueprint_example/core/error/crash_reporter.dart';
import 'package:flutter_blueprint_example/core/utils/app_logger.dart';

void setupErrorHandling(CrashReporter crashReporter) {
  FlutterError.onError = (details) {
    AppLogger.error(
      'Flutter framework error',
      details.exception,
      details.stack,
    );
    if (!kDebugMode) {
      crashReporter.report(
        details.exception,
        details.stack ?? StackTrace.empty,
      );
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Uncaught async error', error, stack);
    if (!kDebugMode) {
      crashReporter.report(error, stack);
    }
    return true;
  };
}
