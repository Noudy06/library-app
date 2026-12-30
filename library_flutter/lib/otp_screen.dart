import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'custom_text_field.dart';
import 'home_screen.dart';
import 'otp_service.dart';
import 'token_storage.dart';

class OtpScreen extends StatefulWidget {
  final bool isArabic;
  final String email;

  const OtpScreen({super.key, required this.email, this.isArabic = true});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  late bool _isArabic;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _isArabic = widget.isArabic;
  }

  Map<String, String> get _t => _isArabic
      ? {
    'title': 'تأكيد البريد الإلكتروني',
    'codeLabel': 'رمز التأكيد',
    'codeError': 'الرمز مكوّن من 6 أرقام',
    'confirmBtn': 'تأكيد',
    'resend': 'لم يصلك الرمز؟ إعادة الإرسال',
    'resent': 'تم إرسال رمز جديد إلى بريدك الإلكتروني',
    'wrong_code': 'الرمز غير صحيح',
    'expired': 'انتهت صلاحية الرمز، اطلب رمزاً جديداً',
    'too_many': 'انتهت المحاولات المسموحة، اطلب رمزاً جديداً',
    'resend_limit': 'طلبت الرمز عدة مرات، حاول بعد 10 دقائق',
    'verified': 'البريد مؤكد مسبقاً، سجّل الدخول',
    'network': 'تعذر الاتصال بالخادم',
  }
      : {
    'title': 'Verify Email',
    'codeLabel': 'Verification Code',
    'codeError': 'The code is 6 digits',
    'confirmBtn': 'Confirm',
    'resend': "Didn't get the code? Resend",
    'resent': 'A new code was sent to your email',
    'wrong_code': 'Wrong code',
    'expired': 'The code has expired, request a new one',
    'too_many': 'No attempts left, request a new code',
    'resend_limit': 'Too many requests, try again in 10 minutes',
    'verified': 'Email already verified, please log in',
    'network': 'Cannot reach the server',
  };

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    final result = await OtpService.verify(
      widget.email,
      _codeController.text.trim(),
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
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t[result.error] ?? _t['network']!)),
      );
    }
  }

  Future<void> _resend() async {
    setState(() => _loading = true);
    final result = await OtpService.resend(widget.email);
    if (!mounted) return;
    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.ok
            ? _t['resent']!
            : _t[result.error] ?? _t['network']!),
      ),
    );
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
                          controller: _codeController,
                          label: _t['codeLabel']!,
                          icon: Icons.lock,
                          keyboardType: TextInputType.number,
                          validator: (v) =>
                              RegExp(r'^\d{6}$').hasMatch(v?.trim() ?? '')
                              ? null
                              : _t['codeError'],
                        ),
                        const SizedBox(height: 20),

                        // زر التأكيد (أصغر من حقول الإدخال)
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
                              _t['confirmBtn']!,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextButton(
                          onPressed: _loading ? null : _resend,
                          child: Text(
                            _t['resend']!,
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