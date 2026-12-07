import 'package:flutter_bloc/flutter_bloc.dart';

import 'i_crashlytics_service.dart';

/// Watches every cubit: each state change becomes a breadcrumb, and an error
/// a cubit adds (or throws from an event handler) is reported with the
/// cubit's name.
///
/// Only state *types* are logged, never their contents, which can hold
/// personal data (emails, names).
class CrashlyticsBlocObserver extends BlocObserver {
  CrashlyticsBlocObserver(this._crashlytics);

  final ICrashlyticsService _crashlytics;

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    _crashlytics.log('${bloc.runtimeType}: '
        '${change.currentState.runtimeType} -> '
        '${change.nextState.runtimeType}');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    _crashlytics.recordError(error, stackTrace,
        context: {'bloc': bloc.runtimeType.toString()});
    super.onError(bloc, error, stackTrace);
  }
}
