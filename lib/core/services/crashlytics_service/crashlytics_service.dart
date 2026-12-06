import 'package:firebase_crashlytics/firebase_crashlytics.dart';

/// Service for handling Firebase Crashlytics error reporting.
/// All methods are silent — failures are swallowed and never block the caller.
class CrashlyticsService {
  static final CrashlyticsService _instance = CrashlyticsService._internal();

  factory CrashlyticsService() {
    return _instance;
  }

  CrashlyticsService._internal();

  final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

  /// Sanitizes a value to one of the types Crashlytics accepts.
  /// Returns null if the value should be skipped entirely.
  Object? _sanitize(Object? value) {
    if (value == null) return null;
    if (value is String || value is bool || value is int || value is double) {
      return value;
    }
    return value.toString();
  }

  /// Report a caught exception to Crashlytics
  Future<void> recordException({
    required Exception exception,
    StackTrace? stackTrace,
    Map<String, dynamic>? context,
  }) async {
    try {
      if (context != null) await setCustomKeys(context);
      await _crashlytics.recordError(exception, stackTrace);
    } catch (_) {}
  }

  /// Record a non-fatal (or fatal) error to Crashlytics
  Future<void> recordError({
    required Object error,
    StackTrace? stackTrace,
    bool fatal = false,
    Map<String, dynamic>? context,
  }) async {
    try {
      if (context != null) await setCustomKeys(context);
      await _crashlytics.recordError(error, stackTrace, fatal: fatal);
    } catch (_) {}
  }

  /// Set a single custom key-value pair for error context
  Future<void> setCustomKey(String key, Object? value) async {
    try {
      final safe = _sanitize(value);
      if (safe == null) return;
      await _crashlytics.setCustomKey(key, safe);
    } catch (_) {}
  }

  /// Set custom keys in batch
  Future<void> setCustomKeys(Map<String, dynamic> keys) async {
    for (final entry in keys.entries) {
      await setCustomKey(entry.key, entry.value);
    }
  }

  /// Set user ID for identifying users in crash reports
  Future<void> setUserId(String userId) async {
    try {
      await _crashlytics.setUserIdentifier(userId);
    } catch (_) {}
  }

  /// Log a message that will appear in crash reports
  void log(String message) {
    try {
      _crashlytics.log(message);
    } catch (_) {}
  }

  /// Send a test crash (for testing purposes only)
  void sendTestCrash() {
    try {
      _crashlytics.crash();
    } catch (_) {}
  }

  /// Clear a custom key by setting it to an empty string
  Future<void> deleteCustomKey(String key) async {
    try {
      await _crashlytics.setCustomKey(key, '');
    } catch (_) {}
  }

  /// Get the raw Crashlytics instance for advanced operations
  FirebaseCrashlytics get instance => _crashlytics;
}