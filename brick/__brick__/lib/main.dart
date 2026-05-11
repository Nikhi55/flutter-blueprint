// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  ENTRY POINT                                                              ║
// ║                                                                            ║
// ║  Order matters here:                                                       ║
// ║    1. ensureInitialized()  — required for any async work pre-runApp        ║
// ║    2. EnvConfig.load()     — loads .env.{dev,staging,prod} based on        ║
// ║                              --dart-define=ENV=...                         ║
// ║    3. setupErrorHandling   — installs FlutterError.onError + zone guard    ║
// ║    {{#use_bloc}}4. configureDependencies — registers GetIt singletons{{/use_bloc}}
// ║    {{#use_riverpod}}4. ProviderScope        — Riverpod root container{{/use_riverpod}}
// ║                                                                            ║
// ║  To swap crash reporting (Firebase Crashlytics, Sentry, etc.):             ║
// ║    Implement `CrashReporter` from core/error/crash_reporter.dart and       ║
// ║    pass an instance to setupErrorHandling() below.                         ║
// ╚══════════════════════════════════════════════════════════════════════════╝

import 'package:flutter/material.dart';
{{#use_bloc}}
import 'package:{{project_name.snakeCase()}}/core/di/injection.dart';
{{/use_bloc}}
{{#use_riverpod}}
{{#include_cache}}
import 'package:{{project_name.snakeCase()}}/core/di/providers.dart';
{{/include_cache}}
import 'package:flutter_riverpod/flutter_riverpod.dart';
{{#include_cache}}
import 'package:shared_preferences/shared_preferences.dart';
{{/include_cache}}
{{/use_riverpod}}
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

{{#use_bloc}}
  // Initialize dependency injection
  await configureDependencies();
{{/use_bloc}}

{{#use_riverpod}}
{{#include_cache}}
  final prefs = await SharedPreferences.getInstance();
{{/include_cache}}
{{/use_riverpod}}

  runApp(
{{#use_riverpod}}
{{#include_cache}}
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const App(),
    ),
{{/include_cache}}
{{^include_cache}}
    const ProviderScope(child: App()),
{{/include_cache}}
{{/use_riverpod}}
{{#use_bloc}}
    const App(),
{{/use_bloc}}
  );
}
