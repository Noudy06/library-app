import 'dart:async';
import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'app_language.dart';
import 'app_state.dart';
import 'app_widgets.dart';
import 'book_cover.dart';
import 'book_details_screen.dart';
import 'login_screen.dart';
import 'book.dart';
import 'book_service.dart';
import 'auth_service.dart';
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
  List<Book> _allBooks = [];
  bool _loading = true;
  String _mode = 'all'; // all | author | category
  String? _selected;
  String _query = '';
  Timer? _timer;
  int _request = 0;

  static const _modes = ['all', 'author', 'category'];

  @override
  void initState() {
    super.initState();
    _isArabic = widget.isArabic;
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Map<String, String> get _t => _isArabic
      ? {'search': 'ابحث باسم الكتاب أو المؤلف', 'all': 'الكل', 'author': 'المؤلف',
    'category': 'التصنيف', 'home': 'الرئيسية', 'cart': 'سلتي', 'orders': 'الطلبات',
    'fav': 'المفضلة', 'settings': 'الإعدادات', 'empty': 'لا يوجد كتب مطابقة',
    'available': 'متوفر', 'out': 'غير متوفر'}
      : {'search': 'Search by book or author', 'all': 'All', 'author': 'Author',
    'category': 'Category', 'home': 'Home', 'cart': 'My Stack', 'orders': 'Orders',
    'fav': 'Favorites', 'settings': 'Settings', 'empty': 'No matching books',
    'available': 'Stock:', 'out': 'Out of stock'};

  Map<String, String> get _options => _mode == 'author'
      ? {for (final b in _allBooks) b.authorAr: b.author(_isArabic)}
      : _mode == 'category'
      ? {for (final c in BookService.categories.values) '${c.id}': c.name(_isArabic)}
      : {};

  Future<void> _load() async {
    final request = ++_request;
    final search = _query.trim();
    final selected = _selected;
    final books = await BookService.getBooks(
      search: search,
      categoryId: _mode == 'category' ? selected : null,
      author: _mode == 'author' ? selected : null,
    );
    if (!mounted || request != _request) return;
    setState(() {
      if (search.isEmpty && selected == null) _allBooks = books;
      _books = books;
      _loading = false;
    });
  }

  void _search(String value) {
    _query = value;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 400), _load);
  }

  void _setMode(String mode) {
    setState(() {
      _mode = mode;
      _selected = null;
    });
    _load();
  }

  void _select(String option) {
    setState(() => _selected = _selected == option ? null : option);
    _load();
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen(isArabic: _isArabic)),
          (_) => false,
    );
  }

  void _open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  Widget _chip(String value, String label) {
    final on = _selected == value;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _select(value),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: on ? AppColors.gold : AppColors.chip,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: on ? AppColors.gold : AppColors.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: on ? AppColors.bgBottom : AppColors.cream,
              fontWeight: on ? FontWeight.w600 : FontWeight.w400,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color),
      );

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.bgBottom,
        body: AppBackground(
          child: SafeArea(
            child: Column(children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 8, 0),
                child: Row(children: [
                  Image.asset('lib/images/logo.png',
                      height: 34, color: AppColors.gold),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('TIME FOR BOOKS',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: AppColors.gold, fontSize: 18,
                            fontWeight: FontWeight.w600)),
                  ),
                  LanguageButton(
                    isArabic: _isArabic,
                    onTap: () => setState(
                        () => AppLanguage.isArabic = _isArabic = !_isArabic),
                  ),
                  IconButton(
                    tooltip: _isArabic ? 'تسجيل الخروج' : 'Log out',
                    icon: const Icon(Icons.logout, color: AppColors.muted),
                    onPressed: _logout,
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: TextField(
                  onChanged: _search,
                  style: const TextStyle(color: AppColors.cream, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: _t['search'],
                    hintStyle: const TextStyle(color: AppColors.muted, fontSize: 15),
                    prefixIcon: const Icon(Icons.search, color: AppColors.muted),
                    filled: true,
                    fillColor: AppColors.chip,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: _border(AppColors.border),
                    enabledBorder: _border(AppColors.border),
                    focusedBorder: _border(AppColors.gold),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppTabs(
                  labels: [for (final m in _modes) _t[m]!],
                  selected: _modes.indexOf(_mode),
                  onTap: (i) => _setMode(_modes[i]),
                ),
              ),
              if (_options.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      for (final o in _options.entries) _chip(o.key, o.value),
                    ],
                  ),
                ),
              ],
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _books.isEmpty
                    ? Center(child: Text(_t['empty']!,
                        style: const TextStyle(color: AppColors.muted, fontSize: 16)))
                    : GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220, mainAxisSpacing: 20,
                      crossAxisSpacing: 16, childAspectRatio: 0.55),
                  itemCount: _books.length,
                  itemBuilder: (_, i) => _bookCard(_books[i]),
                ),
              ),
            ]),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColors.chip,
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(children: [
                _nav(Icons.home_outlined, _t['home']!),
                ValueListenableBuilder<List<CartItem>>(
                  valueListenable: AppState.cart,
                  builder: (_, c, __) => _nav(
                    Icons.layers_outlined,
                    '${_t['cart']} (${c.length})',
                    onTap: () => _open(CartScreen(isArabic: _isArabic)),
                  ),
                ),
                _nav(Icons.inventory_2_outlined, _t['orders']!,
                    onTap: () => _open(OrdersScreen(isArabic: _isArabic))),
                _nav(Icons.star_border, _t['fav']!,
                    onTap: () => _open(FavoritesScreen(isArabic: _isArabic))),
                _nav(Icons.tune, _t['settings']!,
                    onTap: () => _open(SettingsScreen(isArabic: _isArabic))),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bookCard(Book b) => InkWell(
    borderRadius: BorderRadius.circular(4),
    onTap: () => _open(BookDetailsScreen(book: b, isArabic: _isArabic)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: BookCover(b, title: b.name(_isArabic))),
      const SizedBox(height: 8),
      Text(b.name(_isArabic), maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.cream, fontSize: 16, fontWeight: FontWeight.w600)),
      Row(children: [
        Expanded(
          child: Text(b.author(_isArabic), maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.muted, fontSize: 14)),
        ),
        const SizedBox(width: 8),
        Text(b.copies > 0 ? '${_t['available']} ${b.copies}' : _t['out']!,
            style: TextStyle(
                color: b.copies > 0 ? AppColors.gold : AppColors.danger,
                fontSize: 14, fontWeight: FontWeight.w500)),
      ]),
    ]),
  );

  Widget _nav(IconData icon, String label, {VoidCallback? onTap}) {
    final color = onTap == null ? AppColors.gold : AppColors.muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: color),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label,
                  style: TextStyle(
                      fontSize: 13, color: color,
                      fontWeight: onTap == null ? FontWeight.w600 : FontWeight.w400)),
            ),
          ]),
        ),
      ),
    );
  }
}
