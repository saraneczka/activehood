import 'package:flutter/material.dart';

import '../../../core/text/plural_pl.dart';
import '../domain/place_result.dart';
import 'place_sheet.dart';

/// Wiersz listy obiektów; kliknięcie otwiera kartę obiektu.
class PlaceTile extends StatelessWidget {
  const PlaceTile(this.place, {super.key});

  final PlaceResult place;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = place;
    return ListTile(
      onTap: () => showPlaceSheet(context, p),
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
          if (p.fullAddress case final address?) Text(address),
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
      trailing: Text(p.distanceLabel, style: theme.textTheme.labelLarge),
    );
  }
}
