import 'dart:convert';
import 'package:http/http.dart' as http;
import '../app_language.dart';
import '../token_storage.dart';
import 'admin_book_service.dart';

// كتاب واحد داخل الطلب
class AdminOrderItem {
  final String bookName;
  final int quantity;
  final String returnDate;

  AdminOrderItem({
    required this.bookName,
    required this.quantity,
    required this.returnDate,
  });

  factory AdminOrderItem.fromJson(Map<String, dynamic> j) => AdminOrderItem(
        bookName: (j['book']?['name_ar'] ?? '-').toString(),
        quantity: int.parse(j['quantity'].toString()),
        returnDate: j['return_date'].toString().substring(0, 10),
      );
}

// الطلب كامل
class AdminOrder {
  final int id;
  final String borrowerName;
  String status; // preparing, shipped, received, cancelled
  String paymentStatus; // unpaid, paid
  final List<AdminOrderItem> items;

  AdminOrder({
    required this.id,
    required this.borrowerName,
    required this.status,
    required this.paymentStatus,
    required this.items,
  });

  factory AdminOrder.fromJson(Map<String, dynamic> j) => AdminOrder(
        id: int.parse(j['id'].toString()),
        borrowerName: (j['user']?['name'] ?? '-').toString(),
        status: j['status'].toString(),
        paymentStatus: j['payment_status'].toString(),
        items: (j['items'] as List)
            .map((i) => AdminOrderItem.fromJson(i))
            .toList(),
      );

  // الحالة التالية بالترتيب، أو null إذا ما في حالة بعدها
  String? get nextStatus {
    if (status == 'preparing') return 'shipped';
    if (status == 'shipped') return 'received';
    return null;
  }
}

class AdminOrderService {
  // true = بيانات وهمية. غيّريها لـ false مع باقي الخدمات لما يندمج فرع الطلبات
  static const bool useMock = false;
  static const String baseUrl = 'http://localhost:8000/api';

  static final List<AdminOrder> _mockOrders = [
    AdminOrder(
      id: 1,
      borrowerName: 'سارة',
      status: 'preparing',
      paymentStatus: 'unpaid',
      items: [
        AdminOrderItem(bookName: 'الأيام', quantity: 1, returnDate: '2027-01-15'),
        AdminOrderItem(bookName: 'كليلة ودمنة', quantity: 2, returnDate: '2027-01-20'),
      ],
    ),
    AdminOrder(
      id: 2,
      borrowerName: 'أحمد',
      status: 'shipped',
      paymentStatus: 'paid',
      items: [
        AdminOrderItem(bookName: 'ثلاثية غرناطة', quantity: 1, returnDate: '2027-01-10'),
      ],
    ),
  ];

  static Future<Map<String, String>> _headers() async {
    final token = await TokenStorage.readToken();
    return {
      'Accept': 'application/json',
      'Accept-Language': AppLanguage.code,
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static dynamic _decode(http.Response res) =>
      jsonDecode(utf8.decode(res.bodyBytes));

  // يرمي رسالة الخطأ اللي رجعها السيرفر
  static void _check(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) return;
    String message = AppLanguage.pick('حدث خطأ (${res.statusCode})',
        'Something went wrong (${res.statusCode})');
    try {
      final d = _decode(res);
      if (d is Map && d['message'] != null) message = d['message'].toString();
    } catch (_) {}
    throw AdminApiException(message);
  }

  // GET /orders : صاحب المكتبة يشوف كل الطلبات
  static Future<List<AdminOrder>> getOrders() async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 400));
      return _mockOrders;
    }
    final res = await http.get(Uri.parse('$baseUrl/orders'),
        headers: await _headers());
    _check(res);
    final list = _decode(res) as List;
    return list.map((o) => AdminOrder.fromJson(o)).toList();
  }

  // PATCH /orders/{id}/status : ينقل الطلب للحالة التالية
  // يرجع رسالة من السيرفر إذا في (مثلاً: الكمية غير كافية)
  static Future<String?> moveToNextStatus(AdminOrder order) async {
    final next = order.nextStatus;
    if (next == null) return null;

    if (useMock) {
      order.status = next;
      return null;
    }
    final res = await http.patch(
      Uri.parse('$baseUrl/orders/${order.id}/status'),
      headers: await _headers(),
      body: jsonEncode({'status': next}),
    );
    _check(res);
    return _decode(res)['message']?.toString();
  }

  // PATCH /orders/{id}/payment-status : مدفوع أو غير مدفوع
  static Future<void> setPaid(AdminOrder order, bool paid) async {
    final value = paid ? 'paid' : 'unpaid';

    if (useMock) {
      order.paymentStatus = value;
      return;
    }
    final res = await http.patch(
      Uri.parse('$baseUrl/orders/${order.id}/payment-status'),
      headers: await _headers(),
      body: jsonEncode({'payment_status': value}),
    );
    _check(res);
  }
}
