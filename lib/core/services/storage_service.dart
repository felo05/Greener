import 'package:hive_flutter/adapters.dart';

import '../../feature/authentication/model/user_model.dart';
import '../interface/i_storage_service.dart';

class StorageService implements IStorageService {
  StorageService._privateConstructor();
  static final StorageService instance = StorageService._privateConstructor();
  String boxKey = "BoxKey";
  String onboardKey = "OnboardKey";
  String userKey = "UserKey";
  String idKey = "IdKey";
  String notificationsBoxKey = "notificationsBoxKey";

  @override
  Future<void> initialize() async {
    await Hive.initFlutter();
    Hive.registerAdapter(UserModelAdapter());
    await Hive.openBox(boxKey);
    await Hive.openBox(notificationsBoxKey);
  }

  @override
  void addNotificationData(Map<String, dynamic> data) async {
    await Hive.box(notificationsBoxKey).put(data['id'], data);
  }

  @override
  void removeNotificationData(int id) async {
    await Hive.box(notificationsBoxKey).delete(id);
  }

  @override
  void clearNotificationData() async {
    await Hive.box(notificationsBoxKey).clear();
  }

  @override
  List<Map<String, dynamic>> getNotificationData() {
    if (Hive.box(notificationsBoxKey).isNotEmpty) {
      return Hive.box(notificationsBoxKey)
          .toMap()
          .entries
          .map((entry) => {
                'id': entry.key,
                'data': entry.value,
              })
          .toList();
    }
    return [];
  }

  @override
  bool isLoggedIn() {
    if (Hive.box(boxKey).containsKey(idKey) &&
        Hive.box(boxKey).get(idKey).length > 3) {
      return true;
    }
    return false;
  }

  @override
  void inFirstTime() async {
    await Hive.box(boxKey).put(onboardKey, true);
  }

  @override
  bool isFirstTime() {
    if (!Hive.box(boxKey).containsKey(onboardKey)) {
      return true;
    }
    return false;
  }

  @override
  void setId(String id) async {
    await Hive.box(boxKey).put(idKey, id);
  }

  @override
  String? getId() {
    if (Hive.box(boxKey).containsKey(idKey)) {
      return Hive.box(boxKey).get(idKey);
    }
    return null;
  }

  @override
  void removeId() async {
    await Hive.box(boxKey).delete(idKey);
  }

  @override
  void setUser(UserModel user) async {
    await Hive.box(boxKey).put(userKey, user);
  }

  @override
  UserModel? getUser() {
    if (Hive.box(boxKey).containsKey(userKey)) {
      return Hive.box(boxKey).get(userKey);
    }
    return null;
  }

  @override
  void removeUser() async {
    await Hive.box(boxKey).delete(userKey);
  }
}
