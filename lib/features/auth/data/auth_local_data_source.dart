import 'package:hive/hive.dart';
import '../domain/user.dart';

class AuthLocalDataSource {
  static const String _boxName = 'auth_box';
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';

  Future<Box> _openBox() async {
    if (Hive.isBoxOpen(_boxName)) return Hive.box(_boxName);
    return Hive.openBox(_boxName);
  }

  Future<List<UserProfile>> getUsers() async {
    final box = await _openBox();
    final raw = box.get(_usersKey, defaultValue: <dynamic>[]);
    final list = (raw as List).cast<Map>().map((e) => UserProfile.fromMap(e)).toList();
    return list;
  }

  Future<void> saveUsers(List<UserProfile> users) async {
    final box = await _openBox();
    final data = users.map((u) => u.toMap()).toList();
    await box.put(_usersKey, data);
  }

  Future<UserProfile?> getCurrentUser() async {
    final box = await _openBox();
    final raw = box.get(_currentUserKey);
    if (raw == null) return null;
    return UserProfile.fromMap(raw as Map);
  }

  Future<void> setCurrentUser(UserProfile? user) async {
    final box = await _openBox();
    if (user == null) {
      await box.delete(_currentUserKey);
    } else {
      await box.put(_currentUserKey, user.toMap());
    }
  }
}
