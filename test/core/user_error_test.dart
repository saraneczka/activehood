import 'dart:async';

import 'package:activehood/core/errors/user_error.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('brak połączenia rozpoznany po treści i po timeoucie', () {
    expect(
      UserError.from(Exception('Failed host lookup: x.supabase.co')).title,
      'Brak połączenia',
    );
    expect(UserError.from(TimeoutException('t')).title, 'Brak połączenia');
  });

  test('błąd serwera i nieznany błąd', () {
    expect(
      UserError.from(const PostgrestException(message: 'boom')).title,
      'Serwer nie odpowiada poprawnie',
    );
    expect(UserError.from(StateError('x')).title, 'Coś poszło nie tak');
  });
}
