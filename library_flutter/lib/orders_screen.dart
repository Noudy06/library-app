import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'app_state.dart';
import 'cart_item.dart';
import 'order.dart';
import 'order_service.dart';

class OrdersScreen extends StatefulWidget {
  final bool isArabic;
  const OrdersScreen({super.key, this.isArabic = true});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool _archive = false; // false = الحالية, true = الأرشيف
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _run(() async {});
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      await OrderService.load();
    } on OrderException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Map<String, String> get _t => widget.isArabic
      ? {
          'title': 'طلباتي',
          'current': 'الحالية',
          'archive': 'الأرشيف',
          'order': 'طلب',
          'location': 'الموقع',
          'payment': 'الدفع',
          'cash': 'نقداً',
          'credit': 'بطاقة',
          'total': 'المجموع',
          'returnDate': 'تاريخ الإرجاع',
          'empty': 'لا يوجد طلبات',
          'archiveEmpty': 'لا يوجد كتب في الأرشيف',
          'return': 'إرجاع',
          'returned': 'تم الإرجاع',
          'waiting': 'بانتظار موافقة المكتبة',
          'status': 'الحالة',
          'preparing': 'قيد التحضير',
          'shipped': 'تم الإرسال',
          'received': 'مستلمة',
          'cancelled': 'ملغي',
          'paid': 'مدفوع',
          'unpaid': 'غير مدفوع',
          'cancel': 'إلغاء الطلب',
          'shortage': 'الكمية المطلوبة غير متوفرة كاملة',
          'accept': 'قبول المتوفر',
        }
      : {
          'title': 'My Orders',
          'current': 'Current',
          'archive': 'Archive',
          'order': 'Order',
          'location': 'Location',
          'payment': 'Payment',
          'cash': 'Cash',
          'credit': 'Credit card',
          'total': 'Total',
          'returnDate': 'Return date',
          'empty': 'No orders yet',
          'archiveEmpty': 'No archived books yet',
          'return': 'Return',
          'returned': 'Returned',
          'waiting': 'Waiting for the library',
          'status': 'Status',
          'preparing': 'Preparing',
          'shipped': 'Shipped',
          'received': 'Received',
          'cancelled': 'Cancelled',
          'paid': 'Paid',
          'unpaid': 'Unpaid',
          'cancel': 'Cancel order',
          'shortage': 'Not enough copies for this order',
          'accept': 'Accept available',
        };

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';

  Widget _chip(String label, bool on, VoidCallback tap) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: tap,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: on ? AppColors.gold : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.cream),
            ),
            child: Text(label,
                style: TextStyle(
                    color: on ? AppColors.bgBottom : AppColors.cream,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection:
          widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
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

              // Current / Archive
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(children: [
                  _chip(_t['current']!, !_archive,
                      () => setState(() => _archive = false)),
                  _chip(_t['archive']!, _archive,
                      () => setState(() => _archive = true)),
                ]),
              ),

              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(color: AppColors.cream))
                    : _archive
                        ? _buildArchive()
                        : _buildCurrent(),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  // ------------------- CURRENT ORDERS -------------------
  Widget _buildCurrent() {
    return ValueListenableBuilder<List<Order>>(
      valueListenable: AppState.orders,
      builder: (_, orders, __) {
        if (orders.isEmpty) {
          return Center(
            child: Text(_t['empty']!,
                style: const TextStyle(color: AppColors.cream)),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (_, i) => _orderCard(orders[i]),
        );
      },
    );
  }

  Widget _orderCard(Order o) {
    final total =
        o.items.fold<double>(0, (s, it) => s + it.book.price * it.quantity);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.chip,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x80F8E7C9)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('${_t['order']!} #${o.id}',
              style: const TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
          const Spacer(),
          Text(_fmt(o.createdAt),
              style: const TextStyle(color: AppColors.cream, fontSize: 12)),
        ]),
        const SizedBox(height: 6),
        Text('${_t['location']!}: ${o.location}',
            style: const TextStyle(color: AppColors.cream)),
        Text(
            '${_t['payment']!}: ${o.payment == 'cash' ? _t['cash'] : _t['credit']} (${o.paid ? _t['paid'] : _t['unpaid']})',
            style: const TextStyle(color: AppColors.cream)),
        Text('${_t['status']!}: ${_t[o.status] ?? o.status}',
            style: const TextStyle(
                color: AppColors.gold, fontWeight: FontWeight.bold)),
        const Divider(color: Color(0x33F8E7C9)),

        // لكل كتاب: اسمه + تاريخ الإرجاع + زر الإرجاع
        ...o.items.map((it) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${it.book.name} — ${it.book.author}',
                            style: const TextStyle(color: AppColors.cream)),
                        if (it.returnDate != null)
                          Text(
                              '${_t['returnDate']!}: ${_fmt(it.returnDate!)}',
                              style: const TextStyle(
                                  color: AppColors.cream, fontSize: 12)),
                      ]),
                ),
                if (it.returned || it.returnRequested)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(it.returned ? _t['returned']! : _t['waiting']!,
                        style: const TextStyle(
                            color: AppColors.gold, fontSize: 12)),
                  )
                else if (o.status == 'received')
                  TextButton(
                    onPressed: () =>
                        _run(() => OrderService.requestReturn(o, it)),
                    child: Text(_t['return']!,
                        style: const TextStyle(color: AppColors.gold)),
                  ),
              ]),
            )),

        const SizedBox(height: 6),
        Row(children: [
          Text('${_t['total']!}: ${total.toStringAsFixed(2)}',
              style: const TextStyle(
                  color: AppColors.cream, fontWeight: FontWeight.bold)),
          const Spacer(),
          if (o.status == 'preparing')
            TextButton(
              onPressed: () => _run(() => OrderService.cancel(o)),
              child: Text(_t['cancel']!,
                  style: const TextStyle(color: AppColors.cream)),
            ),
        ]),
        if (o.awaitingDecision)
          Row(children: [
            Expanded(
              child: Text(_t['shortage']!,
                  style: const TextStyle(color: AppColors.cream)),
            ),
            TextButton(
              onPressed: () => _run(() => OrderService.acceptAvailable(o)),
              child: Text(_t['accept']!,
                  style: const TextStyle(color: AppColors.gold)),
            ),
          ]),
      ]),
    );
  }

  // ------------------- ARCHIVE (RETURNED BOOKS) -------------------
  Widget _buildArchive() {
    return ValueListenableBuilder<List<CartItem>>(
      valueListenable: AppState.archive,
      builder: (_, items, __) {
        if (items.isEmpty) {
          return Center(
            child: Text(_t['archiveEmpty']!,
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
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.chip,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0x80F8E7C9)),
              ),
              child: Row(children: [
                const Icon(Icons.menu_book_rounded,
                    color: AppColors.cream, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.name,
                            style: const TextStyle(
                                color: AppColors.cream,
                                fontWeight: FontWeight.w700,
                                fontSize: 15)),
                        Text('${b.category} • ${b.author}',
                            style: const TextStyle(
                                color: AppColors.cream, fontSize: 12)),
                        if (it.returnDate != null)
                          Text(_fmt(it.returnDate!),
                              style: const TextStyle(
                                  color: AppColors.gold, fontSize: 11)),
                      ]),
                ),
                const Icon(Icons.check_circle, color: AppColors.gold),
              ]),
            );
          },
        );
      },
    );
  }
}