import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'app_state.dart';
import 'book.dart';
import 'book_cover.dart';

class BookDetailsScreen extends StatelessWidget {
  final Book book;
  final bool isArabic;
  const BookDetailsScreen({super.key, required this.book, this.isArabic = true});

  Map<String, String> get _t => isArabic
      ? {'category': 'التصنيف', 'author': 'المؤلف', 'price': 'السعر',
    'copies': 'النسخ المتوفرة', 'desc': 'الوصف', 'add': 'إضافة إلى السلة',
    'added': 'تمت إضافة الكتاب إلى السلة بنجاح', 'exists': 'الكتاب موجود مسبقاً بالسلة',
    'out': 'غير متوفر حالياً'}
      : {'category': 'Category', 'author': 'Author', 'price': 'Price',
    'copies': 'Available copies', 'desc': 'Description', 'add': 'Add to Stack',
    'added': 'Book added to stack successfully', 'exists': 'Already in your stack',
    'out': 'Out of stock'};

  Widget _fact(String label, String value, {bool divider = true}) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      decoration: BoxDecoration(
        border: divider
            ? const BorderDirectional(start: BorderSide(color: AppColors.line))
            : null,
      ),
      child: Column(children: [
        Text(value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.gold, fontSize: 20, fontWeight: FontWeight.w600)),
        Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, fontSize: 14)),
      ]),
    ),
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
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                child: Row(children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.cream, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  ValueListenableBuilder<Set<int>>(
                    valueListenable: AppState.favorites,
                    builder: (_, f, __) => IconButton(
                      tooltip: isArabic ? 'المفضلة' : 'Favorite',
                      icon: Icon(f.contains(book.id) ? Icons.star : Icons.star_border,
                          color: AppColors.gold, size: 28),
                      onPressed: () => AppState.toggleFavorite(book),
                    ),
                  ),
                ]),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: SizedBox(
                          width: 192,
                          height: 270,
                          child: BookCover(book, title: book.name(isArabic)),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(book.name(isArabic),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.cream, fontSize: 28, fontWeight: FontWeight.w600)),
                      Text(book.author(isArabic),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.muted, fontSize: 18)),
                      const SizedBox(height: 24),
                      Container(
                        decoration: BoxDecoration(
                            color: AppColors.chip, borderRadius: BorderRadius.circular(16)),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _fact(_t['category']!, book.categoryName(isArabic), divider: false),
                              _fact(_t['price']!, book.price.toStringAsFixed(2)),
                              _fact(_t['copies']!, '${book.copies}'),
                            ],
                          ),
                        ),
                      ),
                      if (book.description(isArabic).isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(_t['desc']!,
                            style: const TextStyle(color: AppColors.cream, fontSize: 17, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(book.description(isArabic),
                            style: const TextStyle(color: AppColors.muted, fontSize: 17, height: 1.7)),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: !inStock
                        ? null
                        : () {
                      final ok = AppState.addToCart(book);
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(ok ? _t['added']! : _t['exists']!)));
                    },
                    child: Text(inStock ? _t['add']! : _t['out']!),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
