import 'book.dart';
import 'cart_item.dart';

class Order {
  final int id;
  final List<CartItem> items;
  final String location;
  final String payment; // 'cash' | 'credit'
  final DateTime createdAt;
  final String status;
  final bool paid;
  final bool awaitingDecision;

  Order({
    required this.id,
    required this.items,
    required this.location,
    required this.payment,
    required this.createdAt,
    required this.status,
    required this.paid,
    required this.awaitingDecision,
  });

  factory Order.fromJson(
          Map<String, dynamic> j, Map<int, BookCategory> categories) =>
      Order(
        id: j['id'],
        items: [
          for (final i in j['items']) CartItem.fromJson(i, categories),
        ],
        location: j['location'],
        payment: j['payment_method'],
        createdAt: DateTime.parse(j['created_at']).toLocal(),
        status: j['status'],
        paid: j['payment_status'] == 'paid',
        awaitingDecision: j['awaiting_decision'] == true,
      );
}