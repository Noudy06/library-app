import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'app_state.dart';
import 'app_widgets.dart';
import 'book.dart';
import 'book_cover.dart';
import 'cart_item.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final bool isArabic;
  const CartScreen({super.key, this.isArabic = true});

  Map<String, String> get _t => isArabic
      ? {
          'title': 'سلتي',
          'price': 'السعر',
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
          'price': 'Price',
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

  Widget _dateButton(BuildContext context, CartItem it) {
    final date = it.returnDate;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _pickDate(context, it.book, date),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: date == null ? null : AppColors.bgMid,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: date == null ? AppColors.gold : AppColors.bgMid),
        ),
        child: Row(children: [
          const Icon(Icons.calendar_today_outlined,
              color: AppColors.gold, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_t['returnDate']!,
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 14)),
                  Text(date == null ? _t['pickDate']! : _fmt(date),
                      style: TextStyle(
                          color:
                              date == null ? AppColors.gold : AppColors.cream,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                ]),
          ),
        ]),
      ),
    );
  }

  Widget _item(BuildContext context, CartItem it) {
    final b = it.book;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
            width: 96,
            height: 135,
            child: BookCover(b, title: b.name(isArabic))),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.name(isArabic),
                            style: const TextStyle(
                                color: AppColors.cream,
                                fontWeight: FontWeight.w600,
                                fontSize: 17)),
                        Text(b.author(isArabic),
                            style: const TextStyle(
                                color: AppColors.muted, fontSize: 15)),
                        Text('${_t['price']!} ${b.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                                color: AppColors.muted, fontSize: 15)),
                      ]),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: AppColors.muted),
                  onPressed: () => AppState.removeFromCart(b),
                ),
              ]),
              const SizedBox(height: 8),
              _dateButton(context, it),
            ],
          ),
        ),
      ]),
    );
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
              AppHeader(_t['title']!),

              // قائمة الكتب
              Expanded(
                child: ValueListenableBuilder<List<CartItem>>(
                  valueListenable: AppState.cart,
                  builder: (_, items, __) {
                    if (items.isEmpty) {
                      return Center(
                        child: Text(_t['empty']!,
                            style: const TextStyle(
                                color: AppColors.muted, fontSize: 16)),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: items.length,
                      itemBuilder: (_, i) => _item(context, items[i]),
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
                  return Container(
                    color: AppColors.chip,
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    child: Row(children: [
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_t['total']!,
                                style: const TextStyle(
                                    color: AppColors.muted, fontSize: 15)),
                            Text(total.toStringAsFixed(2),
                                style: const TextStyle(
                                    color: AppColors.cream,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w600)),
                          ]),
                      const SizedBox(width: 24),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _sendOrder(context),
                          child: Text(_t['sendOrder']!),
                        ),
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
