import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Tło ekranu z zieloną poświatą u góry.
class BrandBackground extends StatelessWidget {
  const BrandBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.background,
      gradient: AppDecor.screenGradient,
    ),
    child: child,
  );
}

/// Okrągły półprzezroczysty przycisk z ikoną (44 pt — minimum dotyku na iOS).
/// [badge] — mała złota liczba w rogu (np. liczba zmienionych filtrów).
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge,
    this.dark = false,
    this.iconColor = AppColors.text,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final int? badge;

  /// Ciemniejsze szkło — na mapie lub zdjęciu.
  final bool dark;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final b = badge;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: 44,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: AppDecor.glass(dark: dark),
                  child: Material(
                    type: MaterialType.transparency,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onPressed,
                      child: Icon(icon, size: 21, color: iconColor),
                    ),
                  ),
                ),
              ),
              if (b != null && b > 0)
                Positioned(
                  top: -3,
                  right: -3,
                  child: IgnorePointer(
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 18),
                      height: 18,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: AppDecor.goldGradient,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: AppColors.background,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        '$b',
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.background,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Zaokrąglony kafelek ze złotą ikoną (kategoria, rodzaj zajęć).
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.size = 52, this.muted = false});

  final IconData icon;
  final double size;

  /// Przygaszona ikona (np. obiekt bez zajęć).
  final bool muted;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: AppDecor.iconTile(radius: size * 0.31),
    child: Icon(
      icon,
      size: size * 0.5,
      color: muted ? AppColors.text2 : AppColors.accent,
    ),
  );
}

/// Karta z gradientem i cieniem; [onTap] — cała karta klikalna.
class BrandCard extends StatelessWidget {
  const BrandCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: AppDecor.card,
    child: Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

/// Nagłówek sekcji: szeryfowy tytuł i opcjonalny dopisek po prawej.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing, this.size = 21});

  final String title;
  final String? trailing;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: AppTheme.serifStyle(size)),
        ),
      ),
      if (trailing case final t?)
        Text(
          t,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.text2,
          ),
        ),
    ],
  );
}

/// Ekran zakładki: tło z poświatą, duży szeryfowy tytuł i treść pod nim.
class TabPage extends StatelessWidget {
  const TabPage({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BrandBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Semantics(
                header: true,
                child: Text(title, style: AppTheme.serifStyle(34)),
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    ),
  );
}
