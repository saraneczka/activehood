import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    return results.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Nie udało się pobrać obiektów.\n$e',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.invalidate(placesResultsProvider),
                child: const Text('Spróbuj ponownie'),
              ),
            ],
          ),
        ),
      ),
      data: (places) {
        if (places.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                filters.hasClassFilters
                    ? 'Brak obiektów z tą aktywnością w promieniu.\n'
                          'Zmień filtry albo zwiększ promień.'
                    : 'Brak obiektów sportowych w promieniu.\n'
                          'Spróbuj zwiększyć promień.',
                textAlign: TextAlign.center,
              ),
            ),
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
