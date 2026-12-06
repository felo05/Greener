import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../../utils/failure.dart';
import 'i_crashlytics_service.dart';

class CrashlyticsService implements ICrashlyticsService {
  CrashlyticsService(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;

  @override
  Future<void> setCollectionEnabled(bool enabled) async {
    try {
      await _crashlytics.setCrashlyticsCollectionEnabled(enabled);
    } catch (_) {}
  }

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {
    try {
      await _crashlytics.recordFlutterFatalError(details);
    } catch (_) {}
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
    Map<String, Object?>? context,
  }) async {
    try {
      if (context != null) {
        for (final entry in context.entries) {
          await setCustomKey(entry.key, entry.value);
        }
      }
      await _crashlytics.recordError(error, stackTrace, fatal: fatal);
    } catch (_) {}
  }

  @override
  Future<void> recordNonFatal(
    Object error,
    StackTrace stackTrace, {
    required String reason,
  }) async {
    debugPrint('$reason: $error');
    final failure = mapExceptionToFailure(error);
    if (failure is NetworkFailure || failure is CancelledFailure) return;
    try {
      await _crashlytics.recordError(error, stackTrace, reason: reason);
    } catch (_) {}
  }

  @override
  Future<void> setUserId(String userId) async {
    try {
      await _crashlytics.setUserIdentifier(userId);
    } catch (_) {}
  }

  @override
  Future<void> setCustomKey(String key, Object? value) async {
    if (value == null) return;
    try {
      // Crashlytics only accepts String, bool, int and double.
      final safe = value is String || value is bool || value is num
          ? value
          : value.toString();
      await _crashlytics.setCustomKey(key, safe);
    } catch (_) {}
  }

  @override
  void log(String message) {
    try {
      _crashlytics.log(message);
    } catch (_) {}
  }

  @override
  void sendTestCrash() => _crashlytics.crash();
}
