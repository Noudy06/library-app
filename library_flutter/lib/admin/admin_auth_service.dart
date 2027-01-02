import 'dart:convert';
import 'package:http/http.dart' as http;
import '../app_language.dart';
import '../token_storage.dart';

class AdminAuthResult {
  final bool ok;
  final String? error; // 'invalid_credentials' | 'not_librarian' | 'network'
  final String? name;

  const AdminAuthResult.success(this.name)
      : ok = true,
        error = null;

  const AdminAuthResult.failure(this.error)
      : ok = false,
        name = null;
}

class AdminAuthService {
  // true حالياً. غيّريها لـ false لما تبدئي الربط الفعلي
  static const bool useMock = false;

  // على الويب بيكون localhost
  static const String baseUrl = 'http://localhost:8000/api';

  // حساب مالك وهمي للتجربة
  static const _mockPhone = '0999999999';
  static const _mockPassword = 'Admin1234';

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Accept-Language': AppLanguage.code,
  };

  static Future<AdminAuthResult> login(String login, String password) async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (login != _mockPhone || password != _mockPassword) {
        return const AdminAuthResult.failure('invalid_credentials');
      }
      await TokenStorage.save('mock-admin-token', 'صاحب المكتبة');
      return const AdminAuthResult.success('صاحب المكتبة');
    }

    try {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _headers,
        body: jsonEncode({'login': login, 'password': password}),
      );

      final decoded = res.body.isNotEmpty
          ? jsonDecode(res.body) as Map<String, dynamic>
          : <String, dynamic>{};

      if (res.statusCode != 200 && res.statusCode != 201) {
        return const AdminAuthResult.failure('invalid_credentials');
      }

      final data = decoded['data'] as Map<String, dynamic>?;
      final user = data?['user'] as Map<String, dynamic>?;
      final token = data?['token'] as String?;
      if (token == null) {
        return const AdminAuthResult.failure('invalid_credentials');
      }

      // مكان الدور ممكن يختلف حسب الباك، نعدله بعد ما أشوف AuthController
      final role = user?['role'];
      final roleName = role is Map ? role['name'] : role;
      if (roleName != 'librarian') {
        return const AdminAuthResult.failure('not_librarian');
      }

      final name = (user?['name'] ?? '') as String;
      await TokenStorage.save(token, name);
      return AdminAuthResult.success(name);
    } catch (_) {
      return const AdminAuthResult.failure('network');
    }
  }

  static Future<void> logout() async {
    if (!useMock) {
      try {
        final token = await TokenStorage.readToken();
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: {..._headers, 'Authorization': 'Bearer $token'},
        );
      } catch (_) {
        // حتى لو فشل الطلب، نمسح التوكن محلياً
      }
    }
    await TokenStorage.clear();
  }
}