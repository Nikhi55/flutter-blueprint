// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  ENTRY POINT                                                              ║
// ║                                                                            ║
// ║  Order matters here:                                                       ║
// ║    1. ensureInitialized()  — required for any async work pre-runApp        ║
// ║    2. EnvConfig.load()     — loads .env.{dev,staging,prod} based on        ║
// ║                              --dart-define=ENV=...                         ║
// ║    3. setupErrorHandling   — installs FlutterError.onError + zone guard    ║
// ║
// ║    4. ProviderScope        — Riverpod root container
// ║                                                                            ║
// ║  To swap crash reporting (Firebase Crashlytics, Sentry, etc.):             ║
// ║    Implement `CrashReporter` from core/error/crash_reporter.dart and       ║
// ║    pass an instance to setupErrorHandling() below.                         ║
// ╚══════════════════════════════════════════════════════════════════════════╝

import 'package:flutter/material.dart';

import 'package:flutter_blueprint_example/core/di/providers.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_blueprint_example/app.dart';
import 'package:flutter_blueprint_example/core/env/env_config.dart';
import 'package:flutter_blueprint_example/core/error/crash_reporter.dart';
import 'package:flutter_blueprint_example/core/error/error_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment config
  await EnvConfig.load();

  // Setup global error handling
  final crashReporter = NoOpCrashReporter();
  setupErrorHandling(crashReporter);

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const App(),
    ),
  );
}
