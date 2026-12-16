import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/text/plural_pl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand.dart';
import '../../favorites/application/favorites_providers.dart';
import '../../search/application/search_providers.dart';
import '../../search/presentation/widgets/category_icons.dart';
import '../domain/place_result.dart';

/// Karta obiektu na liście; kliknięcie otwiera pełną kartę obiektu.
class PlaceTile extends ConsumerWidget {
  const PlaceTile(this.place, {super.key});

  final PlaceResult place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = place;
    final large = AppTheme.isLargeText(context);
    final catalog = ref.watch(activityCatalogProvider).value ?? const [];
    final firstCategory = p.categories.isEmpty
        ? null
        : catalog.where((c) => c.name == p.categories.first).firstOrNull;
    final icon = firstCategory != null
        ? categoryIcon(firstCategory.slug)
        : Icons.place_outlined;
    final classes = p.hasClasses ? classesCountLabel(p.classesCount) : null;

    const line2 = TextStyle(fontSize: 13, color: AppColors.text2);
    const line3 = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: AppColors.text3,
    );

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                p.name.isEmpty ? 'Obiekt sportowy' : p.name,
                maxLines: large ? null : 2,
                overflow: large ? null : TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                  height: 1.25,
                ),
              ),
            ),
            if (ref.watch(isFavoriteProvider(p.placeId)))
              const Padding(
                padding: EdgeInsets.only(left: 6),
                child: Icon(
                  Icons.favorite,
                  size: 15,
                  color: AppColors.accent,
                  semanticLabel: 'w ulubionych',
                ),
              ),
          ],
        ),
        const SizedBox(height: 3),
        if (large)
          Text([?p.fullAddress, ?p.distanceLabel].join(' · '), style: line2)
        else if (p.fullAddress case final address?)
          Text(
            address,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: line2,
          ),
        if (p.categories.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            p.categories.join(' · '),
            maxLines: large ? null : 1,
            overflow: large ? null : TextOverflow.ellipsis,
            style: line3,
          ),
        ],
        if (large && classes != null) ...[
          const SizedBox(height: 8),
          _ClassesPill(classes),
        ],
      ],
    );

    return BrandCard(
      onTap: () => context.push(AppRoutes.place(p.placeId), extra: p),
      child: Row(
        children: [
          if (!large) ...[
            IconTile(icon, muted: !p.hasClasses),
            const SizedBox(width: 14),
          ],
          Expanded(child: info),
          if (large)
            const Icon(Icons.chevron_right, color: AppColors.text2)
          else if (p.distanceLabel != null || classes != null) ...[
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (p.distanceLabel case final d?)
                  Text(
                    d,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                if (classes != null) ...[
                  const SizedBox(height: 6),
                  _ClassesPill(classes),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Złota pigułka „3 zajęcia”.
class _ClassesPill extends StatelessWidget {
  const _ClassesPill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: AppColors.accent.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: AppColors.accent.withValues(alpha: 0.30)),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.accentText,
      ),
    ),
  );
}
