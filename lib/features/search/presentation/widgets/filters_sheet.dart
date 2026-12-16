import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../application/search_providers.dart';
import '../../domain/class_result.dart';

/// Arkusz „Filtry”: poziom, forma zajęć i odległość. Zmiany są robocze
/// do „Pokaż wyniki” — wtedy idzie jedno zapytanie zamiast kilku.
Future<void> showFiltersSheet(BuildContext context) => showModalBottomSheet(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => const FiltersSheet(),
);

class FiltersSheet extends ConsumerStatefulWidget {
  const FiltersSheet({super.key});

  @override
  ConsumerState<FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends ConsumerState<FiltersSheet> {
  late String? _level;
  late String? _format;
  late int _radiusKm;

  @override
  void initState() {
    super.initState();
    final f = ref.read(searchFiltersProvider);
    _level = f.level;
    _format = f.format;
    _radiusKm = f.radiusKm;
  }

  bool get _isDefault =>
      _level == null &&
      _format == null &&
      _radiusKm == SearchFilters.defaultRadiusKm;

  void _clear() => setState(() {
    _level = null;
    _format = null;
    _radiusKm = SearchFilters.defaultRadiusKm;
  });

  void _apply() {
    ref
        .read(searchFiltersProvider.notifier)
        .applySheet(level: _level, format: _format, radiusKm: _radiusKm);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Filtry', style: AppTheme.serifStyle(28))),
                TextButton(
                  onPressed: _isDefault ? null : _clear,
                  child: const Text('Wyczyść'),
                ),
              ],
            ),
            _Section(
              title: 'Odległość',
              child: _Choices<int>(
                options: [
                  for (final km in SearchFilters.radiusOptionsKm)
                    (km, 'do $km km'),
                ],
                selected: _radiusKm,
                onSelected: (km) => setState(() => _radiusKm = km),
              ),
            ),
            _Section(
              title: 'Poziom',
              child: _Choices<String?>(
                options: [
                  (null, 'Dowolny'),
                  for (final e in levelLabels.entries) (e.key, e.value),
                ],
                selected: _level,
                onSelected: (v) => setState(() => _level = v),
              ),
            ),
            _Section(
              title: 'Forma zajęć',
              child: _Choices<String?>(
                options: [
                  (null, 'Dowolna'),
                  for (final e in formatLabels.entries) (e.key, e.value),
                ],
                selected: _format,
                onSelected: (v) => setState(() => _format = v),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _apply,
                child: const Text('Pokaż wyniki'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            color: AppColors.text2,
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );
}

/// Jednokrotny wybór jako rząd pigułek (zawija się do kolejnych linii).
class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (value, label) in options)
        ChoiceChip(
          label: Text(label),
          selected: value == selected,
          onSelected: (_) => onSelected(value),
        ),
    ],
  );
}
