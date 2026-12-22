import 'package:flutter/foundation.dart';
import 'book.dart';
import 'cart_item.dart';
import 'order.dart';

// حالة مؤقتة لحد ما نربطها بالباك
class AppState {
  static final ValueNotifier<List<CartItem>> cart = ValueNotifier([]);
  static final ValueNotifier<Set<int>> favorites = ValueNotifier({});
  static final ValueNotifier<List<Order>> orders = ValueNotifier([]);
  // أرشيف الكتب اللي رجعت (الكتب المقروءة)
  static final ValueNotifier<List<CartItem>> archive = ValueNotifier([]);

  static int _nextOrderId = 1;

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

  // إنشاء طلب من محتويات السلة ثم تفريغ السلة
  static Order? placeOrder({required String location, required String payment}) {
    if (cart.value.isEmpty) return null;
    final order = Order(
      id: _nextOrderId++,
      items: List.of(cart.value),
      location: location,
      payment: payment,
      createdAt: DateTime.now(),
    );
    orders.value = [order, ...orders.value]; // الأحدث أولاً
    cart.value = [];
    return order;
  }

  // إرجاع كتاب واحد من الطلب → ينتقل للأرشيف
  static void returnBook(CartItem item) {
    if (item.returned) return;
    item.returned = true;
    archive.value = [item, ...archive.value];
    orders.value = [...orders.value]; // تحديث شاشة الطلبات
  }

  // تفريغ كل شيء عند تسجيل الخروج
  static void reset() {
    cart.value = [];
    favorites.value = {};
    orders.value = [];
    archive.value = [];
    _nextOrderId = 1;
  }
}