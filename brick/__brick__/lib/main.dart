import 'package:flutter/material.dart';
// BLOC_START
import 'package:{{project_name.snakeCase()}}/core/di/injection.dart';
// BLOC_END
// RIVERPOD_START
// CACHE_START
import 'package:{{project_name.snakeCase()}}/core/di/providers.dart';
// CACHE_END
import 'package:flutter_riverpod/flutter_riverpod.dart';
// CACHE_START
import 'package:shared_preferences/shared_preferences.dart';
// CACHE_END
// RIVERPOD_END
import 'package:{{project_name.snakeCase()}}/app.dart';
import 'package:{{project_name.snakeCase()}}/core/env/env_config.dart';
import 'package:{{project_name.snakeCase()}}/core/error/crash_reporter.dart';
import 'package:{{project_name.snakeCase()}}/core/error/error_handler.dart';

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

  // RIVERPOD_START
  // CACHE_START
  final prefs = await SharedPreferences.getInstance();
  // CACHE_END
  // RIVERPOD_END

  runApp(
    // RIVERPOD_START
    // CACHE_START
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const App(),
    ),
    // CACHE_END
    // CACHE_OFF_START
    const ProviderScope(child: App()),
    // CACHE_OFF_END
    // RIVERPOD_END
    // BLOC_START
    const App(),
    // BLOC_END
  );
}
