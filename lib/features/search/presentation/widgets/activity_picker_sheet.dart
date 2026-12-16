import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/text/plural_pl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brand.dart';
import '../../application/search_providers.dart';
import '../../domain/class_result.dart';
import 'category_icons.dart';

Future<void> showActivityPicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const FractionallySizedBox(
      heightFactor: 0.9,
      child: ActivityPickerSheet(),
    ),
  );
}

/// Wyszukiwarka aktywności.
///
/// Bez frazy: lista kategorii; kategoria z rodzajami rozwija się w miejscu
/// i pokazuje wszystkie rodzaje do zaznaczenia (kilka naraz). Kategoria bez
/// rodzajów i „Wszystkie aktywności” wybierają od razu.
/// Z frazą: pasujące kategorie i rodzaje (rodzaje też do zaznaczenia).
/// Rodzaje zaznacza się w obrębie jednej kategorii — zaznaczenie rodzaju
/// z innej kategorii zaczyna wybór od nowa. Wybór obowiązuje po „Pokaż wyniki”.
class ActivityPickerSheet extends ConsumerStatefulWidget {
  const ActivityPickerSheet({super.key});

  @override
  ConsumerState<ActivityPickerSheet> createState() =>
      _ActivityPickerSheetState();
}

class _ActivityPickerSheetState extends ConsumerState<ActivityPickerSheet> {
  final _query = TextEditingController();

  /// Roboczy wybór (do „Pokaż wyniki”).
  int? _categoryId;
  Set<int> _typeIds = {};

  /// Rozwinięta kategoria (najwyżej jedna).
  int? _expandedId;

  @override
  void initState() {
    super.initState();
    final f = ref.read(searchFiltersProvider);
    _categoryId = f.categoryId;
    _typeIds = {...f.activityTypeIds};
    _expandedId = f.categoryId;
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _apply() {
    ref
        .read(searchFiltersProvider.notifier)
        .selectActivity(categoryId: _categoryId, activityTypeIds: _typeIds);
    Navigator.of(context).pop();
  }

  /// Kliknięcie kategorii: z rodzajami — rozwija/zwija i ustawia ją jako
  /// wybraną; bez rodzajów — wybiera od razu.
  void _tapCategory(ActivityCategory c) {
    if (c.types.isEmpty) {
      setState(() {
        _categoryId = c.id;
        _typeIds = {};
      });
      _apply();
      return;
    }
    setState(() {
      if (_categoryId != c.id) {
        _categoryId = c.id;
        _typeIds = {};
      }
      _expandedId = _expandedId == c.id ? null : c.id;
    });
  }

  void _toggleType(ActivityCategory c, ActivityType t) => setState(() {
    if (_categoryId != c.id) {
      _categoryId = c.id;
      _typeIds = {};
    }
    if (!_typeIds.remove(t.id)) _typeIds.add(t.id);
  });

  void _wholeCategory(ActivityCategory c) => setState(() {
    _categoryId = c.id;
    _typeIds = {};
  });

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(activityCatalogProvider);
    final hasQuery = _query.text.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text('Jaka aktywność?', style: AppTheme.serifStyle(28)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _query,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Szukaj, np. joga, salsa, boks',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: hasQuery
                  ? IconButton(
                      tooltip: 'Wyczyść',
                      icon: const Icon(Icons.close),
                      onPressed: _query.clear,
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: catalog.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                const SizedBox.shrink(), // provider zwraca [] przy błędzie
            data: (all) => _list(all, hasQuery),
          ),
        ),
        _ApplyBar(
          label: _applyLabel(catalog.value ?? const []),
          onApply: _apply,
        ),
      ],
    );
  }

  Widget _list(List<ActivityCategory> all, bool hasQuery) {
    final r = searchActivities(all, _query.text);
    if (r.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Nie znaleziono takiej aktywności.\n'
          'Spróbuj innej nazwy albo wybierz kategorię.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (!hasQuery)
          ListTile(
            leading: const IconTile(Icons.apps, size: 40),
            title: const Text('Wszystkie aktywności'),
            selected: _categoryId == null,
            onTap: () {
              setState(() {
                _categoryId = null;
                _typeIds = {};
              });
              _apply();
            },
          ),
        if (hasQuery && r.categories.isNotEmpty)
          const _SectionHeader('Kategorie'),
        for (final c in r.categories) ...[
          _CategoryTile(
            category: c,
            selected: _categoryId == c.id,
            selectedCount: _categoryId == c.id ? _typeIds.length : 0,
            expanded: _expandedId == c.id && c.types.isNotEmpty,
            onTap: () => _tapCategory(c),
          ),
          if (_expandedId == c.id && c.types.isNotEmpty) ...[
            _TypeCheckbox(
              label: 'Wszystkie: ${c.name.toLowerCase()}',
              value: _categoryId == c.id && _typeIds.isEmpty,
              onChanged: () => _wholeCategory(c),
            ),
            for (final t in c.types)
              _TypeCheckbox(
                label: t.name,
                value: _categoryId == c.id && _typeIds.contains(t.id),
                onChanged: () => _toggleType(c, t),
              ),
            const Divider(height: 1),
          ],
        ],
        if (r.types.isNotEmpty) const _SectionHeader('Rodzaje zajęć'),
        for (final (c, t) in r.types)
          _TypeCheckbox(
            label: t.name,
            subtitle: c.name,
            icon: categoryIcon(c.slug),
            value: _categoryId == c.id && _typeIds.contains(t.id),
            onChanged: () => _toggleType(c, t),
          ),
      ],
    );
  }

  /// Opis wyboru na przycisku, np. „Fitness · 3 rodzaje”.
  String _applyLabel(List<ActivityCategory> all) {
    final c = all.where((c) => c.id == _categoryId).firstOrNull;
    if (c == null) return 'Pokaż wyniki: wszystkie aktywności';
    if (_typeIds.isEmpty) return 'Pokaż wyniki: ${c.name}';
    if (_typeIds.length == 1) {
      final t = c.types.where((t) => _typeIds.contains(t.id)).firstOrNull;
      if (t != null) return 'Pokaż wyniki: ${t.name}';
    }
    return 'Pokaż wyniki: ${c.name} · ${typesCountLabel(_typeIds.length)}';
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.selected,
    required this.selectedCount,
    required this.expanded,
    required this.onTap,
  });

  final ActivityCategory category;
  final bool selected;
  final int selectedCount;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = category;
    final n = c.types.length;
    return ListTile(
      leading: IconTile(categoryIcon(c.slug), size: 40),
      title: Text(c.name),
      subtitle: n == 0
          ? null
          : Text(
              selectedCount > 0
                  ? 'Wybrano $selectedCount z $n'
                  : typesCountLabel(n),
            ),
      selected: selected,
      trailing: n == 0
          ? null
          : AnimatedRotation(
              turns: expanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(Icons.expand_more),
            ),
      onTap: onTap,
    );
  }
}

/// Rodzaj do zaznaczenia (wcięty pod kategorią albo w wynikach wyszukiwania).
class _TypeCheckbox extends StatelessWidget {
  const _TypeCheckbox({
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
  });

  final String label;
  final bool value;
  final VoidCallback onChanged;
  final String? subtitle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    value: value,
    onChanged: (_) => onChanged(),
    controlAffinity: ListTileControlAffinity.leading,
    contentPadding: EdgeInsets.only(left: icon == null ? 68 : 16, right: 16),
    dense: subtitle == null,
    title: Text(label),
    subtitle: subtitle == null ? null : Text(subtitle!),
    secondary: icon == null ? null : Icon(icon),
  );
}

class _ApplyBar extends StatelessWidget {
  const _ApplyBar({required this.label, required this.onApply});

  final String label;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: FilledButton(
        onPressed: onApply,
        child: Text(label, overflow: TextOverflow.ellipsis),
      ),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
