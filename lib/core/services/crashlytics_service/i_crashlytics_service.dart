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

  /// Records an error the app recovered from (fell back to a default,
  /// skipped a step). [reason] says what was being done. Expected errors
  /// (no connection, cancellations, wrong sign-in details) are not reported:
  /// they are not bugs and would bury the real ones.
  Future<void> recordNonFatal(
    Object error,
    StackTrace stackTrace, {
    required String reason,
  });

  /// Ties reports to a user. Pass an empty string to clear it on logout.
  Future<void> setUserId(String userId);

  Future<void> setCustomKey(String key, Object? value);

  /// Adds a breadcrumb that appears with the next report.
  void log(String message);

  /// Crashes the app on purpose, to check reports reach the console.
  void sendTestCrash();
}
