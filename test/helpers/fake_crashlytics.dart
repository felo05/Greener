import 'package:flutter/foundation.dart';
import 'package:greener/core/services/crashlytics_service/i_crashlytics_service.dart';

/// Records what would have been reported, so tests can assert on it.
class FakeCrashlytics implements ICrashlyticsService {
  /// `reason` of every [recordNonFatal] call.
  final List<String> nonFatalReasons = [];

  @override
  Future<void> recordNonFatal(Object error, StackTrace stackTrace,
      {required String reason}) async {
    nonFatalReasons.add(reason);
  }

  @override
  Future<void> recordError(Object error, StackTrace? stackTrace,
      {bool fatal = false, Map<String, Object?>? context}) async {}

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {}

  @override
  Future<void> setCollectionEnabled(bool enabled) async {}

  @override
  Future<void> setUserId(String userId) async {}

  @override
  Future<void> setCustomKey(String key, Object? value) async {}

  @override
  void log(String message) {}

  @override
  void sendTestCrash() {}
}
