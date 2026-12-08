/// Whether the device has a network connection.
///
/// "Online" means a network interface is up (Wi-Fi, mobile data, Ethernet…),
/// not that a server is reachable; requests can still fail, and the UI keeps
/// its retry buttons for that.
abstract class IConnectivityService {
  /// Current status.
  Future<bool> isOnline();

  /// Emits whenever the status may have changed (possibly the same value).
  Stream<bool> get onStatusChange;
}
