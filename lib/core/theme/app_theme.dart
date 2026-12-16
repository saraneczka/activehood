import 'package:flutter/material.dart';

/// Wspólny motyw Material 3 (jasny i ciemny z jednego koloru bazowego).
abstract final class AppTheme {
  static const _seed = Colors.teal;

  /// Największe skalowanie tekstu, jakie aplikacja przyjmuje z ustawień.
  static const maxTextScale = 2.0;

  /// Od tej skali układy przechodzą na wersję „pionową” (np. pasek filtrów
  /// w dwóch rzędach, odległość pod adresem).
  static const largeTextScale = 1.35;

  static bool isLargeText(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(10) / 10 >= largeTextScale;

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  /// Jasna paleta niezależnie od motywu — do elementów rysowanych na
  /// kafelkach mapy, które zawsze są jasne.
  static final mapScheme = ColorScheme.fromSeed(seedColor: _seed);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 1,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }
}
