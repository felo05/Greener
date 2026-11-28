import '../../feature/authentication/model/user_model.dart';

abstract class IStorageService {
  UserModel? getUser();
  void removeUser();
  void setUser(UserModel user);
  String? getId();
  void removeId();
  void setId(String id);
  bool isLoggedIn();
  bool isFirstTime();
  void inFirstTime();
  Future<void> initialize();
  void addNotificationData(Map<String, dynamic> data);
  List<Map<String, dynamic>> getNotificationData();
  void clearNotificationData();
  void removeNotificationData(int id);
}
