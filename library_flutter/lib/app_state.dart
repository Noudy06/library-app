import 'package:flutter/foundation.dart';
import 'book.dart';
import 'cart_item.dart';
import 'order.dart';
import 'order_service.dart';

// السلة والمفضلة بالتطبيق، والطلبات والأرشيف من السيرفر
class AppState {
  static final ValueNotifier<List<CartItem>> cart = ValueNotifier([]);
  static final ValueNotifier<Set<int>> favorites = ValueNotifier({});
  static final ValueNotifier<List<Order>> orders = ValueNotifier([]);
  // أرشيف الكتب اللي رجعت (الكتب المقروءة)
  static final ValueNotifier<List<CartItem>> archive = ValueNotifier([]);

  static bool addToCart(Book b) {
    if (cart.value.any((x) => x.book.id == b.id)) return false;
    cart.value = [...cart.value, CartItem(b)];
    return true;
  }

  static void removeFromCart(Book b) {
    cart.value = cart.value.where((x) => x.book.id != b.id).toList();
  }

  // تحديث تاريخ الإرجاع لكتاب معين داخل السلة
  static void setReturnDate(Book b, DateTime d) {
    for (final it in cart.value) {
      if (it.book.id == b.id) it.returnDate = d;
    }
    cart.value = [...cart.value]; 
  }

  static void toggleFavorite(Book b) {
    final s = {...favorites.value};
    s.contains(b.id) ? s.remove(b.id) : s.add(b.id);
    favorites.value = s;
  }

  // إرسال طلب من محتويات السلة ثم تفريغ السلة
  static Future<void> placeOrder(
      {required String location, required String payment}) async {
    if (cart.value.isEmpty) return;
    await OrderService.place(cart.value, location, payment);
    cart.value = [];
  }

  // تفريغ كل شيء عند تسجيل الخروج
  static void reset() {
    cart.value = [];
    favorites.value = {};
    orders.value = [];
    archive.value = [];
  }
}