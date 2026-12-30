import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import 'book.dart';

class BookService {
  static Map<int, String> categoryNames = {};

  static Future<List<Book>> getBooks() async {
    try {
      categoryNames = {
        for (final c in await _get('/categories')) c['id']: c['name_ar'],
      };
      return [
        for (final b in await _get('/books')) Book.fromJson(b, categoryNames),
      ];
    } catch (_) {
      return [];
    }
  }

  static Future<List> _get(String path) async {
    final res = await http.get(
      Uri.parse('${AuthService.baseUrl}$path'),
      headers: {'Accept': 'application/json'},
    );
    return jsonDecode(utf8.decode(res.bodyBytes))['data'];
  }
}
