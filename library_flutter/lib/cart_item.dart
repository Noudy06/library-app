import 'book.dart';

// عنصر داخل السلة/الطلب: الكتاب + تاريخ الإرجاع + هل تم إرجاعه
class CartItem {
  final Book book;
  DateTime? returnDate; // null = لسا ما اختار تاريخ
  bool returned; // true بعد ما يرجع الكتاب (للأرشيف)

  CartItem(this.book, {this.returnDate, this.returned = false});
}