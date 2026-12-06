import '../../../feature/authentication/model/user_model.dart';

/// Local key-value storage.
///
/// Reads are synchronous. Writes return a [Future] that completes once the
/// value is persisted to disk; callers should `await` it before relying on
/// the data surviving an app restart (e.g. before navigating after login).
abstract class IStorageService {
  Future<void> initialize();

  UserModel? getUser();
  Future<void> setUser(UserModel user);
  Future<void> removeUser();

  String? getId();
  Future<void> setId(String id);
  Future<void> removeId();

  bool isFirstTime();
  Future<void> inFirstTime();

  List<Map<String, dynamic>> getNotificationData();

  /// Saves reminder data keyed by its int `id`; entries without one are ignored.
  Future<void> addNotificationData(Map<String, dynamic> data);
  Future<void> removeNotificationData(int id);
  Future<void> clearNotificationData();
}
