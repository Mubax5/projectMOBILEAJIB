import 'package:shared_preferences/shared_preferences.dart';

class SavedLogin {
  const SavedLogin({
    required this.rememberMe,
    required this.email,
    required this.namaCabang,
    required this.password,
  });

  final bool rememberMe;
  final String email;
  final String namaCabang;
  final String password;
}

class SessionService {
  static const _rememberKey = 'remember_me';
  static const _emailKey = 'saved_email';
  static const _namaCabangKey = 'saved_nama_cabang';
  static const _passwordKey = 'saved_password';

  static Future<SavedLogin> loadSavedLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool(_rememberKey) ?? false;

    return SavedLogin(
      rememberMe: rememberMe,
      email: rememberMe ? prefs.getString(_emailKey) ?? '' : '',
      namaCabang: rememberMe ? prefs.getString(_namaCabangKey) ?? '' : '',
      password: rememberMe ? prefs.getString(_passwordKey) ?? '' : '',
    );
  }

  static Future<void> saveLogin({
    required String email,
    required String namaCabang,
    required String password,
    required bool rememberMe,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberKey, rememberMe);

    if (rememberMe) {
      await prefs.setString(_emailKey, email);
      await prefs.setString(_namaCabangKey, namaCabang);
      await prefs.setString(_passwordKey, password);
    } else {
      await prefs.remove(_emailKey);
      await prefs.remove(_namaCabangKey);
      await prefs.remove(_passwordKey);
    }
  }

  static Future<void> updateSavedPassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool(_rememberKey) ?? false;

    if (rememberMe) {
      await prefs.setString(_passwordKey, password);
    }
  }
}
