import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'app_state.dart';
import 'book.dart';
import 'cart_item.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final bool isArabic;
  const CartScreen({super.key, this.isArabic = true});

  Map<String, String> get _t => isArabic
      ? {
          'title': 'سلتي',
          'returnDate': 'تاريخ الإرجاع',
          'pickDate': 'اختر التاريخ',
          'empty': 'سلتك فارغة، أضف كتباً من الرئيسية',
          'total': 'المجموع',
          'sendOrder': 'إرسال الطلب',
          'needDate': 'الرجاء تحديد تاريخ الإرجاع لكل كتاب',
          'ordered': 'تم إرسال الطلب بنجاح',
        }
      : {
          'title': 'My Stack',
          'returnDate': 'Return date',
          'pickDate': 'Pick a date',
          'empty': 'Your stack is empty. Add books from Home.',
          'total': 'Total',
          'sendOrder': 'Send Order',
          'needDate': 'Please set a return date for every book',
          'ordered': 'Order sent successfully',
        };

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';

  Future<void> _pickDate(BuildContext context, Book b, DateTime? current) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? today.add(const Duration(days: 1)),
      firstDate: today.add(const Duration(days: 1)),
      lastDate: today.add(const Duration(days: 30)),
    );
    if (picked != null) AppState.setReturnDate(b, picked);
  }

  Future<void> _sendOrder(BuildContext context) async {
    final items = AppState.cart.value;
    if (items.isEmpty) return;

    // لازم كل كتاب يكون له تاريخ إرجاع قبل إرسال الطلب
    if (items.any((it) => it.returnDate == null)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_t['needDate']!)));
      return;
    }

    final placed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CheckoutScreen(isArabic: isArabic)),
    );

    if (placed == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_t['ordered']!)));
      Navigator.pop(context); // نرجع للرئيسية
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.bgBottom,
        body: AppBackground(
          child: SafeArea(
            child: Column(children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: AppColors.cream),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(_t['title']!,
                      style: const TextStyle(
                          color: AppColors.cream,
                          fontSize: 20,
                          fontWeight: FontWeight.w800)),
                ]),
              ),

              // قائمة الكتب
              Expanded(
                child: ValueListenableBuilder<List<CartItem>>(
                  valueListenable: AppState.cart,
                  builder: (_, items, __) {
                    if (items.isEmpty) {
                      return Center(
                        child: Text(_t['empty']!,
                            style: const TextStyle(color: AppColors.cream)),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final it = items[i];
                        final b = it.book;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.chip,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: const Color(0x80F8E7C9)), // cream 50%
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                const Icon(Icons.menu_book_rounded,
                                    color: AppColors.cream),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(b.name,
                                          style: const TextStyle(
                                              color: AppColors.cream,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15)),
                                      Text(b.author,
                                          style: const TextStyle(
                                              color: AppColors.cream,
                                              fontSize: 12)),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: AppColors.cream),
                                  onPressed: () =>
                                      AppState.removeFromCart(b),
                                ),
                              ]),
                              const SizedBox(height: 8),

                              // صف تاريخ الإرجاع
                              Row(children: [
                                Text(_t['returnDate']!,
                                    style: const TextStyle(
                                        color: AppColors.gold,
                                        fontWeight: FontWeight.bold)),
                                const Spacer(),
                                InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () =>
                                      _pickDate(context, b, it.returnDate),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: const Color(0x33000000),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                          color: AppColors.cream),
                                    ),
                                    child: Text(
                                      it.returnDate == null
                                          ? _t['pickDate']!
                                          : _fmt(it.returnDate!),
                                      style: const TextStyle(
                                          color: AppColors.cream),
                                    ),
                                  ),
                                ),
                              ]),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // الفوتر: المجموع + إرسال الطلب
              ValueListenableBuilder<List<CartItem>>(
                valueListenable: AppState.cart,
                builder: (_, items, __) {
                  if (items.isEmpty) return const SizedBox.shrink();
                  final total =
                      items.fold<double>(0, (s, it) => s + it.book.price);
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(children: [
                      Text('${_t['total']!}: ${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                              color: AppColors.cream,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () => _sendOrder(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.bgBottom,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                        ),
                        child: Text(_t['sendOrder']!,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ]),
                  );
                },
              ),
            ]),
          ),
        ),
      ),
    );
  }
}