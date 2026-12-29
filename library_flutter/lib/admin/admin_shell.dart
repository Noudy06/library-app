import 'package:flutter/material.dart';
import '../app_background.dart';
import '../app_colors.dart';
import 'admin_auth_service.dart';
import 'admin_login_screen.dart';
import 'admin_books_screen.dart';
import 'admin_add_book_screen.dart';
import 'admin_orders_screen.dart';

class AdminShell extends StatefulWidget {
  final bool isArabic;

  const AdminShell({super.key, this.isArabic = true});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;
  late bool _isArabic;

  @override
  void initState() {
    super.initState();
    _isArabic = widget.isArabic;
  }

  Future<void> _logout() async {
    await AdminAuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = _isArabic
        ? ['الكتب', 'إضافة كتاب', 'الطلبات', 'خروج']
        : ['Books', 'Add Book', 'Orders', 'Log out'];

    final pages = [
      AdminBooksScreen(isArabic: _isArabic),
      AdminAddBookScreen(
        isArabic: _isArabic,
        onAdded: () => setState(() => _index = 0),
      ),
      AdminOrdersScreen(isArabic: _isArabic),
    ];

    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.bgBottom,
        body: AppBackground(
          child: Row(
            children: [
              NavigationRail(
                backgroundColor: Colors.black.withValues(alpha: 0.25),
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
                labelType: NavigationRailLabelType.all,
                selectedIconTheme:
                const IconThemeData(color: AppColors.gold),
                unselectedIconTheme: IconThemeData(
                    color: AppColors.cream.withValues(alpha: 0.7)),
                selectedLabelTextStyle:
                const TextStyle(color: AppColors.gold),
                unselectedLabelTextStyle: TextStyle(
                    color: AppColors.cream.withValues(alpha: 0.7)),
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Image.asset(
                    'lib/images/logo.png',
                    height: 48,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.menu_book_rounded,
                      color: AppColors.cream,
                    ),
                  ),
                ),
                destinations: [
                  NavigationRailDestination(
                    icon: const Icon(Icons.menu_book),
                    label: Text(labels[0]),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.add_box),
                    label: Text(labels[1]),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.receipt_long),
                    label: Text(labels[2]),
                  ),
                ],
                trailing: Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: labels[3],
                            icon: const Icon(Icons.logout,
                                color: AppColors.cream),
                            onPressed: _logout,
                          ),
                          Text(
                            labels[3],
                            style: const TextStyle(
                                color: AppColors.cream, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(child: pages[_index]),
            ],
          ),
        ),
      ),
    );
  }
}

