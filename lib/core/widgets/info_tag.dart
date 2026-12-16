import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Mała złota pigułka (kategoria, aktywność, poziom, forma zajęć).
class InfoTag extends StatelessWidget {
  const InfoTag(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      color: AppColors.accent.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: AppColors.accent.withValues(alpha: 0.30)),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.accentText,
      ),
    ),
  );
}
