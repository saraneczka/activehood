import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class ActivehoodApp extends StatelessWidget {
  const ActivehoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Activehood',
      debugShowCheckedModeBanner: false,
      // Zawsze ciemny motyw „Nocna zieleń”, niezależnie od ustawień iOS.
      theme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: appRouter,
      // Wbudowane teksty Fluttera (menu kopiuj/wklej, podpowiedzi,
      // VoiceOver) po polsku.
      locale: const Locale('pl'),
      supportedLocales: const [Locale('pl')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // Duży tekst z ustawień iOS — do 2×; większy rozsypuje układ
      // (rozmiary dostępności sięgają ok. 3×).
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: AppTheme.maxTextScale,
          child: child!,
        ),
      ),
    );
  }
}
