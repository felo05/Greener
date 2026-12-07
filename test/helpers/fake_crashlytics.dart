import 'package:flutter/foundation.dart';
import 'package:greener/core/services/crashlytics_service/i_crashlytics_service.dart';

/// Records what would have been reported, so tests can assert on it.
class FakeCrashlytics implements ICrashlyticsService {
  /// `reason` of every [recordNonFatal] call.
  final List<String> nonFatalReasons = [];

  /// Every [recordError] call's error and context.
  final List<({Object error, Map<String, Object?>? context})> errors = [];

  /// Every breadcrumb passed to [log].
  final List<String> logs = [];

  final Map<String, Object?> customKeys = {};

  @override
  Future<void> recordNonFatal(Object error, StackTrace stackTrace,
      {required String reason}) async {
    nonFatalReasons.add(reason);
  }

  @override
  Future<void> recordError(Object error, StackTrace? stackTrace,
      {bool fatal = false, Map<String, Object?>? context}) async {
    errors.add((error: error, context: context));
  }

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {}

  @override
  Future<void> setCollectionEnabled(bool enabled) async {}

  @override
  Future<void> setUserId(String userId) async {}

  @override
  Future<void> setCustomKey(String key, Object? value) async {
    customKeys[key] = value;
  }

  @override
  void log(String message) => logs.add(message);

  @override
  void sendTestCrash() {}
}
