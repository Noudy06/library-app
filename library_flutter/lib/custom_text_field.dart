import 'package:flutter/material.dart';
import 'app_colors.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool isPassword;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _hide = true;

  static const Color _goldLight = Color(0xFFD9BE8C);
  static const Color _textMuted = Color(0xFFD6CFC2);

  OutlineInputBorder _border(Color c, {double width = 1.0}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: c, width: width),
      );

@override
Widget build(BuildContext context) {
return TextFormField(
controller: widget.controller,
keyboardType: widget.keyboardType,
obscureText: widget.isPassword && _hide,
validator: widget.validator,
cursorColor: AppColors.gold,
style: const TextStyle(color: AppColors.cream),
decoration: InputDecoration(
labelText: widget.label,
labelStyle: const TextStyle(color: Color(0xB3F8E7C9)),
floatingLabelStyle: const TextStyle(color: AppColors.gold),
errorStyle: const TextStyle(color: Color(0xFFFFB4A8)),
filled: true,
fillColor: const Color(0x33000000),
prefixIcon: Icon(widget.icon, color: AppColors.gold),
suffixIcon: widget.isPassword
? IconButton(
icon: Icon(
_hide ? Icons.visibility_off : Icons.visibility,
color: AppColors.gold,
),
onPressed: () => setState(() => _hide = !_hide),
)
: null,
border: _border(const Color(0x80F8E7C9)),
enabledBorder: _border(const Color(0x80F8E7C9)),
focusedBorder: _border(AppColors.gold),
errorBorder: _border(const Color(0xFFFFB4A8)),
focusedErrorBorder: _border(const Color(0xFFFFB4A8)),
contentPadding: const EdgeInsets.symmetric(vertical: 20),
),
);
}}