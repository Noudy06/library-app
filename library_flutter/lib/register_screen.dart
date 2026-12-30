import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'custom_text_field.dart';
import 'otp_screen.dart';
import 'auth_service.dart';

class RegisterScreen extends StatefulWidget {
  final bool isArabic;

  const RegisterScreen({super.key, this.isArabic = true});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  late bool _isArabic;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _isArabic = widget.isArabic;
  }

  Map<String, String> get _t => _isArabic
      ? {
    'title': 'إنشاء حساب جديد',
    'nameLabel': 'الاسم',
    'nameError': 'الرجاء إدخال الاسم',
    'emailLabel': 'البريد الإلكتروني',
    'emailError': 'الرجاء إدخال بريد إلكتروني صحيح',
    'phoneLabel': 'رقم الهاتف',
    'phoneError': 'رقم الموبايل غير صحيح',
    'passwordLabel': 'كلمة السر',
    'passwordError': '8 أحرف على الأقل: حرف كبير وصغير ورقم ورمز',
    'confirmLabel': 'تأكيد كلمة السر',
    'confirmError': 'كلمتا السر غير متطابقتين',
    'submitBtn': 'إنشاء حساب',
    'hasAccount': 'لديك حساب؟ سجّلي الدخول',
    'phone_exists': 'رقم الهاتف مسجل مسبقاً',
    'email_exists': 'البريد الإلكتروني مسجل مسبقاً',
    'network': 'تعذر الاتصال بالخادم',
  }
      : {
    'title': 'Sign Up',
    'nameLabel': 'Name',
    'nameError': 'Please enter your name',
    'emailLabel': 'Email',
    'emailError': 'Please enter a valid email',
    'phoneLabel': 'Phone Number',
    'phoneError': 'Invalid phone number',
    'passwordLabel': 'Password',
    'passwordError': '8+ characters: upper, lower, number, symbol',
    'confirmLabel': 'Confirm Password',
    'confirmError': 'Passwords do not match',
    'submitBtn': 'Sign Up',
    'hasAccount': 'Already have an account? Log In',
    'phone_exists': 'Phone number already registered',
    'email_exists': 'Email already registered',
    'network': 'Cannot reach the server',
  };

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String value) {
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailRegex.hasMatch(value);
  }

  bool _isStrongPassword(String v) =>
      v.length >= 8 &&
      v.contains(RegExp(r'[a-z]')) &&
      v.contains(RegExp(r'[A-Z]')) &&
      v.contains(RegExp(r'\d')) &&
      v.contains(RegExp(r'[^A-Za-z0-9]'));

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    final result = await AuthService.register(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _phoneController.text.trim(),
      _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (result.ok) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtpScreen(
            email: _emailController.text.trim(),
            isArabic: _isArabic,
          ),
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
                          controller: _nameController,
                          label: _t['nameLabel']!,
                          icon: Icons.person,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? _t['nameError']
                              : null,
                        ),
                        const SizedBox(height: 14),

                        CustomTextField(
                          controller: _emailController,
                          label: _t['emailLabel']!,
                          icon: Icons.email,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            final email = v?.trim() ?? '';
                            if (email.isEmpty || !_isValidEmail(email)) {
                              return _t['emailError'];
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        CustomTextField(
                          controller: _phoneController,
                          label: _t['phoneLabel']!,
                          icon: Icons.phone,
                          keyboardType: TextInputType.phone,
                          validator: (v) =>
                              RegExp(r'^\d{10}$').hasMatch(v?.trim() ?? '')
                              ? null
                              : _t['phoneError'],
                        ),
                        const SizedBox(height: 14),

                        CustomTextField(
                          controller: _passwordController,
                          label: _t['passwordLabel']!,
                          icon: Icons.lock,
                          isPassword: true,
                          validator: (v) => _isStrongPassword(v ?? '')
                              ? null
                              : _t['passwordError'],
                        ),
                        const SizedBox(height: 14),

                        CustomTextField(
                          controller: _confirmController,
                          label: _t['confirmLabel']!,
                          icon: Icons.lock_outline,
                          isPassword: true,
                          validator: (v) => v != _passwordController.text
                              ? _t['confirmError']
                              : null,
                        ),
                        const SizedBox(height: 28),

                        // زر التسجيل (أصغر من حقول الإدخال)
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
                              _t['submitBtn']!,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            _t['hasAccount']!,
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