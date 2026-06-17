import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsHelper {
  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';
  static const String _userRoleKey = 'user_role';
  static const String _userPhotoKey = 'user_photo';

  // Save login data
  static Future<void> saveLoginData({
    required String token,
    required int userId,
    required String nama,
    required String email,
    required String role,
    String? fotoProfil,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setInt(_userIdKey, userId);
    await prefs.setString(_userNameKey, nama);
    await prefs.setString(_userEmailKey, email);
    await prefs.setString(_userRoleKey, role);
    if (fotoProfil != null) {
      await prefs.setString(_userPhotoKey, fotoProfil);
    }
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userRoleKey);
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<void> updateProfile({String? nama, String? fotoProfil}) async {
    final prefs = await SharedPreferences.getInstance();
    if (nama != null) await prefs.setString(_userNameKey, nama);
    if (fotoProfil != null) await prefs.setString(_userPhotoKey, fotoProfil);
  }
}
