import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppHeader extends StatelessWidget {
  final String title;
  const AppHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 12, 20, 4),
      child: Row(children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: AppColors.cream, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        Expanded(
          child: Text(title,
              style: const TextStyle(
                  color: AppColors.cream,
                  fontSize: 22,
                  fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}

class AppTabs extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onTap;

  const AppTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.bgMid,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        for (var i = 0; i < labels.length; i++) Expanded(child: _tab(i)),
      ]),
    );
  }

  Widget _tab(int i) {
    final on = i == selected;
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? AppColors.gold : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => onTap(i),
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(labels[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: on ? AppColors.bgBottom : AppColors.muted,
                      fontSize: 15,
                      fontWeight: on ? FontWeight.w600 : FontWeight.w400)),
            ),
          ),
        ),
      ),
    );
  }
}

class LanguageButton extends StatelessWidget {
  final bool isArabic;
  final VoidCallback onTap;
  const LanguageButton({super.key, required this.isArabic, required this.onTap});

  @override
  Widget build(BuildContext context) =>
      TextButton(onPressed: onTap, child: Text(isArabic ? 'EN' : 'عربي'));
}

class AuthHeader extends StatelessWidget {
  final String title;
  final bool isArabic;
  final VoidCallback onLanguage;
  final double logoHeight;

  const AuthHeader({
    super.key,
    required this.title,
    required this.isArabic,
    required this.onLanguage,
    this.logoHeight = 148,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: LanguageButton(isArabic: isArabic, onTap: onLanguage),
        ),
        const SizedBox(height: 8),
        Center(
          child: Image.asset('lib/images/logo.png',
              height: logoHeight, color: AppColors.gold),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text('TIME FOR BOOKS',
              style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 24,
                  fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 32),
        Text(title,
            style: const TextStyle(
                color: AppColors.cream,
                fontSize: 24,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 20),
      ],
    );
  }
}
