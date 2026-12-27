import 'package:flutter/material.dart';
import '../app_colors.dart';
import 'admin_book.dart';

Future<void> showAdminBookDetails(
    BuildContext context, {
      required AdminBook book,
      required String categoryName,
      required bool isArabic,
    }) {
  final t = isArabic
      ? {
    'author': 'المؤلف',
    'category': 'التصنيف',
    'price': 'السعر',
    'quantity': 'الكمية المتوفرة',
    'description': 'الوصف',
    'close': 'إغلاق',
    'outOfStock': 'نفذت الكمية',
  }
      : {
    'author': 'Author',
    'category': 'Category',
    'price': 'Price',
    'quantity': 'Available quantity',
    'description': 'Description',
    'close': 'Close',
    'outOfStock': 'Out of stock',
  };

  final desc = book.description(isArabic).trim();

  return showDialog(
    context: context,
    builder: (_) => Directionality(
      // النافذة بتنفتح فوق الصفحة، فلازم نحدد الاتجاه لها لحالها
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: AppColors.cream.withValues(alpha: 0.2)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.name(isArabic),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _detailRow(t['author']!, book.author(isArabic)),
                  _detailRow(t['category']!, categoryName),
                  _detailRow(t['price']!, book.price.toStringAsFixed(2)),
                  _detailRow(
                    t['quantity']!,
                    book.quantity > 0 ? '${book.quantity}' : t['outOfStock']!,
                  ),
                  Divider(color: AppColors.cream.withValues(alpha: 0.2)),
                  const SizedBox(height: 8),
                  Text(
                    t['description']!,
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    desc.isEmpty ? '-' : desc,
                    style: const TextStyle(
                        color: AppColors.cream, height: 1.5),
                  ),
                  const SizedBox(height: 22),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        t['close']!,
                        style: const TextStyle(color: AppColors.gold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _detailRow(String label, String value) => Padding(
  padding: const EdgeInsets.only(bottom: 12),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 120,
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.gold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      Expanded(
        child: Text(
          value,
          style: const TextStyle(color: AppColors.cream),
        ),
      ),
    ],
  ),
);