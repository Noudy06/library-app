import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'app_state.dart';
import 'custom_text_field.dart';
import 'order_service.dart';

class CheckoutScreen extends StatefulWidget {
  final bool isArabic;
  const CheckoutScreen({super.key, this.isArabic = true});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _locationController = TextEditingController();
  String _payment = 'cash'; // 'cash' | 'credit'
  bool _sending = false;

  Map<String, String> get _t => widget.isArabic
      ? {
          'title': 'إتمام الطلب',
          'location': 'موقع الاستلام',
          'payment': 'طريقة الدفع',
          'cash': 'نقداً',
          'credit': 'بطاقة',
          'confirm': 'تأكيد الطلب',
          'needLocation': 'الرجاء إدخال الموقع',
          'total': 'المجموع',
          'books': 'عدد الكتب',
        }
      : {
          'title': 'Checkout',
          'location': 'Pickup location',
          'payment': 'Payment method',
          'cash': 'Cash',
          'credit': 'Credit card',
          'confirm': 'Confirm Order',
          'needLocation': 'Please enter your location',
          'total': 'Total',
          'books': 'Books',
        };

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final loc = _locationController.text.trim();
    if (loc.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_t['needLocation']!)));
      return;
    }
    setState(() => _sending = true);
    try {
      await AppState.placeOrder(location: loc, payment: _payment);
      if (!mounted) return;
      Navigator.pop(context, true); // true = تم الطلب
    } on OrderException catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Widget _payChip(String label, bool on, VoidCallback tap) => InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: tap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: on ? AppColors.gold : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cream),
          ),
          child: Text(label,
              style: TextStyle(
                  color: on ? AppColors.bgBottom : AppColors.cream,
                  fontWeight: FontWeight.w600)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final items = AppState.cart.value;
    final total = items.fold<double>(0, (s, it) => s + it.book.price);

    return Directionality(
      textDirection:
          widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.bgBottom,
        body: AppBackground(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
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
                    const SizedBox(height: 16),

                    // الموقع
                    CustomTextField(
                      controller: _locationController,
                      label: _t['location']!,
                      icon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 20),

                    // طريقة الدفع
                    Text(_t['payment']!,
                        style: const TextStyle(
                            color: AppColors.gold,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Row(children: [
                      _payChip(_t['cash']!, _payment == 'cash',
                          () => setState(() => _payment = 'cash')),
                      const SizedBox(width: 10),
                      _payChip(_t['credit']!, _payment == 'credit',
                          () => setState(() => _payment = 'credit')),
                    ]),
                    const SizedBox(height: 24),

                    // ملخص الطلب
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: AppColors.chip,
                          borderRadius: BorderRadius.circular(16)),
                      child: Column(children: [
                        Row(children: [
                          Text(_t['books']!,
                              style:
                                  const TextStyle(color: AppColors.cream)),
                          const Spacer(),
                          Text('${items.length}',
                              style: const TextStyle(
                                  color: AppColors.cream,
                                  fontWeight: FontWeight.bold)),
                        ]),
                        const SizedBox(height: 8),
                        Row(children: [
                          Text(_t['total']!,
                              style:
                                  const TextStyle(color: AppColors.cream)),
                          const Spacer(),
                          Text(total.toStringAsFixed(2),
                              style: const TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.bold)),
                        ]),
                      ]),
                    ),
                    const SizedBox(height: 24),

                    // زر التأكيد
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _sending ? null : _confirm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.bgBottom,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                        ),
                        child: Text(_t['confirm']!,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold)),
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