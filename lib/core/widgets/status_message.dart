import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'brand.dart';

/// Wyśrodkowany komunikat na pustym ekranie: ikona, tytuł, opis i akcje
/// (np. brak wyników, błąd pobierania).
class StatusMessage extends StatelessWidget {
  const StatusMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actions = const [],
  });

  final IconData icon;
  final String title;
  final String? message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTile(icon, size: 64),
            const SizedBox(height: 20),
            Text(
              title,
              style: AppTheme.serifStyle(24),
              textAlign: TextAlign.center,
            ),
            if (message case final m?) ...[
              const SizedBox(height: 8),
              Text(
                m,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
