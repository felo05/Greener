import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/crashlytics_service/i_crashlytics_service.dart';
import '../../../core/services/force_update_service/i_force_update_service.dart';
import '../../../core/services/storage_service/i_storage_service.dart';
import '../../authentication/repository/authentication_repository.dart';

part 'splash_state.dart';

/// Runs the startup checks behind the splash screen and decides the first
/// screen: force update, then onboarding, then main or login.
class SplashCubit extends Cubit<SplashState> {
  SplashCubit({
    required IForceUpdateService forceUpdateService,
    required IAuthenticationRepository authRepository,
    required IStorageService storageService,
    required ICrashlyticsService crashlytics,
  })  : _forceUpdate = forceUpdateService,
        _authRepository = authRepository,
        _storage = storageService,
        _crashlytics = crashlytics,
        super(const SplashLoading());

  final IForceUpdateService _forceUpdate;
  final IAuthenticationRepository _authRepository;
  final IStorageService _storage;
  final ICrashlyticsService _crashlytics;

  Future<void> start() async {
    // Run together: the update check waits on Remote Config, the session on
    // Firebase Auth. Always restore the session, even when it isn't used
    // here: it clears stale local data from a session that has ended.
    final updateRequired = _forceUpdate.isUpdateRequired();
    final loggedIn = _restoreSession();

    final SplashDestination destination;
    if (await updateRequired) {
      destination = SplashDestination.forceUpdate;
    } else if (_storage.isFirstTime()) {
      destination = SplashDestination.onboarding;
    } else {
      destination =
          await loggedIn ? SplashDestination.main : SplashDestination.login;
    }
    if (!isClosed) emit(SplashDone(destination));
  }

  /// A failed restore sends the user to login and doesn't block the app.
  Future<bool> _restoreSession() async {
    try {
      return await _authRepository.restoreSession();
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Could not restore the session, showing login');
      return false;
    }
  }
}
