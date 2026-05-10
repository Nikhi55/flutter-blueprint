import 'package:flutter/material.dart';
// BLOC_START
import 'package:flutter_blueprint/core/di/injection.dart';
// BLOC_END
// RIVERPOD_START
// CACHE_START
import 'package:flutter_blueprint/core/di/providers.dart';
// CACHE_END
import 'package:flutter_riverpod/flutter_riverpod.dart';
// CACHE_START
import 'package:shared_preferences/shared_preferences.dart';
// CACHE_END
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
