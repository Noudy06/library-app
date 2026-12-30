import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'custom_text_field.dart';
import 'home_screen.dart';
import 'otp_screen.dart';
import 'register_screen.dart';
import 'auth_service.dart';
import 'token_storage.dart';

class LoginScreen extends StatefulWidget {
  final bool isArabic;

  const LoginScreen({super.key, this.isArabic = true});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  late bool _isArabic;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _isArabic = widget.isArabic;
  }

  Map<String, String> get _t => _isArabic
      ? {
    'title': 'تسجيل الدخول',
    'phoneLabel': 'رقم الهاتف',
    'phoneError': 'رقم الموبايل غير صحيح',
    'passwordLabel': 'كلمة السر',
    'passwordError': 'الرجاء إدخال كلمة السر',
    'loginBtn': 'تسجيل الدخول',
    'noAccount': 'ليس لديك حساب؟ إنشاء حساب جديد',
    'invalid_credentials': 'رقم الهاتف أو كلمة السر غير صحيحة',
    'not_borrower': 'هذا الحساب لصاحب المكتبة، استخدم لوحة التحكم',
    'network': 'تعذر الاتصال بالخادم',
  }
      : {
    'title': 'Log In',
    'phoneLabel': 'Phone Number',
    'phoneError': 'Invalid phone number',
    'passwordLabel': 'Password',
    'passwordError': 'Please enter your password',
    'loginBtn': 'Log In',
    'noAccount': "Don't have an account? Sign Up",
    'invalid_credentials': 'Wrong phone or password',
    'not_borrower': 'This is a librarian account, use the dashboard',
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

    setState(() => _loading = true);
    final result = await AuthService.login(
      _phoneController.text.trim(),
      _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (result.ok) {
      await TokenStorage.save(result.token!, result.name ?? '');
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(isArabic: _isArabic)),
            (_) => false,
      );
    } else if (result.error == 'not_verified') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              OtpScreen(email: result.email!, isArabic: _isArabic),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t[result.error] ?? _t['network']!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.bgBottom,
        body: AppBackground(
          child: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // شريط علوي: تبديل اللغة فقط
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Material(
                              color: AppColors.chip,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () =>
                                    setState(() => _isArabic = !_isArabic),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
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
                          ],
                        ),
                        const SizedBox(height: 6),

                        // اللوغو
                        Image.asset(
                          'lib/images/logo.png',
                          height: 120,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.menu_book_rounded,
                            size: 80,
                            color: AppColors.cream,
                          ),
                        ),
                        const SizedBox(height: 10),

                        const Text(
                          'TIME FOR BOOKS',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.cream,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 10),

                        Text(
                          _t['title']!,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.gold,
                          ),
                        ),
                        const SizedBox(height: 20),

                        CustomTextField(
                          controller: _phoneController,
                          label: _t['phoneLabel']!,
                          icon: Icons.phone,
                          keyboardType: TextInputType.phone,
                          validator: (v) => (v == null || v.trim().length < 10)
                              ? _t['phoneError']
                              : null,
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
                        const SizedBox(height: 20),

                        // زر الدخول (أصغر من حقول الإدخال)
                        SizedBox(
                          width: 220,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: AppColors.bgBottom,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _loading
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                                : Text(
                              _t['loginBtn']!,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    RegisterScreen(isArabic: _isArabic),
                              ),
                            );
                          },
                          child: Text(
                            _t['noAccount']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.cream,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}