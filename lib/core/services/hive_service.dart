import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String userBoxName = 'userBox';
  static const String uId = 'uId';
  static const String keyEmail = 'email';
  static const String keyName = 'name';
  static const String keyLoggedIn = 'isLoggedIn';

  /// Init Hive
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(userBoxName);
  }

  /// Save user data
  static Future<void> saveUser({
    required String email,
    required String name,
  }) async {
    final box = Hive.box(userBoxName);
    await box.put(keyEmail, email);
    await box.put(keyName, name);
    await box.put(keyLoggedIn, true);
  }

  /// Check if user logged in
  static bool isLoggedIn() {
    final box = Hive.box(userBoxName);
    return box.get(keyLoggedIn, defaultValue: false) as bool;
  }

  /// Get user email
  static String? getEmail() {
    final box = Hive.box(userBoxName);
    return box.get(keyEmail);
  }

  /// Get user uId
  static String? getUid() {
    final box = Hive.box(uId);
    return box.get(uId);
  }
/// Get user name
  static String? getName() {
    final box = Hive.box(keyName);
    return box.get(keyName);
  }

  /// Logout
  static Future<void> logout() async {
    final box = Hive.box(userBoxName);
    await box.clear();
  }
}
