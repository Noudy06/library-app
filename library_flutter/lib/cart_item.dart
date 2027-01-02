import 'book.dart';

// عنصر داخل السلة/الطلب: الكتاب + تاريخ الإرجاع + هل تم إرجاعه
class CartItem {
  final Book book;
  DateTime? returnDate; // null = لسا ما اختار تاريخ
  bool returned; // true بعد ما يرجع الكتاب (للأرشيف)

  final int? id;
  final int quantity;
  final bool returnRequested;

  CartItem(this.book,
      {this.returnDate,
      this.returned = false,
      this.id,
      this.quantity = 1,
      this.returnRequested = false});

  factory CartItem.fromJson(
          Map<String, dynamic> j, Map<int, BookCategory> categories) =>
      CartItem(
        Book.fromJson(j['book'], categories),
        returnDate: DateTime.parse(j['return_date']),
        returned: j['return_state'] == 'returned',
        id: j['id'],
        quantity: j['quantity'],
        returnRequested: j['return_state'] == 'return_requested',
      );
}