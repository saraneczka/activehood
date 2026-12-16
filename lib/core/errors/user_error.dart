import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Błąd przetłumaczony na komunikat dla użytkownika (bez treści wyjątku).
class UserError {
  const UserError({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  /// Rozpoznaje typowe błędy: brak połączenia, przekroczony czas, błąd serwera.
  /// Szczegóły trafiają tylko do logu (debugPrint).
  factory UserError.from(Object error) {
    debugPrint('Activehood error: $error');
    if (_isConnection(error)) {
      return const UserError(
        icon: Icons.wifi_off,
        title: 'Brak połączenia',
        message:
            'Nie udało się połączyć z serwerem. '
            'Sprawdź internet i spróbuj ponownie.',
      );
    }
    if (error is PostgrestException) {
      return const UserError(
        icon: Icons.cloud_off,
        title: 'Serwer nie odpowiada poprawnie',
        message: 'Spróbuj ponownie za chwilę.',
      );
    }
    return const UserError(
      icon: Icons.error_outline,
      title: 'Coś poszło nie tak',
      message: 'Spróbuj ponownie za chwilę.',
    );
  }

  /// Bez `dart:io` (aplikacja ma też wersję web): po typie i treści wyjątku.
  static bool _isConnection(Object error) {
    if (error is TimeoutException) return true;
    final text = '${error.runtimeType} $error';
    return const [
      'SocketException',
      'ClientException',
      'Failed host lookup',
      'Connection refused',
      'Connection closed',
      'Network is unreachable',
      'XMLHttpRequest error',
    ].any(text.contains);
  }
}
