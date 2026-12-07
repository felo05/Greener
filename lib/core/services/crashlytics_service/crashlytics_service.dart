import 'package:firebase_auth/firebase_auth.dart';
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
    if (!isReportable(error)) return;
    try {
      await _crashlytics.recordError(error, stackTrace, reason: reason);
    } catch (_) {}
  }

  /// Auth errors caused by what the user typed. They are shown to the user
  /// and are not bugs.
  static const _userInputAuthCodes = {
    'invalid-credential',
    'invalid-email',
    'wrong-password',
    'user-not-found',
    'user-disabled',
    'email-already-in-use',
    'weak-password',
    'too-many-requests',
  };

  /// False for errors that are expected in normal use: no connection,
  /// cancellations and wrong sign-in details.
  @visibleForTesting
  static bool isReportable(Object error) {
    if (error is FirebaseAuthException &&
        _userInputAuthCodes.contains(error.code)) {
      return false;
    }
    final failure = mapExceptionToFailure(error);
    return failure is! NetworkFailure && failure is! CancelledFailure;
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
