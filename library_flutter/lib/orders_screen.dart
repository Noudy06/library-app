import 'dart:math';
import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'app_state.dart';
import 'app_widgets.dart';
import 'book_cover.dart';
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
          'cash': 'نقداً',
          'credit': 'بطاقة',
          'total': 'المجموع',
          'returnDate': 'تاريخ الإرجاع',
          'until': 'حتى',
          'late': 'متأخر عن',
          'empty': 'لا يوجد طلبات',
          'archiveEmpty': 'لا يوجد كتب في الأرشيف',
          'return': 'إرجاع',
          'returned': 'تم الإرجاع',
          'waiting': 'بانتظار موافقة المكتبة',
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
          'cash': 'Cash',
          'credit': 'Credit card',
          'total': 'Total',
          'returnDate': 'Return date',
          'until': 'until',
          'late': 'Late, due',
          'empty': 'No orders yet',
          'archiveEmpty': 'No archived books yet',
          'return': 'Return',
          'returned': 'Returned',
          'waiting': 'Waiting for the library',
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

  String get _comma => widget.isArabic ? '، ' : ', ';

  DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  String _daysLeft(int days) {
    if (days == 0) return widget.isArabic ? 'اليوم آخر يوم' : 'Last day';
    if (!widget.isArabic) return days == 1 ? '1 day left' : '$days days left';
    if (days == 1) return 'يبقى يوم واحد';
    if (days == 2) return 'يبقى يومان';
    return days <= 10 ? 'يبقى $days أيام' : 'يبقى $days يوماً';
  }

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
              AppHeader(_t['title']!),

              // Current / Archive
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: AppTabs(
                  labels: [_t['current']!, _t['archive']!],
                  selected: _archive ? 1 : 0,
                  onTap: (i) => setState(() => _archive = i == 1),
                ),
              ),

              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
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
                style: const TextStyle(color: AppColors.muted, fontSize: 16)),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          itemCount: orders.length,
          itemBuilder: (_, i) => _orderCard(orders[i]),
        );
      },
    );
  }

  static const _steps = ['preparing', 'shipped', 'received'];

  Widget _orderCard(Order o) {
    final total =
        o.items.fold<double>(0, (s, it) => s + it.book.price * it.quantity);
    final step = _steps.indexOf(o.status);
    const info = TextStyle(color: AppColors.muted, fontSize: 15);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.chip,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(_t[o.status] ?? o.status,
                style: TextStyle(
                    color: step < 0 ? AppColors.danger : AppColors.gold,
                    fontWeight: FontWeight.w600,
                    fontSize: 22)),
          ),
          Text('${_t['order']!} #${o.id}', style: info),
        ]),
        const SizedBox(height: 8),
        if (step >= 0) ...[
          Row(children: [
            for (var i = 0; i < _steps.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: i <= step ? AppColors.gold : AppColors.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ]),
          const SizedBox(height: 12),
        ],
        Text('${_fmt(o.createdAt)}$_comma${o.location}', style: info),
        Text(
            '${o.payment == 'cash' ? _t['cash'] : _t['credit']}$_comma${o.paid ? _t['paid'] : _t['unpaid']}',
            style: info),
        const SizedBox(height: 12),

        // لكل كتاب: اسمه + تاريخ الإرجاع + زر الإرجاع
        for (final it in o.items) _orderItem(o, it),

        const Divider(color: AppColors.line, height: 1),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: Text('${_t['total']!} ${total.toStringAsFixed(2)}',
                style: const TextStyle(
                    color: AppColors.cream,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
          ),
          if (o.status == 'preparing')
            OutlinedButton(
              onPressed: () => _run(() => OrderService.cancel(o)),
              child: Text(_t['cancel']!,
                  style: const TextStyle(color: AppColors.danger)),
            ),
        ]),
        if (o.awaitingDecision)
          Row(children: [
            Expanded(
              child: Text(_t['shortage']!,
                  style: const TextStyle(color: AppColors.cream)),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: () => _run(() => OrderService.acceptAvailable(o)),
              child: Text(_t['accept']!),
            ),
          ]),
      ]),
    );
  }

  Widget _orderItem(Order o, CartItem it) {
    final due = it.returnDate;
    var counting = false;
    var left = 0;
    var total = 0;
    if (due != null && !it.returned && o.status != 'cancelled') {
      counting = true;
      left = _day(due).difference(_day(DateTime.now())).inDays;
      total = _day(due).difference(_day(o.createdAt)).inDays;
    }
    final overdue = counting && left < 0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(children: [
        if (counting)
          CustomPaint(
            size: const Size(44, 44),
            painter: _ClockPainter(total > 0 ? left / total : 0.0),
          )
        else
          SizedBox(
            width: 44,
            child: Icon(
                it.returned ? Icons.check_circle : Icons.menu_book_rounded,
                color: it.returned ? AppColors.gold : AppColors.muted,
                size: 28),
          ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(it.book.name(widget.isArabic),
                style: const TextStyle(
                    color: AppColors.cream,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            if (due != null)
              Text(
                  overdue
                      ? '${_t['late']!} ${_fmt(due)}'
                      : counting
                          ? '${_daysLeft(left)}$_comma${_t['until']!} ${_fmt(due)}'
                          : '${_t['returnDate']!} ${_fmt(due)}',
                  style: TextStyle(
                      color: overdue ? AppColors.danger : AppColors.muted,
                      fontSize: 14)),
          ]),
        ),
        const SizedBox(width: 8),
        if (it.returned || it.returnRequested)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 104),
            child: Text(it.returned ? _t['returned']! : _t['waiting']!,
                textAlign: TextAlign.end,
                style: const TextStyle(color: AppColors.muted, fontSize: 14)),
          )
        else if (o.status == 'received')
          OutlinedButton(
            onPressed: () => _run(() => OrderService.requestReturn(o, it)),
            child: Text(_t['return']!),
          ),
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
                style: const TextStyle(color: AppColors.muted, fontSize: 16)),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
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
              ),
              child: Row(children: [
                SizedBox(width: 48, height: 68, child: BookCover(b)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.name(widget.isArabic),
                            style: const TextStyle(
                                color: AppColors.cream,
                                fontWeight: FontWeight.w600,
                                fontSize: 17)),
                        Text(
                            '${b.categoryName(widget.isArabic)} • ${b.author(widget.isArabic)}',
                            style: const TextStyle(
                                color: AppColors.muted, fontSize: 14)),
                        if (it.returnDate != null)
                          Text(_fmt(it.returnDate!),
                              style: const TextStyle(
                                  color: AppColors.gold, fontSize: 14)),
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

class _ClockPainter extends CustomPainter {
  final double part;
  const _ClockPainter(this.part);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = AppColors.border;
    canvas.drawCircle(center, radius, ring);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * part.clamp(0.0, 1.0),
      false,
      ring..color = AppColors.gold,
    );
    final hands = Paint()
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = AppColors.cream;
    canvas.drawLine(center, center + const Offset(0, -10), hands);
    canvas.drawLine(center, center + const Offset(6, 5), hands);
  }

  @override
  bool shouldRepaint(_ClockPainter old) => old.part != part;
}
