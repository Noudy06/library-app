import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'app_state.dart';
import 'app_widgets.dart';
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

  Widget _summaryRow(String label, String value, Color color) => Row(children: [
        Text(label,
            style: const TextStyle(color: AppColors.muted, fontSize: 16)),
        const Spacer(),
        Text(value,
            style: TextStyle(
                color: color, fontSize: 18, fontWeight: FontWeight.w600)),
      ]);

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
            child: Column(children: [
              AppHeader(_t['title']!),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // الموقع
                        CustomTextField(
                          controller: _locationController,
                          label: _t['location']!,
                          icon: Icons.location_on_outlined,
                        ),
                        const SizedBox(height: 24),

                        // طريقة الدفع
                        Text(_t['payment']!,
                            style: const TextStyle(
                                color: AppColors.cream,
                                fontSize: 15,
                                fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        AppTabs(
                          labels: [_t['cash']!, _t['credit']!],
                          selected: _payment == 'cash' ? 0 : 1,
                          onTap: (i) => setState(
                              () => _payment = i == 0 ? 'cash' : 'credit'),
                        ),
                        const SizedBox(height: 24),

                        // ملخص الطلب
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              color: AppColors.chip,
                              borderRadius: BorderRadius.circular(16)),
                          child: Column(children: [
                            _summaryRow(_t['books']!, '${items.length}',
                                AppColors.cream),
                            const Divider(color: AppColors.line, height: 24),
                            _summaryRow(_t['total']!, total.toStringAsFixed(2),
                                AppColors.gold),
                          ]),
                        ),
                      ]),
                ),
              ),

              // زر التأكيد
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _sending ? null : _confirm,
                    child: Text(_t['confirm']!),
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
