import 'dart:convert';
import 'package:http/http.dart' as http;
import 'app_language.dart';
import 'auth_service.dart';
import 'book.dart';

class BookService {
  static Map<int, BookCategory> categories = {};

  static Future<List<Book>> getBooks(
      {String search = '', String? categoryId, String? author}) async {
    try {
      if (categories.isEmpty) {
        categories = {
          for (final c in await _get('/categories'))
            c['id']: BookCategory.fromJson(c),
        };
      }
      final list = await _get('/books', {
        if (search.isNotEmpty) 'search': search,
        if (categoryId != null) 'category_id': categoryId,
        if (author != null) 'author': author,
      });
      return [for (final b in list) Book.fromJson(b, categories)];
    } catch (_) {
      return [];
    }
  }

  static Future<List> _get(String path, [Map<String, String>? query]) async {
    final res = await http.get(
      Uri.parse('${AuthService.baseUrl}$path').replace(queryParameters: query),
      headers: {
        'Accept': 'application/json',
        'Accept-Language': AppLanguage.code,
      },
    );
    return jsonDecode(utf8.decode(res.bodyBytes))['data'];
  }
}
