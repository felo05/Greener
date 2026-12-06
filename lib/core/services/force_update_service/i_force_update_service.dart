/// Blocks old app versions: Remote Config holds the minimum version per
/// platform and a switch to turn the check on.
abstract class IForceUpdateService {
  /// Whether this build is older than the minimum version. Fetches Remote
  /// Config first; any failure counts as "no update needed", so a config or
  /// network problem can never lock users out.
  Future<bool> isUpdateRequired();

  Future<({String current, String minimum})> getVersionInfo();

  String get updateMessage;

  /// "Play Store" or "App Store".
  String get storeName;

  /// Opens this app's store page. Returns false if it couldn't be opened.
  Future<bool> openStore();
}
