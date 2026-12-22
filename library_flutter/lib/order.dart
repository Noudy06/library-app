import 'cart_item.dart';

class Order {
  final int id;
  final List<CartItem> items;
  final String location;
  final String payment; // 'cash' | 'credit'
  final DateTime createdAt;

  Order({
    required this.id,
    required this.items,
    required this.location,
    required this.payment,
    required this.createdAt,
  });
}