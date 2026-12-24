import 'package:flutter/material.dart';
import '../app_colors.dart';

InputDecoration adminInputDecoration({
  required String label,
  required IconData icon,
}) {
  OutlineInputBorder border(Color c, [double w = 1.1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(20),
    borderSide: BorderSide(color: c, width: w),
  );
  const errorColor = Color(0xFFFFB4A8);

  return InputDecoration(
    labelText: label,
    labelStyle: TextStyle(color: AppColors.cream.withValues(alpha: 0.7)),
    floatingLabelStyle: const TextStyle(color: AppColors.gold),
    errorStyle: const TextStyle(color: errorColor),
    filled: true,
    fillColor: Colors.black.withValues(alpha: 0.2),
    prefixIcon: Icon(icon, color: AppColors.gold),
    border: border(AppColors.cream.withValues(alpha: 0.5)),
    enabledBorder: border(AppColors.cream.withValues(alpha: 0.5)),
    focusedBorder: border(AppColors.gold, 1.6),
    errorBorder: border(errorColor),
    focusedErrorBorder: border(errorColor, 1.6),
    contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
  );
}