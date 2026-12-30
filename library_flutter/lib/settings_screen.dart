import 'app_background.dart';
import 'app_colors.dart';
import 'package:flutter/material.dart';

import 'login_screen.dart';
import 'token_storage.dart';

class SettingsScreen extends StatefulWidget {
final bool isArabic;

const SettingsScreen({super.key, this.isArabic = true});

@override
State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

Map<String, String> get _t => widget.isArabic
? {
'title': 'الإعدادات',
'profile': 'الملف الشخصي',
'about': 'من نحن',
'notifications': 'الإشعارات',
'logout': 'تسجيل الخروج',
'logoutMessage': 'هل أنت متأكد أنك تريد تسجيل الخروج؟',
'cancel': 'إلغاء',
}
    : {
'title': 'Settings',
'profile': 'Profile',
'about': 'About Us',
'notifications': 'Notifications',
'logout': 'Log Out',
'logoutMessage': 'Are you sure you want to log out?',
'cancel': 'Cancel',
};

// تسجيل الخروج
Future<void> _logout() async {
final confirm = await showDialog<bool>(
context: context,
builder: (dialogContext) => AlertDialog(
backgroundColor: AppColors.bgMid,
title: Text(
_t['logout']!,
style: const TextStyle(
color: AppColors.gold,
fontWeight: FontWeight.bold,
),
),
content: Text(
_t['logoutMessage']!,
style: const TextStyle(
color: AppColors.cream,
fontSize: 15,
),
),
actions: [
TextButton(
onPressed: () => Navigator.pop(dialogContext, false),
child: Text(
_t['cancel']!,
style: const TextStyle(color: AppColors.cream),
),
),
TextButton(
onPressed: () => Navigator.pop(dialogContext, true),
child: Text(
_t['logout']!,
style: const TextStyle(
color: Colors.redAccent,
fontWeight: FontWeight.bold,
),
),
),
],
),
);

if (confirm != true || !mounted) return;

// حذف بيانات تسجيل الدخول
await TokenStorage.clear();

if (!mounted) return;

// العودة إلى شاشة تسجيل الدخول
Navigator.pushAndRemoveUntil(
context,
MaterialPageRoute(
builder: (_) => LoginScreen(isArabic: widget.isArabic),
),
(route) => false,
);
}

// نافذة من نحن
void _showAbout() {
showDialog(
context: context,
builder: (_) => AlertDialog(
backgroundColor: AppColors.bgMid,
title: Text(
_t['about']!,
style: const TextStyle(
color: AppColors.gold,
fontWeight: FontWeight.bold,
),
),
content: Text(
widget.isArabic
? 'TIME FOR BOOKS\nمكتبتك المفضلة في متناول يدك.\nالإصدار 1.0.0'
    : 'TIME FOR BOOKS\nYour favorite library in your hands.\nVersion 1.0.0',
style: const TextStyle(
color: AppColors.cream,
height: 1.6,
),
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

// عناصر الإعدادات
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
padding: const EdgeInsets.symmetric(
horizontal: 14,
vertical: 14,
),
child: Row(
children: [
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
const Icon(
Icons.arrow_forward_ios,
color: AppColors.cream,
size: 15,
),
],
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
child: Column(
children: [
// Header
Padding(
padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
child: Row(
children: [
IconButton(
icon: const Icon(
Icons.arrow_back_ios_new,
color: AppColors.cream,
),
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
],
),
),

Expanded(
child: ListView(
padding: const EdgeInsets.all(16),
children: [
// Profile
_tile(
icon: Icons.person_outline,
title: _t['profile']!,
onTap: () {
// لاحقاً: شاشة الملف الشخصي
},
),

// About Us
_tile(
icon: Icons.info_outline,
title: _t['about']!,
onTap: _showAbout,
),

// Notifications
_tile(
icon: Icons.notifications_none,
title: _t['notifications']!,
onTap: () {
// لاحقاً: شاشة الإشعارات
},
),

// Logout
_tile(
icon: Icons.logout_rounded,
title: _t['logout']!,
onTap: _logout,
),
],
),
),
],
),
),
),
),
);
}
}
