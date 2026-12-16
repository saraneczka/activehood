import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

import '../data/auth_repository.dart';

/// Zalogowany użytkownik albo null. Zmienia się tylko przy zmianie konta
/// (odświeżenie tokenu nie wywołuje przebudowy zależnych providerów).
final authUserProvider = StreamProvider<User?>((ref) async* {
  final repo = ref.watch(authRepositoryProvider);
  User? last = repo.currentUser;
  yield last;
  await for (final user in repo.userChanges()) {
    if (user?.id != last?.id) {
      last = user;
      yield user;
    }
  }
});
