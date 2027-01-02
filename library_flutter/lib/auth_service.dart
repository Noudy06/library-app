import 'dart:convert';
import 'package:http/http.dart' as http;
import 'app_language.dart';
import 'app_state.dart';
import 'token_storage.dart';

class AuthResult {
  final bool ok;
  final String? error; // 'phone_exists' | 'email_exists' | 'invalid_credentials' | 'not_verified' | 'not_borrower' | 'network' | رسالة السيرفر
  final String? token;
  final String? name;
  final String? email;
  const AuthResult.success(this.token, this.name)
      : ok = true,
        error = null,
        email = null;
  const AuthResult.failure(this.error, {this.email})
      : ok = false,
        token = null,
        name = null;
}

class AuthService {
  // true = بيانات وهمية بدون الباك
  static const bool useMock = false;
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // بيانات وهمية مؤقتة (phone -> {name, email, password})
  static final Map<String, Map<String, String>> _mockUsers = {};

  static Future<AuthResult> register(
      String name, String email, String phone, String password) async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (_mockUsers.containsKey(phone)) {
        return const AuthResult.failure('phone_exists');
      }
      final emailExists =
      _mockUsers.values.any((u) => u['email'] == email);
      if (emailExists) {
        return const AuthResult.failure('email_exists');
      }
      _mockUsers[phone] = {
        'name': name,
        'email': email,
        'password': password,
      };
      return AuthResult.success('mock-token-$phone', name);
    }
    return _post('/auth/register', {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
    });
  }

  static Future<AuthResult> login(String phone, String password) async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 600));
      final u = _mockUsers[phone];
      if (u == null || u['password'] != password) {
        return const AuthResult.failure('invalid_credentials');
      }
      return AuthResult.success('mock-token-$phone', u['name']);
    }
    return _post('/auth/login', {'login': phone, 'password': password});
  }

  static Future<void> logout() async {
    if (!useMock) {
      try {
        final token = await TokenStorage.readToken();
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: {
            'Accept': 'application/json',
            'Accept-Language': AppLanguage.code,
            'Authorization': 'Bearer $token',
          },
        ).timeout(const Duration(seconds: 5));
      } catch (_) {}
    }
    await TokenStorage.clear();
    AppState.reset();
  }

  static AuthResult _fieldError(dynamic errors) {
    if (errors is! Map || errors.isEmpty) {
      return const AuthResult.failure('network');
    }
    return AuthResult.failure((errors.values.first as List).first.toString());
  }

  static Future<AuthResult> _post(String path, Map<String, String> body) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl$path'),
        headers: {
          'Accept': 'application/json',
          'Accept-Language': AppLanguage.code,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );
      final json = jsonDecode(utf8.decode(res.bodyBytes));
      final data = json['data'];
      if (res.statusCode == 200 || res.statusCode == 201) {
        if (data['user']?['role'] == 'librarian') {
          return const AuthResult.failure('not_borrower');
        }
        return AuthResult.success(data['token'], data['user']?['name']);
      }
      if (res.statusCode == 403) {
        return AuthResult.failure('not_verified', email: data?['email']);
      }
      if (res.statusCode == 422) return _fieldError(json['errors']);
      if (res.statusCode == 401) {
        return const AuthResult.failure('invalid_credentials');
      }
      return const AuthResult.failure('network');
    } catch (_) {
      return const AuthResult.failure('network');
    }
  }
}