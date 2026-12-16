import 'package:flutter/material.dart';

/// Paleta „Nocna zieleń” (kierunek A z projektu wizualnego).
abstract final class AppColors {
  /// Tło aplikacji (najciemniejsza zieleń).
  static const background = Color(0xFF00211F);
  static const card = Color(0xFF003B38);
  static const brand = Color(0xFF004643);

  /// Złoty akcent: ikony, wybrane elementy, główne przyciski.
  static const accent = Color(0xFFC9A96E);
  static const accentLight = Color(0xFFD9BE88);

  /// Tekst na złotych pigułkach.
  static const accentText = Color(0xFFE7DAC0);

  static const text = Color(0xFFF2F7F5);
  static const text2 = Color(0xFF9FB8B4);

  /// Trzecia linia na karcie (godziny, liczba zajęć).
  static const text3 = Color(0xFFCFE0DC);

  /// Jasne pole wyszukiwania i tekst na nim.
  static const field = Color(0xFFD9E5DE);
  static const onField = background;

  static const error = Color(0xFFF2A69A);

  /// Arkusze i okna dialogowe.
  static const sheet = Color(0xFF03332F);

  static const hairline = Color(0x12FFFFFF); // 7%
  static const glass = Color(0x12FFFFFF); // 7%
  static const glassBorder = Color(0x1AFFFFFF); // 10%
  static const divider = Color(0x14FFFFFF); // 8%
}

/// Gotowe tła i obramowania z projektu.
abstract final class AppDecor {
  /// Poświata u góry ekranu.
  static const screenGradient = RadialGradient(
    center: Alignment(0, -1.16),
    radius: 1.3,
    colors: [Color(0xFF0B4A45), Color(0xFF01302D), AppColors.background],
    stops: [0, 0.38, 0.7],
  );

  static const _cardShadow = [
    BoxShadow(color: Color(0x59000000), blurRadius: 30, offset: Offset(0, 14)),
    BoxShadow(color: Color(0x40000000), blurRadius: 6, offset: Offset(0, 2)),
  ];

  /// Karta obiektu / zajęć.
  static final card = BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF084944), Color(0xFF013834)],
    ),
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: AppColors.hairline),
    boxShadow: _cardShadow,
  );

  /// Kafelek z ikoną kategorii.
  static BoxDecoration iconTile({double radius = 16}) => BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment(-0.6, -1),
      end: Alignment(0.6, 1),
      colors: [Color(0xFF0F5C56), Color(0xFF002C29)],
    ),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
    boxShadow: const [
      BoxShadow(color: Color(0x4D000000), blurRadius: 10, offset: Offset(0, 4)),
    ],
  );

  /// Półprzezroczyste „szkło” (przyciski na górze ekranu).
  static BoxDecoration glass({double radius = 999, bool dark = false}) =>
      BoxDecoration(
        color: dark ? const Color(0x8C00211F) : AppColors.glass,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: dark ? const Color(0x1FFFFFFF) : AppColors.glassBorder,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      );

  /// Złoty gradient (wybrany element, główny przycisk).
  static const goldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.accentLight, AppColors.accent],
  );
}

/// Motyw aplikacji: zawsze ciemny, „Nocna zieleń”.
abstract final class AppTheme {
  /// Największe skalowanie tekstu, jakie aplikacja przyjmuje z ustawień.
  static const maxTextScale = 2.0;

  /// Od tej skali układy przechodzą na wersję „pionową” (np. pasek filtrów
  /// w dwóch rzędach, odległość pod adresem).
  static const largeTextScale = 1.35;

  static bool isLargeText(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(10) / 10 >= largeTextScale;

  static const sans = 'Inter';
  static const serif = 'Instrument Serif';

  /// Nagłówek szeryfowy (Instrument Serif ma tylko jedną grubość).
  static TextStyle serifStyle(double size) => TextStyle(
    fontFamily: serif,
    fontSize: size,
    fontWeight: FontWeight.w400,
    height: 1.1,
    letterSpacing: -0.2,
    color: AppColors.text,
  );

  /// Kolory do elementów rysowanych na kafelkach mapy.
  static const mapMarker = AppColors.brand;

  static final ThemeData dark = _build();

  static ThemeData _build() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.accent,
      onPrimary: AppColors.background,
      primaryContainer: Color(0xFF3A3220),
      onPrimaryContainer: AppColors.accentText,
      secondary: AppColors.text2,
      onSecondary: AppColors.background,
      secondaryContainer: Color(0xFF0B4A45),
      onSecondaryContainer: AppColors.text,
      tertiary: AppColors.text3,
      onTertiary: AppColors.background,
      error: AppColors.error,
      onError: AppColors.background,
      errorContainer: Color(0xFF5C2620),
      onErrorContainer: Color(0xFFFFDAD4),
      surface: AppColors.background,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.text2,
      surfaceContainerLowest: Color(0xFF001A18),
      surfaceContainerLow: Color(0xFF012B28),
      surfaceContainer: AppColors.sheet,
      surfaceContainerHigh: Color(0xFF063F3B),
      surfaceContainerHighest: Color(0xFF0B4A45),
      outline: Color(0xFF5E7A76),
      outlineVariant: Color(0x1FFFFFFF),
      inverseSurface: AppColors.field,
      onInverseSurface: AppColors.background,
      inversePrimary: AppColors.brand,
      shadow: Colors.black,
      scrim: Colors.black,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      fontFamily: sans,
    );
    final text = base.textTheme
        .apply(bodyColor: AppColors.text, displayColor: AppColors.text)
        .copyWith(
          headlineSmall: serifStyle(28),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        );

    final pill = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(999),
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 14);
    const buttonText = TextStyle(
      fontFamily: sans,
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.text,
        centerTitle: false,
        titleTextStyle: serifStyle(26),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        space: 1,
        thickness: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.text),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.accent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.background,
          disabledBackgroundColor: AppColors.glass,
          shape: pill,
          padding: buttonPadding,
          minimumSize: const Size(48, 48),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          backgroundColor: AppColors.glass,
          side: const BorderSide(color: Color(0x1FFFFFFF)),
          shape: pill,
          padding: buttonPadding,
          minimumSize: const Size(48, 48),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          shape: pill,
          textStyle: buttonText,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.text),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0x0AFFFFFF),
        selectedColor: AppColors.accent,
        disabledColor: AppColors.glass,
        checkmarkColor: AppColors.background,
        side: const BorderSide(color: Color(0x1FFFFFFF)),
        shape: pill,
        labelStyle: const TextStyle(
          fontFamily: sans,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.text,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: sans,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.background,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        showCheckmark: false,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.accent
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(AppColors.background),
        side: const BorderSide(color: AppColors.text2, width: 1.5),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.accent,
        textColor: AppColors.text,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.glass,
        isDense: true,
        labelStyle: const TextStyle(color: AppColors.text2),
        hintStyle: const TextStyle(color: AppColors.text2),
        prefixIconColor: AppColors.text2,
        suffixIconColor: AppColors.text2,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.sheet,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: Color(0x40FFFFFF),
        modalBarrierColor: Color(0x99000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.sheet,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: serifStyle(26),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.field,
        contentTextStyle: const TextStyle(
          fontFamily: sans,
          color: AppColors.background,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.hairline),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF001A18),
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.accent.withValues(alpha: 0.16),
        indicatorShape: pill,
        height: 68,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? AppColors.accent
                : AppColors.text2,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontFamily: sans,
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: s.contains(WidgetState.selected)
                ? AppColors.accent
                : AppColors.text2,
          ),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.accent,
        selectionColor: AppColors.accent.withValues(alpha: 0.35),
        selectionHandleColor: AppColors.accent,
      ),
    );
  }
}
