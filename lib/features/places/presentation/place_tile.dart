import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/text/plural_pl.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/place_result.dart';

/// Wiersz listy obiektów; kliknięcie otwiera ekran karty obiektu.
class PlaceTile extends StatelessWidget {
  const PlaceTile(this.place, {super.key});

  final PlaceResult place;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = place;
    final large = AppTheme.isLargeText(context);
    return ListTile(
      onTap: () => context.push(AppRoutes.place(p.placeId), extra: p),
      leading: CircleAvatar(
        backgroundColor: p.hasClasses
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest,
        foregroundColor: p.hasClasses
            ? scheme.onPrimaryContainer
            : scheme.onSurfaceVariant,
        child: Icon(
          p.hasClasses ? Icons.event_available : Icons.place_outlined,
        ),
      ),
      title: Text(
        p.name.isEmpty ? 'Obiekt sportowy' : p.name,
        style: theme.textTheme.titleMedium,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (large)
            Text([?p.fullAddress, p.distanceLabel].join(' · '))
          else if (p.fullAddress case final address?)
            Text(address),
          if (p.categories.isNotEmpty)
            Text(
              p.categories.join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          if (p.hasClasses)
            Text(
              classesCountLabel(p.classesCount),
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
              ),
            ),
        ],
      ),
      // Duży tekst: odległość jest w podtytule, tu tylko strzałka.
      trailing: large
          ? Icon(Icons.chevron_right, color: scheme.onSurfaceVariant)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(p.distanceLabel, style: theme.textTheme.labelLarge),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ),
    );
  }
}
