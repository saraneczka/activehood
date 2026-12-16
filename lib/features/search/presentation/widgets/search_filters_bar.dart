import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/text/plural_pl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/search_providers.dart';
import '../../domain/class_result.dart';
import 'activity_picker_sheet.dart';
import 'category_icons.dart';
import 'filters_sheet.dart';

class SearchFiltersBar extends ConsumerWidget {
  const SearchFiltersBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(searchFiltersProvider);
    final catalog = ref.watch(activityCatalogProvider).value ?? const [];
    final selectedCategory = catalog
        .where((c) => c.id == filters.categoryId)
        .firstOrNull;

    final activityField = _ActivityField(
      category: selectedCategory,
      typeIds: filters.activityTypeIds,
    );
    final filtersButton = _FiltersButton(count: filters.sheetFiltersCount);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            // Duży tekst: pole i przycisk jeden pod drugim, na całą szerokość.
            child: AppTheme.isLargeText(context)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      activityField,
                      const SizedBox(height: 8),
                      filtersButton,
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: activityField),
                      const SizedBox(width: 12),
                      filtersButton,
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Przycisk „Filtry” z liczbą zmienionych filtrów (poziom, forma, promień).
class _FiltersButton extends StatelessWidget {
  const _FiltersButton({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final button = count == 0
        ? OutlinedButton.icon(
            onPressed: () => showFiltersSheet(context),
            icon: const Icon(Icons.tune),
            label: const Text('Filtry'),
          )
        : FilledButton.tonalIcon(
            onPressed: () => showFiltersSheet(context),
            icon: const Icon(Icons.tune),
            label: Text('Filtry · $count'),
          );
    return Semantics(
      hint: count == 0 ? null : 'Zmienione filtry: $count',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: button,
      ),
    );
  }
}

/// Pole „Aktywność” — otwiera wyszukiwarkę kategorii i rodzajów.
class _ActivityField extends StatelessWidget {
  const _ActivityField({required this.category, required this.typeIds});

  final ActivityCategory? category;
  final Set<int> typeIds;

  /// „Wszystkie”, „Fitness”, „Zumba” albo „Fitness · 3 rodzaje”.
  String get _label {
    final c = category;
    if (c == null) return 'Wszystkie';
    if (typeIds.isEmpty) return c.name;
    if (typeIds.length == 1) {
      final t = c.types.where((t) => typeIds.contains(t.id)).firstOrNull;
      if (t != null) return t.name;
    }
    return '${c.name} · ${typesCountLabel(typeIds.length)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = category;
    return InkWell(
      onTap: () => showActivityPicker(context),
      borderRadius: BorderRadius.circular(4),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Aktywność',
          suffixIcon: Icon(Icons.search),
        ),
        child: Row(
          children: [
            if (c != null) ...[
              Icon(
                categoryIcon(c.slug),
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                _label,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
