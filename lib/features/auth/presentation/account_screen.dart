import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import '../../../core/errors/user_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand.dart';
import '../../favorites/application/favorites_providers.dart';
import '../application/auth_providers.dart';
import '../data/auth_repository.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authUserProvider);
    return TabPage(
      title: 'Konto',
      child: switch (user) {
        AsyncData(value: final u?) => _SignedIn(email: u.email ?? ''),
        AsyncData() || AsyncError() => const _SignInForm(),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// Komunikat błędu logowania po polsku.
String authErrorMessage(Object e) {
  if (e is AuthException) {
    final code = e.code ?? '';
    if (e.statusCode == '429' || code.contains('rate_limit')) {
      return 'Za dużo prób. Spróbuj ponownie za kilka minut.';
    }
    if (code == 'otp_expired' ||
        code.contains('invalid') ||
        e.message.toLowerCase().contains('expired')) {
      return 'Kod jest nieprawidłowy albo wygasł. Wyślij nowy.';
    }
    if (code == 'email_address_invalid' ||
        e.message.toLowerCase().contains('email')) {
      return 'Sprawdź adres e-mail.';
    }
  }
  return UserError.from(e).message;
}

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Logowanie w dwóch krokach: e-mail → 6-cyfrowy kod z wiadomości.
class _SignInForm extends ConsumerStatefulWidget {
  const _SignInForm();

  @override
  ConsumerState<_SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends ConsumerState<_SignInForm> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() async {
    if (!_emailPattern.hasMatch(_email.text.trim())) {
      setState(() => _error = 'Wpisz poprawny adres e-mail.');
      return;
    }
    await _run(() async {
      await ref.read(authRepositoryProvider).sendCode(_email.text);
      if (mounted) {
        setState(() {
          _codeSent = true;
          _code.clear();
        });
      }
    });
  }

  Future<void> _verify() async {
    if (_code.text.trim().length != 6) {
      setState(() => _error = 'Kod ma 6 cyfr.');
      return;
    }
    await _run(
      () =>
          ref.read(authRepositoryProvider).verifyCode(_email.text, _code.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        const Row(
          children: [
            IconTile(Icons.mark_email_read_outlined, size: 48),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                'Zaloguj się',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          _codeSent
              ? 'Wysłaliśmy 6-cyfrowy kod na adres ${_email.text.trim()}. '
                    'Wpisz go poniżej.'
              : 'Bez hasła: wyślemy Ci kod na e-mail. Konto zakłada się '
                    'przy pierwszym logowaniu. Dzięki niemu ulubione są '
                    'na wszystkich Twoich urządzeniach.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.text2,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 24),
        if (!_codeSent) ...[
          TextField(
            controller: _email,
            enabled: !_busy,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            autocorrect: false,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _sendCode(),
            decoration: const InputDecoration(labelText: 'Adres e-mail'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _sendCode,
            child: const Text('Wyślij kod'),
          ),
        ] else ...[
          TextField(
            controller: _code,
            enabled: !_busy,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _verify(),
            decoration: const InputDecoration(labelText: 'Kod z e-maila'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _verify,
            child: const Text('Zaloguj się'),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _busy ? null : _sendCode,
                child: const Text('Wyślij kod ponownie'),
              ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _codeSent = false;
                        _error = null;
                      }),
                child: const Text('Zmień e-mail'),
              ),
            ],
          ),
        ],
        if (_busy) ...[
          const SizedBox(height: 16),
          const LinearProgressIndicator(),
        ],
        if (_error case final error?) ...[
          const SizedBox(height: 16),
          Text(
            error,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}

class _SignedIn extends ConsumerStatefulWidget {
  const _SignedIn({required this.email});

  final String email;

  @override
  ConsumerState<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends ConsumerState<_SignedIn> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(authErrorMessage(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Wylogowanie: ulubione z konta nie zostają na telefonie.
  Future<void> _signOut() => _run(() async {
    await ref.read(favoritesProvider.notifier).forgetLocal();
    await ref.read(authRepositoryProvider).signOut();
  });

  Future<void> _deleteAccount() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Usunąć konto?'),
        content: const Text(
          'Konto i zapisane na nim ulubione zostaną trwale usunięte. '
          'Tej operacji nie można cofnąć.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Anuluj'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Usuń konto'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _run(() async {
      await ref.read(authRepositoryProvider).deleteAccount();
      await ref.read(favoritesProvider.notifier).forgetLocal();
    });
  }

  @override
  Widget build(BuildContext context) {
    const subtitle = TextStyle(fontSize: 13, color: AppColors.text2);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      children: [
        BrandCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              ListTile(
                leading: const IconTile(Icons.person_outline, size: 40),
                title: const Text('Zalogowano jako', style: subtitle),
                subtitle: Text(
                  widget.email,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              const Divider(height: 1, indent: 72),
              const ListTile(
                leading: IconTile(Icons.sync, size: 40),
                title: Text('Ulubione są zapisane na koncie'),
                subtitle: Text(
                  'Zobaczysz je po zalogowaniu na innym urządzeniu.',
                  style: subtitle,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        BrandCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              ListTile(
                enabled: !_busy,
                leading: const Icon(Icons.logout, color: AppColors.text2),
                title: const Text('Wyloguj się'),
                onTap: _signOut,
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                enabled: !_busy,
                leading: const Icon(
                  Icons.delete_outline,
                  color: AppColors.error,
                ),
                title: const Text(
                  'Usuń konto',
                  style: TextStyle(color: AppColors.error),
                ),
                onTap: _deleteAccount,
              ),
            ],
          ),
        ),
        if (_busy) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
        ],
      ],
    );
  }
}
