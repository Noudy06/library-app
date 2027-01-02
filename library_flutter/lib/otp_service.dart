import 'dart:convert';
import 'package:http/http.dart' as http;
import 'app_language.dart';
import 'auth_service.dart';

class OtpService {
  static Future<AuthResult> verify(String email, String code) async {
    if (AuthService.useMock) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (code != '123456') return const AuthResult.failure('wrong_code');
      return AuthResult.success('mock-token-$email', '');
    }
    try {
      final res = await _post('/auth/verify-email', {
        'email': email,
        'code': code,
      });
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (res.statusCode == 200) {
        return AuthResult.success(
            data['data']['token'], data['data']['user']?['name']);
      }
      if (res.statusCode == 429) return const AuthResult.failure('too_many');
      if (data['data']?['attempts_left'] != null) {
        return const AuthResult.failure('wrong_code');
      }
      return const AuthResult.failure('expired');
    } catch (_) {
      return const AuthResult.failure('network');
    }
  }

  static Future<AuthResult> resend(String email) async {
    if (AuthService.useMock) {
      await Future.delayed(const Duration(milliseconds: 600));
      return const AuthResult.success(null, null);
    }
    try {
      final res = await _post('/auth/resend-code', {'email': email});
      if (res.statusCode == 200) return const AuthResult.success(null, null);
      if (res.statusCode == 429) return const AuthResult.failure('resend_limit');
      if (res.statusCode == 422) return const AuthResult.failure('verified');
      return const AuthResult.failure('network');
    } catch (_) {
      return const AuthResult.failure('network');
    }
  }

  static Future<http.Response> _post(String path, Map<String, String> body) =>
      http.post(
        Uri.parse('${AuthService.baseUrl}$path'),
        headers: {
          'Accept': 'application/json',
          'Accept-Language': AppLanguage.code,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );
}
