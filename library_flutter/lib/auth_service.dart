import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthResult {
  final bool ok;
  final String? error; // 'phone_exists' | 'email_exists' | 'invalid_credentials' | 'network'
  final String? token;
  final String? name;
  const AuthResult.success(this.token, this.name)
      : ok = true,
        error = null;
  const AuthResult.failure(this.error)
      : ok = false,
        token = null,
        name = null;
}

class AuthService {
  // غيّريها لـ false لما يجهز الباك، وحطي رابطه
  static const bool useMock = true;
  static const String baseUrl = 'http://localhost:3000/api';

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
    return _post('/auth/login', {'phone': phone, 'password': password});
  }

  static Future<AuthResult> _post(String path, Map<String, String> body) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl$path'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 || res.statusCode == 201) {
        return AuthResult.success(data['token'], data['user']?['name']);
      }
      if (res.statusCode == 409) return const AuthResult.failure('phone_exists');
      return const AuthResult.failure('invalid_credentials');
    } catch (_) {
      return const AuthResult.failure('network');
    }
  }
}