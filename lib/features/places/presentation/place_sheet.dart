import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/text/plural_pl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/info_tag.dart';
import '../../../core/utils/external_links.dart';
import '../../favorites/presentation/favorite_button.dart';
import '../domain/place_result.dart';

/// Krótka karta obiektu po kliknięciu znacznika na mapie.
Future<void> showPlaceSheet(BuildContext context, PlaceResult place) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (_) => _PlaceSheet(place),
    );

class _PlaceSheet extends StatelessWidget {
  const _PlaceSheet(this.place);

  final PlaceResult place;

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await openExternal(uri)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Nie udało się otworzyć linku.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final web = websiteUri(place.website);
    final tel = phoneUri(place.phone);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    place.name.isEmpty ? 'Obiekt sportowy' : place.name,
                    style: AppTheme.serifStyle(26),
                  ),
                ),
                FavoriteButton(place.placeId),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [?place.fullAddress, ?place.distanceLabel].join(' · '),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (place.categories.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [for (final c in place.categories) InfoTag(c)],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  place.hasClasses ? Icons.event_available : Icons.event_busy,
                  size: 20,
                  color: place.hasClasses ? AppColors.accent : AppColors.text2,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    place.hasClasses
                        ? classesCountLabel(place.classesCount)
                        : 'Brak zajęć w aplikacji — sprawdź stronę obiektu.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    final router = GoRouter.of(context);
                    Navigator.of(context).pop();
                    router.push(AppRoutes.place(place.placeId), extra: place);
                  },
                  icon: const Icon(Icons.storefront),
                  label: const Text('Szczegóły i oferta'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () =>
                      _open(context, directionsUri(place.lat, place.lng)),
                  icon: const Icon(Icons.directions),
                  label: const Text('Trasa'),
                ),
                if (web != null)
                  OutlinedButton.icon(
                    onPressed: () => _open(context, web),
                    icon: const Icon(Icons.language),
                    label: const Text('Strona www'),
                  ),
                if (tel != null)
                  OutlinedButton.icon(
                    onPressed: () => _open(context, tel),
                    icon: const Icon(Icons.call),
                    label: const Text('Zadzwoń'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
