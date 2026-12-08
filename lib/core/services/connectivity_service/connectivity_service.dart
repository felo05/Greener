import 'package:connectivity_plus/connectivity_plus.dart';

import 'i_connectivity_service.dart';

/// [IConnectivityService] backed by `connectivity_plus`.
class ConnectivityService implements IConnectivityService {
  ConnectivityService(this._connectivity);

  final Connectivity _connectivity;

  static bool _isOnline(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  @override
  Future<bool> isOnline() async =>
      _isOnline(await _connectivity.checkConnectivity());

  @override
  Stream<bool> get onStatusChange =>
      _connectivity.onConnectivityChanged.map(_isOnline);
}
