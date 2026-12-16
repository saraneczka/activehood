import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/user_error.dart';
import '../../../core/widgets/status_message.dart';
import '../../location/application/location_providers.dart';
import '../../location/presentation/location_bar.dart';
import '../../location/presentation/location_picker_sheet.dart';
import '../../places/application/places_providers.dart';
import '../../places/presentation/place_tile.dart';
import '../../places/presentation/places_map.dart';
import '../application/search_providers.dart';
import 'widgets/search_filters_bar.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zajęcia w okolicy'),
        actions: const [_ViewToggle(), SizedBox(width: 12)],
      ),
      body: const Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: LocationBar(),
          ),
          SearchFiltersBar(),
          Divider(height: 1),
          Expanded(child: _Results()),
        ],
      ),
    );
  }
}

class _ViewToggle extends ConsumerWidget {
  const _ViewToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(searchViewProvider);
    return SegmentedButton<SearchView>(
      showSelectedIcon: false,
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
      segments: const [
        ButtonSegment(
          value: SearchView.list,
          icon: Icon(Icons.view_list),
          tooltip: 'Lista zajęć',
        ),
        ButtonSegment(
          value: SearchView.map,
          icon: Icon(Icons.map_outlined),
          tooltip: 'Mapa obiektów',
        ),
      ],
      selected: {view},
      onSelectionChanged: (s) =>
          ref.read(searchViewProvider.notifier).set(s.first),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(locationControllerProvider);
    if (location case AsyncData(value: null)) return const _ChooseLocation();

    if (ref.watch(searchViewProvider) == SearchView.map) {
      return switch (location) {
        AsyncData(:final value?) => PlacesMap(location: value),
        AsyncError() => const _PlacesList(),
        _ => const Center(child: CircularProgressIndicator()),
      };
    }
    return const _PlacesList();
  }
}

/// Lista obiektów: te same dane i filtry co mapa. Bez filtrów — wszystkie
/// obiekty w promieniu; z filtrem aktywności — obiekty z tą kategorią lub
/// z pasującymi zajęciami (poziom i forma: tylko obiekty z zajęciami).
/// Obiekty z zajęciami na górze, dalej wg odległości.
class _PlacesList extends ConsumerWidget {
  const _PlacesList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(placesResultsProvider);
    final filters = ref.watch(searchFiltersProvider);
    final notifier = ref.read(searchFiltersProvider.notifier);
    return results.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) {
        final err = UserError.from(e);
        return StatusMessage(
          icon: err.icon,
          title: err.title,
          message: err.message,
          actions: [
            FilledButton.icon(
              onPressed: () => ref.invalidate(placesResultsProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Spróbuj ponownie'),
            ),
          ],
        );
      },
      data: (places) {
        if (places.isEmpty) {
          final wider = filters.widerRadiusKm;
          return StatusMessage(
            icon: Icons.search_off,
            title: filters.hasClassFilters
                ? 'Brak obiektów z wybranymi zajęciami'
                : 'Brak obiektów sportowych w okolicy',
            message: switch ((filters.hasClassFilters, wider)) {
              (true, _) =>
                'W promieniu ${filters.radiusKm} km nic nie pasuje. '
                    'Zmień filtry albo poszukaj dalej.',
              (false, null) =>
                'Nie mamy jeszcze obiektów w tej okolicy. '
                    'Spróbuj pobliskiej większej miejscowości.',
              (false, _) =>
                'W promieniu ${filters.radiusKm} km nie ma obiektów.',
            },
            actions: [
              if (wider != null)
                FilledButton.icon(
                  onPressed: notifier.widenRadius,
                  icon: const Icon(Icons.zoom_out_map),
                  label: Text('Szukaj do $wider km'),
                ),
              if (filters.hasClassFilters)
                OutlinedButton(
                  onPressed: notifier.clearClassFilters,
                  child: const Text('Wyczyść filtry'),
                )
              else if (wider == null)
                OutlinedButton.icon(
                  onPressed: () => showLocationPicker(context),
                  icon: const Icon(Icons.location_city_outlined),
                  label: const Text('Zmień miejscowość'),
                ),
            ],
          );
        }
        final sorted = [
          ...places.where((p) => p.hasClasses),
          ...places.where((p) => !p.hasClasses),
        ];
        return RefreshIndicator(
          onRefresh: () => ref.refresh(placesResultsProvider.future),
          child: ListView.separated(
            itemCount: sorted.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, i) => PlaceTile(sorted[i]),
          ),
        );
      },
    );
  }
}

/// Stan startowy, gdy nie ma ani zapamiętanej miejscowości, ani zgody na GPS.
class _ChooseLocation extends StatelessWidget {
  const _ChooseLocation();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.travel_explore,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('Gdzie szukać zajęć?', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Wpisz miejscowość albo pozwól aplikacji użyć Twojej lokalizacji.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => showLocationPicker(context),
              icon: const Icon(Icons.search),
              label: const Text('Wybierz miejscowość'),
            ),
          ],
        ),
      ),
    );
  }
}
