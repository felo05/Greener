import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/crashlytics_service/i_crashlytics_service.dart';
import '../../../core/services/notification_service/i_notification_service.dart';
import '../../../core/utils/failure.dart';
import '../repository/authentication_repository.dart';

part 'session_state.dart';

/// The signed-in session, provided app-wide.
///
/// [start] runs when the main screen opens; [logout] ends the session.
/// `MyApp` listens for [SessionSignedOut] to clear the user's data from the
/// other app-wide cubits and return to the login screen.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit({
    required IAuthenticationRepository authRepository,
    required INotificationService notificationService,
    required ICrashlyticsService crashlytics,
  })  : _authRepository = authRepository,
        _notifications = notificationService,
        _crashlytics = crashlytics,
        super(const SessionInitial());

  final IAuthenticationRepository _authRepository;
  final INotificationService _notifications;
  final ICrashlyticsService _crashlytics;

  /// Sets up the watering reminders. A failure here is reported but doesn't
  /// stop the app.
  Future<void> start() async {
    emit(const SessionStarted());
    try {
      await _notifications.initialize();
      await _notifications.requestPermissions();
      if (_notifications.hasReminders) {
        await _notifications.startDailyNotifications();
      }
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Could not set up the watering reminders');
    }
  }

  /// See [IAuthenticationRepository.deleteNeedsPassword].
  bool get deleteNeedsPassword => _authRepository.deleteNeedsPassword;

  /// Deletes the account and ends the session. Returns the failure, or null
  /// once the account is gone.
  Future<Failure?> deleteAccount({String? password}) async {
    final result = await _authRepository.deleteAccount(password: password);
    return result.fold((failure) => failure, (_) {
      if (!isClosed) emit(const SessionSignedOut());
      return null;
    });
  }

  /// Signs out. Local data is cleared even if the remote sign-out fails, so
  /// the user is signed out on this device either way.
  Future<void> logout() async {
    await _authRepository.logout();
    if (!isClosed) emit(const SessionSignedOut());
  }
}
