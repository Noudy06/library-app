import 'package:flutter/material.dart';
import '../app_colors.dart';
import 'admin_book.dart';
import 'admin_book_details_dialog.dart';
import 'admin_book_service.dart';
import 'admin_ui.dart';

class AdminBooksScreen extends StatefulWidget {
  final bool isArabic;

  const AdminBooksScreen({super.key, required this.isArabic});

  @override
  State<AdminBooksScreen> createState() => _AdminBooksScreenState();
}

class _AdminBooksScreenState extends State<AdminBooksScreen> {
  final _search = TextEditingController();
  List<AdminBook> _books = [];
  List<AdminCategory> _categories = [];
  int? _categoryFilter;
  bool _loading = true;
  String? _error;

  Map<String, String> get _t => widget.isArabic
      ? {
    'title': 'الكتب',
    'search': 'ابحثي باسم الكتاب أو المؤلف أو التصنيف',
    'all': 'كل التصنيفات',
    'name': 'اسم الكتاب',
    'author': 'المؤلف',
    'category': 'التصنيف',
    'price': 'السعر',
    'quantity': 'الكمية',
    'empty': 'لا توجد نتائج',
    'retry': 'إعادة المحاولة',
  }
      : {
    'title': 'Books',
    'search': 'Search by book, author or category',
    'all': 'All categories',
    'name': 'Book name',
    'author': 'Author',
    'category': 'Category',
    'price': 'Price',
    'quantity': 'Quantity',
    'empty': 'No results',
    'retry': 'Retry',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final books = await AdminBookService.getBooks();
      final cats = await AdminBookService.getCategories();
      if (!mounted) return;
      setState(() {
        _books = books;
        _categories = cats;
        _loading = false;
      });
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  String _categoryName(int id) {
    for (final c in _categories) {
      if (c.id == id) return c.name(widget.isArabic);
    }
    return '-';
  }

  List<AdminBook> get _filtered {
    final q = _search.text.trim().toLowerCase();
    return _books.where((b) {
      final okText = q.isEmpty ||
          b.nameAr.toLowerCase().contains(q) ||
          (b.nameEn ?? '').toLowerCase().contains(q) ||
          b.authorAr.toLowerCase().contains(q) ||
          (b.authorEn ?? '').toLowerCase().contains(q) ||
          _categoryName(b.categoryId).toLowerCase().contains(q);
      final okCat = _categoryFilter == null || b.categoryId == _categoryFilter;
      return okText && okCat;
    }).toList();
  }

  Widget _body() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.gold));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!,
                style: const TextStyle(color: Color(0xFFFFB4A8))),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _load,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.cream,
                side: const BorderSide(color: AppColors.cream),
              ),
              child: Text(_t['retry']!),
            ),
          ],
        ),
      );
    }

    final list = _filtered;
    if (list.isEmpty) {
      return Center(
        child: Text(_t['empty']!,
            style: const TextStyle(color: AppColors.cream, fontSize: 18)),
      );
    }

    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          showCheckboxColumn: false,
          headingTextStyle: const TextStyle(
              color: AppColors.gold, fontWeight: FontWeight.bold),
          dataTextStyle: const TextStyle(color: AppColors.cream),
          columns: [
            DataColumn(label: Text(_t['name']!)),
            DataColumn(label: Text(_t['author']!)),
            DataColumn(label: Text(_t['category']!)),
            DataColumn(label: Text(_t['price']!), numeric: true),
            DataColumn(label: Text(_t['quantity']!), numeric: true),
          ],
          rows: list
              .map((b) => DataRow(
            onSelectChanged: (_) => showAdminBookDetails(
              context,
              book: b,
              categoryName: _categoryName(b.categoryId),
              isArabic: widget.isArabic,
            ),
            cells: [
              DataCell(Text(b.name(widget.isArabic))),
              DataCell(Text(b.author(widget.isArabic))),
              DataCell(Text(_categoryName(b.categoryId))),
              DataCell(Text(b.price.toStringAsFixed(2))),
              DataCell(Text('${b.quantity}')),
            ],
          ))
              .toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t['title']!,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  cursorColor: AppColors.gold,
                  style: const TextStyle(color: AppColors.cream),
                  decoration: adminInputDecoration(
                      label: _t['search']!, icon: Icons.search),
                ),
              ),
              const SizedBox(width: 14),
              SizedBox(
                width: 240,
                child: DropdownButtonFormField<int?>(
                  value: _categoryFilter,
                  dropdownColor: AppColors.bgMid,
                  iconEnabledColor: AppColors.gold,
                  style: const TextStyle(color: AppColors.cream),
                  decoration: adminInputDecoration(
                      label: _t['category']!, icon: Icons.category),
                  items: [
                    DropdownMenuItem<int?>(
                        value: null, child: Text(_t['all']!)),
                    ..._categories.map((c) => DropdownMenuItem<int?>(
                      value: c.id,
                      child: Text(c.name(widget.isArabic)),
                    )),
                  ],
                  onChanged: (v) => setState(() => _categoryFilter = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(child: _body()),
        ],
      ),
    );
  }
}