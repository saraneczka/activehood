import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/favorites_providers.dart';

/// Serduszko: dodaje obiekt do ulubionych albo go usuwa.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton(this.placeId, {super.key});

  final String placeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorite = ref.watch(isFavoriteProvider(placeId));
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: favorite ? 'Usuń z ulubionych' : 'Dodaj do ulubionych',
      isSelected: favorite,
      icon: const Icon(Icons.favorite_border),
      selectedIcon: Icon(Icons.favorite, color: scheme.error),
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        try {
          await ref.read(favoritesProvider.notifier).toggle(placeId);
        } catch (_) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text(
                'Nie udało się zapisać zmiany na koncie. Spróbuj ponownie.',
              ),
            ),
          );
        }
      },
    );
  }
}
