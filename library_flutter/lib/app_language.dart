class AppLanguage {
  static bool isArabic = true;

  static String get code => isArabic ? 'ar' : 'en';

  static String pick(String ar, String en) => isArabic ? ar : en;
}
