import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/text/plural_pl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brand.dart';
import '../../application/search_providers.dart';
import '../../domain/class_result.dart';
import 'activity_picker_sheet.dart';
import 'category_icons.dart';
import 'filters_sheet.dart';

/// Okrągły przycisk „Filtry” (odległość, poziom, forma) z liczbą zmian.
class FiltersButton extends ConsumerWidget {
  const FiltersButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(
      searchFiltersProvider.select((f) => f.sheetFiltersCount),
    );
    return GlassIconButton(
      icon: Icons.tune,
      tooltip: count == 0 ? 'Filtry' : 'Filtry · $count',
      badge: count,
      onPressed: () => showFiltersSheet(context),
    );
  }
}

/// Jasne pole „Aktywność” — otwiera wyszukiwarkę kategorii i rodzajów.
class ActivitySearchField extends ConsumerWidget {
  const ActivitySearchField({super.key});

  static const placeholder = 'Szukaj aktywności';

  /// `null` (nic nie wybrano), „Fitness”, „Zumba” albo „Fitness · 3 rodzaje”.
  static String? label(ActivityCategory? c, Set<int> typeIds) {
    if (c == null) return null;
    if (typeIds.isEmpty) return c.name;
    if (typeIds.length == 1) {
      final t = c.types.where((t) => typeIds.contains(t.id)).firstOrNull;
      if (t != null) return t.name;
    }
    return '${c.name} · ${typesCountLabel(typeIds.length)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(searchFiltersProvider);
    final catalog = ref.watch(activityCatalogProvider).value ?? const [];
    final category = catalog
        .where((c) => c.id == filters.categoryId)
        .firstOrNull;
    final text = label(category, filters.activityTypeIds);

    return Semantics(
      button: true,
      label: 'Aktywność',
      value: text ?? 'wszystkie',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          color: AppColors.field,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x61000000),
              blurRadius: 28,
              offset: Offset(0, 12),
            ),
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const ValueKey('activity-field'),
            onTap: () => showActivityPicker(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    category == null
                        ? Icons.search
                        : categoryIcon(category.slug),
                    size: 21,
                    color: AppColors.onField,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text ?? placeholder,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: text == null
                            ? FontWeight.w500
                            : FontWeight.w600,
                        color: text == null
                            ? AppColors.onField.withValues(alpha: 0.55)
                            : AppColors.onField,
                      ),
                    ),
                  ),
                  if (text != null)
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 20,
                      color: AppColors.onField,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
