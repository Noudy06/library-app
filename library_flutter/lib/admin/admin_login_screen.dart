import 'package:flutter/material.dart';
import '../app_background.dart';
import '../app_colors.dart';
import '../app_language.dart';
import '../custom_text_field.dart';
import 'admin_auth_service.dart';
import 'admin_shell.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isArabic = AppLanguage.isArabic;
  bool _loading = false;
  String? _error;

  Map<String, String> get _t => _isArabic
      ? {
    'phoneLabel': 'رقم الهاتف',
    'phoneError': 'رقم الهاتف يجب أن يكون 10 أرقام',
    'passwordLabel': 'كلمة السر',
    'passwordError': 'الرجاء إدخال كلمة السر',
    'loginBtn': 'تسجيل الدخول',
    'invalid_credentials': 'رقم الهاتف أو كلمة السر غير صحيحة',
    'not_librarian': 'هذا الحساب ليس لصاحب مكتبة',
    'network': 'تعذر الاتصال بالسيرفر',
  }
      : {
    'phoneLabel': 'Phone Number',
    'phoneError': 'Phone number must be 10 digits',
    'passwordLabel': 'Password',
    'passwordError': 'Please enter your password',
    'loginBtn': 'Log In',
    'invalid_credentials': 'Wrong phone number or password',
    'not_librarian': 'This account is not a librarian',
    'network': 'Cannot reach the server',
  };

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    final res = await AdminAuthService.login(
      _phoneController.text.trim(),
      _passwordController.text,
    );
    if (!mounted) return;

    if (res.ok) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => AdminShell(isArabic: _isArabic)),
      );
      return;
    }

    setState(() {
      _loading = false;
      _error = _t[res.error] ?? _t['invalid_credentials'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.bgBottom,
        body: AppBackground(
          child: SafeArea(
            child: Stack(
              children: [
                // زر اللغة
                Positioned(
                  top: 16,
                  left: 16,
                  child: Material(
                    color: AppColors.chip,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(
                          () => AppLanguage.isArabic = _isArabic = !_isArabic),
                      child: const Padding(
                        padding:
                        EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Text(
                          'EN | عربي',
                          style: TextStyle(
                            color: AppColors.cream,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.cream.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'lib/images/logo.png',
                                height: 110,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.menu_book_rounded,
                                  size: 80,
                                  color: AppColors.cream,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'TIME FOR BOOKS',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.cream,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(height: 28),

                              CustomTextField(
                                controller: _phoneController,
                                label: _t['phoneLabel']!,
                                icon: Icons.phone,
                                keyboardType: TextInputType.phone,
                                validator: (v) {
                                  final t = (v ?? '').trim();
                                  return RegExp(r'^\d{10}$').hasMatch(t)
                                      ? null
                                      : _t['phoneError'];
                                },
                              ),
                              const SizedBox(height: 14),

                              CustomTextField(
                                controller: _passwordController,
                                label: _t['passwordLabel']!,
                                icon: Icons.lock,
                                isPassword: true,
                                validator: (v) => (v == null || v.isEmpty)
                                    ? _t['passwordError']
                                    : null,
                              ),

                              if (_error != null) ...[
                                const SizedBox(height: 14),
                                Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFFFFB4A8),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 24),

                              SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: ElevatedButton(
                                  onPressed: _loading ? null : _submit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.gold,
                                    foregroundColor: AppColors.bgBottom,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: _loading
                                      ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: AppColors.bgBottom,
                                    ),
                                  )
                                      : Text(
                                    _t['loginBtn']!,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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