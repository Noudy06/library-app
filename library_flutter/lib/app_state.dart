import 'package:flutter/foundation.dart';
import 'book.dart';

// حالة مؤقتة لحد ما نربطها بالباك
class AppState {
  static final ValueNotifier<List<Book>> cart = ValueNotifier([]);
  static final ValueNotifier<Set<int>> favorites = ValueNotifier({});

  static bool addToCart(Book b) {
    if (cart.value.any((x) => x.id == b.id)) return false;
    cart.value = [...cart.value, b];
    return true;
  }

  static void toggleFavorite(Book b) {
    final s = {...favorites.value};
    s.contains(b.id) ? s.remove(b.id) : s.add(b.id);
    favorites.value = s;
  }
}