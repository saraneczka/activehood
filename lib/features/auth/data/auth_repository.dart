import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_provider.dart';

/// Logowanie e-mailem z jednorazowym kodem (bez haseł).
///
/// Supabase wysyła kod z szablonu „Magic Link” — szablon musi zawierać
/// `{{ .Token }}` (Authentication → Email Templates w panelu Supabase).
class AuthRepository {
  AuthRepository(this._db);

  final SupabaseClient _db;

  User? get currentUser => _db.auth.currentUser;

  /// Zmiany zalogowanego użytkownika (logowanie, wylogowanie, usunięcie).
  Stream<User?> userChanges() =>
      _db.auth.onAuthStateChange.map((s) => s.session?.user);

  /// Wysyła 6-cyfrowy kod; konto zakłada się przy pierwszym logowaniu.
  Future<void> sendCode(String email) =>
      _db.auth.signInWithOtp(email: email.trim(), shouldCreateUser: true);

  Future<void> verifyCode(String email, String code) => _db.auth.verifyOTP(
    email: email.trim(),
    token: code.trim(),
    type: OtpType.email,
  );

  Future<void> signOut() => _db.auth.signOut();

  /// Usuwa konto (z ulubionymi) po stronie serwera i wylogowuje.
  Future<void> deleteAccount() async {
    await _db.rpc('delete_my_account');
    await _db.auth.signOut(scope: SignOutScope.local);
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseClientProvider)),
);
