abstract class IForceUpdateService {
  String getStoreName();
  Future<bool> openAndroidStore();
  Future<bool> openIosStore();
  Future<bool> checkForceUpdate();
  Future<Map<String, String>> getVersionInfo();
  String getUpdateMessage();
  Future<bool> openStore();
}
