import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand.dart';
import '../application/favorites_providers.dart';

/// Serduszko: dodaje obiekt do ulubionych albo go usuwa.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton(this.placeId, {super.key, this.glass = false});

  final String placeId;

  /// Okrągły przycisk „szkło” (na mapie u góry karty obiektu).
  final bool glass;

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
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
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorite = ref.watch(isFavoriteProvider(placeId));
    final tooltip = favorite ? 'Usuń z ulubionych' : 'Dodaj do ulubionych';
    if (glass) {
      return GlassIconButton(
        dark: true,
        icon: favorite ? Icons.favorite : Icons.favorite_border,
        iconColor: favorite ? AppColors.accent : AppColors.text,
        tooltip: tooltip,
        onPressed: () => _toggle(context, ref),
      );
    }
    return IconButton(
      tooltip: tooltip,
      isSelected: favorite,
      icon: const Icon(Icons.favorite_border, color: AppColors.text2),
      selectedIcon: const Icon(Icons.favorite, color: AppColors.accent),
      onPressed: () => _toggle(context, ref),
    );
  }
}
