import '../../utils/failure.dart';
import 'i_crashlytics_service.dart';

extension ReportFailure on ICrashlyticsService {
  /// For a repository's catch block: reports [error] as a non-fatal (expected
  /// errors such as being offline are skipped, see
  /// [ICrashlyticsService.recordNonFatal]) and returns the [Failure] to show.
  ///
  /// ```dart
  /// } catch (e, stack) {
  ///   return Left(await _crashlytics.reportFailure(e, stack,
  ///       reason: 'Search failed'));
  /// }
  /// ```
  Future<Failure> reportFailure(
    Object error,
    StackTrace stackTrace, {
    required String reason,
    String? fallbackMessage,
  }) async {
    await recordNonFatal(error, stackTrace, reason: reason);
    return mapExceptionToFailure(error, fallbackMessage: fallbackMessage);
  }
}
