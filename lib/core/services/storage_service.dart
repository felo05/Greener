import 'package:hive_ce_flutter/adapters.dart';

import '../../feature/authentication/model/user_model.dart';
import '../../hive_registrar.g.dart';
import '../interface/i_storage_service.dart';

/// Hive-backed local storage.
///
/// Hive updates its in-memory box synchronously, so reads right after a write
/// already see the new value; the returned futures complete when the change
/// is flushed to disk.
class StorageService implements IStorageService {
  StorageService._privateConstructor();
  static final StorageService instance = StorageService._privateConstructor();

  static const String boxKey = "BoxKey";
  static const String onboardKey = "OnboardKey";
  static const String userKey = "UserKey";
  static const String idKey = "IdKey";
  static const String notificationsBoxKey = "notificationsBoxKey";

  Box<dynamic> get _box => Hive.box<dynamic>(boxKey);
  Box<dynamic> get _notificationsBox => Hive.box<dynamic>(notificationsBoxKey);

  @override
  Future<void> initialize() async {
    await Hive.initFlutter();
    Hive.registerAdapters(); // generated in hive_registrar.g.dart
    await Hive.openBox<dynamic>(boxKey);
    await Hive.openBox<dynamic>(notificationsBoxKey);
  }

  @override
  Future<void> addNotificationData(Map<String, dynamic> data) async {
    final id = data['id'];
    if (id is! int) return; // Hive keys must be int or String
    await _notificationsBox.put(id, data);
  }

  @override
  Future<void> removeNotificationData(int id) => _notificationsBox.delete(id);

  @override
  Future<void> clearNotificationData() => _notificationsBox.clear();

  @override
  List<Map<String, dynamic>> getNotificationData() {
    return _notificationsBox
        .toMap()
        .entries
        .map((entry) => <String, dynamic>{'id': entry.key, 'data': entry.value})
        .toList();
  }

  @override
  Future<void> inFirstTime() => _box.put(onboardKey, true);

  @override
  bool isFirstTime() => !_box.containsKey(onboardKey);

  @override
  Future<void> setId(String id) => _box.put(idKey, id);

  @override
  String? getId() {
    final id = _box.get(idKey);
    return id is String ? id : null;
  }

  @override
  Future<void> removeId() => _box.delete(idKey);

  @override
  Future<void> setUser(UserModel user) => _box.put(userKey, user);

  @override
  UserModel? getUser() {
    final user = _box.get(userKey);
    return user is UserModel ? user : null;
  }

  @override
  Future<void> removeUser() => _box.delete(userKey);
}
