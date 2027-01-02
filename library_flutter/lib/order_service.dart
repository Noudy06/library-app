import 'dart:convert';
import 'package:http/http.dart' as http;
import 'app_language.dart';
import 'app_state.dart';
import 'auth_service.dart';
import 'book_service.dart';
import 'cart_item.dart';
import 'order.dart';
import 'token_storage.dart';

class OrderException implements Exception {
  final String message;
  const OrderException(this.message);
}

class OrderService {
  static Future<void> place(
      List<CartItem> items, String location, String payment) async {
    await _send('POST', '/orders', {
      'location': location,
      'payment_method': payment,
      'items': [
        for (final it in items)
          {
            'book_id': it.book.id,
            'quantity': it.quantity,
            'return_date': _date(it.returnDate!),
          },
      ],
    });
  }

  static Future<void> load() async {
    final list = await _send('GET', '/orders') as List;
    final orders = [
      for (final o in list) Order.fromJson(o, BookService.categories),
    ];
    AppState.orders.value = orders;
    AppState.archive.value = [
      for (final o in orders) ...o.items.where((it) => it.returned),
    ];
  }

  static Future<void> cancel(Order o) =>
      _send('PATCH', '/orders/${o.id}/cancel');

  static Future<void> acceptAvailable(Order o) =>
      _send('PATCH', '/orders/${o.id}/accept-available');

  static Future<void> requestReturn(Order o, CartItem it) =>
      _send('PATCH', '/orders/${o.id}/items/${it.id}/return-request');

  static String _date(DateTime d) => d.toIso8601String().substring(0, 10);

  static Future<dynamic> _send(String method, String path,
      [Map<String, dynamic>? body]) async {
    final http.Response res;
    try {
      final req = http.Request(method, Uri.parse('${AuthService.baseUrl}$path'));
      req.headers['Accept'] = 'application/json';
      req.headers['Accept-Language'] = AppLanguage.code;
      req.headers['Authorization'] = 'Bearer ${await TokenStorage.readToken()}';
      if (body != null) {
        req.headers['Content-Type'] = 'application/json';
        req.body = jsonEncode(body);
      }
      res = await http.Response.fromStream(await req.send());
    } catch (_) {
      throw OrderException(AppLanguage.pick(
          'تعذر الاتصال بالخادم', 'Cannot reach the server'));
    }

    final data = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    final message = data['message']?.toString() ?? '';
    throw OrderException(message.isEmpty
        ? AppLanguage.pick('حدث خطأ (${res.statusCode})',
            'Something went wrong (${res.statusCode})')
        : message);
  }
}
