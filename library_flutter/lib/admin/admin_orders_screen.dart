import 'package:flutter/material.dart';
import '../app_colors.dart';
import 'admin_book_service.dart';
import 'admin_order_service.dart';

class AdminOrdersScreen extends StatefulWidget {
  final bool isArabic;

  const AdminOrdersScreen({super.key, required this.isArabic});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  List<AdminOrder> _orders = [];
  bool _loading = true;
  String? _error;

  // نص بالعربي أو بالإنكليزي حسب لغة اللوحة
  String tr(String ar, String en) => widget.isArabic ? ar : en;

  String _statusName(String status) {
    switch (status) {
      case 'preparing':
        return tr('قيد التحضير', 'Preparing');
      case 'shipped':
        return tr('تم الإرسال', 'Shipped');
      case 'received':
        return tr('مستلمة', 'Received');
      default:
        return tr('ملغي', 'Cancelled');
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final orders = await AdminOrderService.getOrders();
      _orders = orders;
    } catch (e) {
      _error = _messageOf(e);
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  String _messageOf(Object e) => e is AdminApiException
      ? e.message
      : tr('تعذر الاتصال بالسيرفر', 'Could not reach the server');

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _nextStatus(AdminOrder order) async {
    try {
      final message = await AdminOrderService.moveToNextStatus(order);
      if (message != null) _showMessage(message);
    } catch (e) {
      _showMessage(_messageOf(e));
    }
    _load();
  }

  Future<void> _setPaid(AdminOrder order, bool paid) async {
    try {
      await AdminOrderService.setPaid(order, paid);
    } catch (e) {
      _showMessage(_messageOf(e));
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                tr('الطلبات', 'Orders'),
                style: const TextStyle(
                    color: AppColors.cream,
                    fontSize: 26,
                    fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              IconButton(
                tooltip: tr('تحديث', 'Refresh'),
                icon: const Icon(Icons.refresh, color: AppColors.gold),
                onPressed: _load,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.gold));
    }
    if (_error != null) {
      return Center(
        child: Text(_error!,
            style: const TextStyle(color: Color(0xFFFFB4A8))),
      );
    }
    if (_orders.isEmpty) {
      return Center(
        child: Text(tr('لا توجد طلبات', 'No orders'),
            style: const TextStyle(color: AppColors.cream)),
      );
    }
    return ListView(
      children: _orders.map(_orderCard).toList(),
    );
  }

  Widget _orderCard(AdminOrder order) {
    final cancelled = order.status == 'cancelled';
    final next = order.nextStatus;

    return Card(
      color: Colors.black.withValues(alpha: 0.25),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // رقم الطلب واسم المستعير
            Text(
              '${tr('طلب', 'Order')} #${order.id} — ${order.borrowerName}',
              style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            // الكتب مع الكمية وموعد الإرجاع
            for (final item in order.items)
              Text(
                '• ${item.bookName} × ${item.quantity}   '
                '${tr('الإرجاع', 'Return')}: ${item.returnDate}',
                style: const TextStyle(color: AppColors.cream),
              ),
            const SizedBox(height: 12),

            Row(
              children: [
                // الحالة الحالية
                Chip(
                  backgroundColor: AppColors.chip,
                  label: Text(_statusName(order.status),
                      style: const TextStyle(color: AppColors.cream)),
                ),
                const SizedBox(width: 8),

                // زر النقل للحالة التالية (يختفي بعد "مستلمة" أو إذا ملغي)
                if (next != null)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.bgBottom),
                    onPressed: () => _nextStatus(order),
                    child: Text(
                        '${tr('نقل إلى', 'Move to')}: ${_statusName(next)}'),
                  ),
                const Spacer(),

                // حالة الدفع
                Text(
                  order.paymentStatus == 'paid'
                      ? tr('مدفوع', 'Paid')
                      : tr('غير مدفوع', 'Unpaid'),
                  style: const TextStyle(color: AppColors.cream),
                ),
                Switch(
                  activeColor: AppColors.gold,
                  value: order.paymentStatus == 'paid',
                  onChanged:
                      cancelled ? null : (paid) => _setPaid(order, paid),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
