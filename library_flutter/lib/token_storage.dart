import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const _kToken = 'token';
  static const _kName = 'user_name';

  static Future<void> save(String token, String name) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kToken, token);
    await p.setString(_kName, name);
  }

  static Future<String?> readToken() async =>
      (await SharedPreferences.getInstance()).getString(_kToken);

  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kToken);
    await p.remove(_kName);
  }
}