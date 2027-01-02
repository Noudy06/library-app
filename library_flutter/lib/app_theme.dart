import 'package:flutter/material.dart';
import 'app_colors.dart';

const _font = 'IBMPlexSansArabic';

final appTheme = ThemeData(
  fontFamily: _font,
  scaffoldBackgroundColor: AppColors.bgBottom,
  colorScheme: const ColorScheme.dark(
    primary: AppColors.gold,
    onPrimary: AppColors.bgBottom,
    secondary: AppColors.gold,
    onSecondary: AppColors.bgBottom,
    surface: AppColors.bgMid,
    onSurface: AppColors.cream,
    error: AppColors.danger,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.gold,
      foregroundColor: AppColors.bgBottom,
      disabledBackgroundColor: AppColors.bgMid,
      disabledForegroundColor: AppColors.muted,
      elevation: 0,
      minimumSize: const Size(64, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(
        fontFamily: _font,
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.gold,
      side: const BorderSide(color: AppColors.border),
      minimumSize: const Size(64, 44),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(
        fontFamily: _font,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.gold,
      minimumSize: const Size(48, 44),
      textStyle: const TextStyle(
        fontFamily: _font,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
);
