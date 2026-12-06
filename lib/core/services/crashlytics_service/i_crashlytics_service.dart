import 'package:flutter/foundation.dart';

/// Crash and error reporting. Every method is best effort: a reporting
/// failure is swallowed and never reaches the caller.
abstract class ICrashlyticsService {
  /// Turns report sending on or off (off in debug builds).
  Future<void> setCollectionEnabled(bool enabled);

  /// Records a Flutter framework error (build/layout/paint) as fatal.
  Future<void> recordFlutterError(FlutterErrorDetails details);

  /// Records an error. [context] is attached as custom keys.
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
    Map<String, Object?>? context,
  });

  /// Ties reports to a user. Pass an empty string to clear it on logout.
  Future<void> setUserId(String userId);

  Future<void> setCustomKey(String key, Object? value);

  /// Adds a breadcrumb that appears with the next report.
  void log(String message);

  /// Crashes the app on purpose, to check reports reach the console.
  void sendTestCrash();
}
