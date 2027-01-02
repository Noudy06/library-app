import 'dart:convert';
import 'package:http/http.dart' as http;
import '../app_language.dart';
import '../token_storage.dart';
import 'admin_book.dart';

class AdminApiException implements Exception {
  final String message;
  const AdminApiException(this.message);
}

class AdminBookService {
  // true = بيانات وهمية. غيّريها لـ false مع AdminAuthService لما يجهز الباك
  static const bool useMock = false;
  static const String baseUrl = 'http://localhost:8000/api';

  static final List<AdminCategory> _mockCategories = [
    const AdminCategory(id: 1, nameAr: 'رواية', nameEn: 'Novel'),
    const AdminCategory(id: 2, nameAr: 'سيرة', nameEn: 'Biography'),
    const AdminCategory(id: 3, nameAr: 'تاريخ', nameEn: 'History'),
    const AdminCategory(id: 4, nameAr: 'أدب', nameEn: 'Literature'),
  ];

  static final List<AdminBook> _mockBooks = [
    const AdminBook(
      id: 1,
      categoryId: 1,
      nameAr: 'مئة عام من العزلة',
      authorAr: 'غابرييل غارسيا ماركيز',
      descriptionAr: 'رواية عن عائلة بوينديا عبر سبعة أجيال.',
      price: 18,
      quantity: 3,
    ),
    const AdminBook(
      id: 2,
      categoryId: 1,
      nameAr: 'أولاد حارتنا',
      authorAr: 'نجيب محفوظ',
      descriptionAr: 'رواية رمزية عن تاريخ حارة.',
      price: 14,
      quantity: 4,
    ),
    const AdminBook(
      id: 3,
      categoryId: 2,
      nameAr: 'الأيام',
      authorAr: 'طه حسين',
      descriptionAr: 'سيرة ذاتية لأحد أعلام الأدب العربي.',
      price: 12,
      quantity: 5,
    ),
    const AdminBook(
      id: 4,
      categoryId: 2,
      nameAr: 'حياتي',
      authorAr: 'أحمد أمين',
      descriptionAr: 'سيرة ذاتية تروي مراحل حياة المؤلف.',
      price: 15,
      quantity: 2,
    ),
    const AdminBook(
      id: 5,
      categoryId: 3,
      nameAr: 'مقدمة ابن خلدون',
      authorAr: 'ابن خلدون',
      descriptionAr: 'مقدمة في علم العمران والتاريخ.',
      price: 25,
      quantity: 6,
    ),
    const AdminBook(
      id: 6,
      categoryId: 3,
      nameAr: 'تاريخ الطبري',
      authorAr: 'محمد بن جرير الطبري',
      descriptionAr: 'موسوعة تاريخية تسجل الأحداث عبر العصور.',
      price: 30,
      quantity: 1,
    ),
    const AdminBook(
      id: 7,
      categoryId: 4,
      nameAr: 'كليلة ودمنة',
      authorAr: 'ابن المقفع',
      descriptionAr: 'حكايات على لسان الحيوان.',
      price: 10,
      quantity: 0,
    ),
    const AdminBook(
      id: 8,
      categoryId: 4,
      nameAr: 'البخلاء',
      authorAr: 'الجاحظ',
      descriptionAr: 'نوادر وحكايات عن البخلاء بأسلوب ساخر.',
      price: 11,
      quantity: 3,
    ),
  ];
  static int _nextId = 100;

  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final h = {
      'Accept': 'application/json',
      'Accept-Language': AppLanguage.code,
      'Content-Type': 'application/json',
    };
    if (auth) {
      final token = await TokenStorage.readToken();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  // جسم الرد بالـ utf8 حتى ما تخرب الحروف العربية
  static dynamic _decode(http.Response res) =>
      res.bodyBytes.isEmpty ? {} : jsonDecode(utf8.decode(res.bodyBytes));

  static String _errorFrom(http.Response res) {
    try {
      final d = _decode(res);
      if (res.statusCode == 422 && d is Map && d['errors'] is Map) {
        final first = (d['errors'] as Map).values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
      }
      if (d is Map && d['message'] != null) return d['message'].toString();
    } catch (_) {}
    return AppLanguage.pick('حدث خطأ (${res.statusCode})',
        'Something went wrong (${res.statusCode})');
  }

  static Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on AdminApiException {
      rethrow;
    } catch (_) {
      throw AdminApiException(AppLanguage.pick(
          'تعذر الاتصال بالسيرفر', 'Cannot reach the server'));
    }
  }

  static List _listFrom(dynamic d) => d is List ? d : (d['data'] as List);

  static Future<List<AdminCategory>> getCategories() async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 300));
      return List.of(_mockCategories);
    }
    return _guard(() async {
      final res = await http.get(Uri.parse('$baseUrl/categories'),
          headers: await _headers());
      if (res.statusCode != 200) {
        throw AdminApiException(_errorFrom(res));
      }
      return _listFrom(_decode(res))
          .map((e) => AdminCategory.fromJson(e))
          .toList();
    });
  }

  static Future<List<AdminBook>> getBooks() async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 400));
      return List.of(_mockBooks);
    }
    return _guard(() async {
      final res = await http.get(Uri.parse('$baseUrl/books'),
          headers: await _headers());
      if (res.statusCode != 200) {
        throw AdminApiException(_errorFrom(res));
      }
      return _listFrom(_decode(res))
          .map((e) => AdminBook.fromJson(e))
          .toList();
    });
  }

  static Future<AdminBook> addBook(AdminBook book) async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 500));
      final saved = AdminBook(
        id: _nextId++,
        categoryId: book.categoryId,
        nameAr: book.nameAr,
        nameEn: book.nameEn,
        authorAr: book.authorAr,
        authorEn: book.authorEn,
        descriptionAr: book.descriptionAr,
        descriptionEn: book.descriptionEn,
        price: book.price,
        quantity: book.quantity,
      );
      _mockBooks.insert(0, saved);
      return saved;
    }
    return _guard(() async {
      final res = await http.post(
        Uri.parse('$baseUrl/books'),
        headers: await _headers(auth: true),
        body: jsonEncode(book.toJson()),
      );
      if (res.statusCode != 200 && res.statusCode != 201) {
        throw AdminApiException(_errorFrom(res));
      }
      return AdminBook.fromJson(_decode(res)['data']);
    });
  }
}