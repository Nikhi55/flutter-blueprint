abstract class CrashReporter {
  Future<void> report(Object error, StackTrace stackTrace);
  Future<void> log(String message);
  Future<void> setUser({required String id, String? email, String? name});
}

/// Default crash reporter that does nothing.
/// Replace with Firebase Crashlytics, Sentry, or any other service.
class NoOpCrashReporter implements CrashReporter {
  @override
  Future<void> report(Object error, StackTrace stackTrace) async {}

  @override
  Future<void> log(String message) async {}

  @override
  Future<void> setUser({
    required String id,
    String? email,
    String? name,
  }) async {}
}
