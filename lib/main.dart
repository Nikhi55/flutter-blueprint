import 'package:flutter/material.dart';
// BLOC_START
import 'package:flutter_blueprint/core/di/injection.dart';
// BLOC_END
// RIVERPOD_START
import 'package:flutter_riverpod/flutter_riverpod.dart';
// RIVERPOD_END
import 'package:flutter_blueprint/app.dart';
import 'package:flutter_blueprint/core/env/env_config.dart';
import 'package:flutter_blueprint/core/error/crash_reporter.dart';
import 'package:flutter_blueprint/core/error/error_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment config
  await EnvConfig.load();

  // Setup global error handling
  final crashReporter = NoOpCrashReporter();
  setupErrorHandling(crashReporter);

  // BLOC_START
  // Initialize dependency injection
  await configureDependencies();
  // BLOC_END

  runApp(
    // RIVERPOD_START
    const ProviderScope(child: App()),
    // RIVERPOD_END
    // BLOC_START
    const App(),
    // BLOC_END
  );
}
