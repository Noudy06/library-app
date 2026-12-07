import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'app_state.dart';
import 'book.dart';

class BookDetailsScreen extends StatelessWidget {
  final Book book;
  final bool isArabic;
  const BookDetailsScreen({super.key, required this.book, this.isArabic = true});

  Map<String, String> get _t => isArabic
      ? {'name': 'الاسم', 'category': 'التصنيف', 'author': 'المؤلف', 'price': 'السعر',
    'copies': 'النسخ المتوفرة', 'desc': 'الوصف', 'add': 'إضافة إلى السلة',
    'added': 'تمت إضافة الكتاب إلى السلة بنجاح', 'exists': 'الكتاب موجود مسبقاً بالسلة',
    'out': 'غير متوفر حالياً'}
      : {'name': 'Name', 'category': 'Category', 'author': 'Author', 'price': 'Price',
    'copies': 'Available copies', 'desc': 'Description', 'add': 'Add to Stack',
    'added': 'Book added to stack successfully', 'exists': 'Already in your stack',
    'out': 'Out of stock'};

  Widget _row(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 110, child: Text(k, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold))),
      Expanded(child: Text(v, style: const TextStyle(color: AppColors.cream))),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final inStock = book.copies > 0;
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.bgBottom,
        body: AppBackground(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Row(children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.cream),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  ValueListenableBuilder<Set<int>>(
                    valueListenable: AppState.favorites,
                    builder: (_, f, __) => IconButton(
                      tooltip: isArabic ? 'المفضلة' : 'Favorite',
                      icon: Icon(f.contains(book.id) ? Icons.star : Icons.star_border,
                          color: AppColors.gold, size: 30),
                      onPressed: () => AppState.toggleFavorite(book),
                    ),
                  ),
                ]),
                Container(
                  width: 160, height: 220,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC99A5B),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cream),
                  ),
                  child: const Icon(Icons.menu_book_rounded, color: AppColors.cream, size: 60),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.chip, borderRadius: BorderRadius.circular(16)),
                  child: Column(children: [
                    _row(_t['name']!, book.name),
                    _row(_t['category']!, book.category),
                    _row(_t['author']!, book.author),
                    _row(_t['price']!, book.price.toStringAsFixed(2)),
                    _row(_t['copies']!, '${book.copies}'),
                    _row(_t['desc']!, book.description),
                  ]),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 54,
                  child: ElevatedButton(
                    onPressed: !inStock
                        ? null
                        : () {
                      final ok = AppState.addToCart(book);
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(ok ? _t['added']! : _t['exists']!)));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: AppColors.bgBottom,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: Text(inStock ? _t['add']! : _t['out']!,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}