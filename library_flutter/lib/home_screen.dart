import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'app_state.dart';
import 'book_details_screen.dart';
import 'login_screen.dart';
import 'book.dart';
import 'book_service.dart';
import 'token_storage.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';
import 'cart_item.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isArabic;
  const HomeScreen({super.key, this.isArabic = true});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late bool _isArabic;
  List<Book> _books = [];
  bool _loading = true;
  String _mode = 'all'; // all | author | category
  String? _selected;
  String _query = '';

  static const _covers = [
    Color(0xFFC99A5B), Color(0xFF7C5A4A), Color(0xFFD9C29A),
    Color(0xFF8E6B3E), Color(0xFFB58863), Color(0xFF5F4A3F),
  ];

  @override
  void initState() {
    super.initState();
    _isArabic = widget.isArabic;
    BookService.getBooks().then((b) {
      if (mounted) setState(() { _books = b; _loading = false; });
    });
  }

  Map<String, String> get _t => _isArabic
      ? {'search': 'ابحث باسم الكتاب أو المؤلف', 'all': 'الكل', 'author': 'المؤلف',
    'category': 'التصنيف', 'home': 'الرئيسية', 'cart': 'سلتي', 'orders': 'الطلبات',
    'fav': 'المفضلة', 'settings': 'الإعدادات', 'soon': 'قريباً', 'empty': 'لا يوجد كتب مطابقة'}
      : {'search': 'Search by book or author', 'all': 'All', 'author': 'Author',
    'category': 'Category', 'home': 'Home', 'cart': 'My Stack', 'orders': 'Orders',
    'fav': 'Favorites', 'settings': 'Settings', 'soon': 'Coming soon', 'empty': 'No matching books'};

  List<String> get _options => _mode == 'author'
      ? _books.map((b) => b.author).toSet().toList()
      : _mode == 'category'
      ? _books.map((b) => b.category).toSet().toList()
      : [];

  List<Book> get _filtered => _books.where((b) {
    final q = _query.trim().toLowerCase();
    final okQ = q.isEmpty ||
        b.name.toLowerCase().contains(q) ||
        b.author.toLowerCase().contains(q);
    final okF = _selected == null ||
        (_mode == 'author' ? b.author == _selected : b.category == _selected);
    return okQ && okF;
  }).toList();

  Future<void> _logout() async {
    await TokenStorage.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen(isArabic: _isArabic)),
          (_) => false,
    );
  }

  Widget _chip(String label, bool on, VoidCallback tap) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 8),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: tap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: on ? AppColors.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cream),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: on ? AppColors.bgBottom : AppColors.cream,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    ),
  );

  void _setMode(String m) => setState(() { _mode = m; _selected = null; });

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.bgBottom,
        body: AppBackground(
          child: SafeArea(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(children: [
                  const Text('TIME FOR BOOKS',
                      style: TextStyle(color: AppColors.cream, fontSize: 17,
                          fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                  const Spacer(),
                  Material(
                    color: AppColors.chip,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _isArabic = !_isArabic),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Text('EN | عربي',
                            style: TextStyle(color: AppColors.cream, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: _isArabic ? 'تسجيل الخروج' : 'Log out',
                    icon: const Icon(Icons.logout, color: AppColors.cream),
                    onPressed: _logout,
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: const TextStyle(color: AppColors.cream),
                  decoration: InputDecoration(
                    hintText: _t['search'],
                    hintStyle: const TextStyle(color: AppColors.cream),
                    prefixIcon: const Icon(Icons.search, color: AppColors.cream),
                    filled: true,
                    fillColor: AppColors.chip.withOpacity(0.6),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(color: AppColors.cream)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(color: AppColors.cream)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(children: [
                  _chip(_t['all']!, _mode == 'all', () => _setMode('all')),
                  _chip(_t['author']!, _mode == 'author', () => _setMode('author')),
                  _chip(_t['category']!, _mode == 'category', () => _setMode('category')),
                ]),
              ),
              if (_options.isNotEmpty) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: _options
                        .map((o) => _chip(o, _selected == o,
                            () => setState(() => _selected = _selected == o ? null : o)))
                        .toList(),
                  ),
                ),
              ],
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.cream))
                    : list.isEmpty
                    ? Center(child: Text(_t['empty']!, style: const TextStyle(color: AppColors.cream)))
                    : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3, mainAxisSpacing: 16,
                      crossAxisSpacing: 12, childAspectRatio: 0.58),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final b = list[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => BookDetailsScreen(book: b, isArabic: _isArabic))),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: _covers[b.id % _covers.length],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.cream),
                            ),
                            child: const Icon(Icons.menu_book_rounded, color: AppColors.cream, size: 34),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(b.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.cream, fontSize: 12, fontWeight: FontWeight.w700)),
                        Text(b.author, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.cream, fontSize: 11)),
                      ]),
                    );
                  },
                ),
              ),
            ]),
          ),
        ),
        bottomNavigationBar: Container(
          color: AppColors.chip,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                        _nav(Icons.home, _t['home']!, true),
                        ValueListenableBuilder<List<CartItem>>(
                          valueListenable: AppState.cart,
                          builder: (_, c, __) => _nav(
                            Icons.collections_bookmark,
                            '${_t['cart']} (${c.length})',
                            false,
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => CartScreen(isArabic: _isArabic))),
                          ),
                        ),
                        _nav(Icons.shopping_cart, _t['orders']!, false,
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => OrdersScreen(isArabic: _isArabic)))),
                        _nav(Icons.star, _t['fav']!, false,
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => FavoritesScreen(isArabic: _isArabic)))),
                        _nav(Icons.settings, _t['settings']!, false,
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => SettingsScreen(isArabic: _isArabic)))),
                      ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _nav(IconData icon, String label, bool on, {VoidCallback? onTap}) => InkWell(
    onTap: on
        ? null
        : (onTap ??
            () => ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(_t['soon']!)))),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: on ? AppColors.gold : AppColors.cream),
        Text(label,
            style: TextStyle(
                fontSize: 11, color: on ? AppColors.gold : AppColors.cream)),
      ]),
    ),
  );
}