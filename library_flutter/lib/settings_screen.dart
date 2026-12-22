import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';

class SettingsScreen extends StatefulWidget {
  final bool isArabic;
  const SettingsScreen({super.key, this.isArabic = true});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // محلي حالياً لحد ما نربطه بثيم عام
  bool _isDark = true;

  Map<String, String> get _t => widget.isArabic
      ? {
          'title': 'الإعدادات',
          'profile': 'الملف الشخصي',
          'theme': 'الوضع',
          'light': 'فاتح',
          'dark': 'داكن',
          'about': 'من نحن',
          'notifications': 'الإشعارات',
        }
      : {
          'title': 'Settings',
          'profile': 'Profile',
          'theme': 'Light / Dark',
          'light': 'Light',
          'dark': 'Dark',
          'about': 'About Us',
          'notifications': 'Notifications',
        };

  void _showAbout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgMid,
        title: Text(
          _t['about']!,
          style: const TextStyle(
              color: AppColors.gold, fontWeight: FontWeight.bold),
        ),
        content: Text(
          widget.isArabic
              ? 'TIME FOR BOOKS\nمكتبتك المفضلة في متناول يدك.\nالإصدار 1.0.0'
              : 'TIME FOR BOOKS\nYour favorite library in your hands.\nVersion 1.0.0',
          style: const TextStyle(color: AppColors.cream, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              widget.isArabic ? 'حسناً' : 'OK',
              style: const TextStyle(color: AppColors.gold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) =>
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.chip,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0x80F8E7C9)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(children: [
              Icon(icon, color: AppColors.gold),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.cream,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios,
                  color: AppColors.cream, size: 15),
            ]),
          ),
        ),
      );

  Widget _themeChip(String label, bool on, VoidCallback tap) => InkWell(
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
                  Text(
                    _t['title']!,
                    style: const TextStyle(
                      color: AppColors.cream,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ]),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Profile — placeholder، لاحقاً
                    _tile(
                      icon: Icons.person_outline,
                      title: _t['profile']!,
                      onTap: () {
                        // لاحقاً: شاشة الملف الشخصي
                      },
                    ),

                    // Light / Dark (داخل نفس الصفحة)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.chip,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0x80F8E7C9)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Icon(Icons.brightness_6_outlined,
                                color: AppColors.gold),
                            const SizedBox(width: 12),
                            Text(
                              _t['theme']!,
                              style: const TextStyle(
                                color: AppColors.cream,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ]),
                          const SizedBox(height: 10),
                          Row(children: [
                            _themeChip(_t['light']!, !_isDark,
                                () => setState(() => _isDark = false)),
                            const SizedBox(width: 10),
                            _themeChip(_t['dark']!, _isDark,
                                () => setState(() => _isDark = true)),
                          ]),
                        ],
                      ),
                    ),

                    // About Us
                    _tile(
                      icon: Icons.info_outline,
                      title: _t['about']!,
                      onTap: _showAbout,
                    ),

                    // Notifications — placeholder، لاحقاً
                    _tile(
                      icon: Icons.notifications_none,
                      title: _t['notifications']!,
                      onTap: () {
                        // لاحقاً: شاشة الإشعارات
                      },
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}