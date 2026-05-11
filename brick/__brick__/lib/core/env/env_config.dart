// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  ENV CONFIG                                                               ║
// ║                                                                            ║
// ║  Reads .env.{dev,staging,prod} based on --dart-define=ENV=...             ║
// ║                                                                            ║
// ║  Run with:                                                                ║
// ║    flutter run --dart-define=ENV=dev                                      ║
// ║    flutter run --dart-define=ENV=staging                                  ║
// ║    flutter run --dart-define=ENV=prod                                     ║
// ║                                                                            ║
// ║  To add a new env variable:                                               ║
// ║    1. Add it to all three .env.* files (and .env.example)                 ║
// ║    2. Expose it here as a static getter                                   ║
// ║                                                                            ║
// ║  ⚠️ Don't put real secrets in .env files. They're for non-sensitive       ║
// ║     config only. Real secrets belong in platform secure storage or         ║
// ║     in CI variables injected at build time.                                ║
// ╚══════════════════════════════════════════════════════════════════════════╝

import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  EnvConfig._();

  static String get baseUrl => dotenv.env['BASE_URL'] ?? '';
  static String get apiKey => dotenv.env['API_KEY'] ?? '';
  static String get env => dotenv.env['ENV'] ?? 'dev';

  static bool get isDev => env == 'dev';
  static bool get isStaging => env == 'staging';
  static bool get isProduction => env == 'prod';

  static Future<void> load() async {
    const environment = String.fromEnvironment('ENV', defaultValue: 'dev');
    await dotenv.load(fileName: '.env.$environment');
  }
}
