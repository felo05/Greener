import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'i_connectivity_service.dart';

/// App-wide online/offline status: `true` while online.
///
/// Starts as online so nothing flashes an offline banner before the first
/// check answers.
class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit(this._service) : super(true);

  final IConnectivityService _service;
  StreamSubscription<bool>? _subscription;

  bool get isOnline => state;

  /// Reads the current status and follows later changes.
  Future<void> start() async {
    _subscription ??= _service.onStatusChange.listen(_set);
    try {
      _set(await _service.isOnline());
    } catch (_) {
      // Unknown: keep assuming online rather than blocking the UI.
    }
  }

  void _set(bool online) {
    if (!isClosed && online != state) emit(online);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
