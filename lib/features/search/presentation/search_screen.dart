import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/user_error.dart';
import '../../../core/text/plural_pl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/status_message.dart';
import '../../location/application/location_providers.dart';
import '../../location/presentation/location_bar.dart';
import '../../location/presentation/location_picker_sheet.dart';
import '../../places/application/places_providers.dart';
import '../../places/presentation/place_tile.dart';
import '../../places/presentation/places_map.dart';
import '../application/search_providers.dart';
import 'widgets/search_filters_bar.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: BrandBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: LocationBar(),
                      ),
                    ),
                    SizedBox(width: 12),
                    _ViewToggle(),
                    SizedBox(width: 10),
                    FiltersButton(),
                  ],
                ),
              ),
              _Heading(),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: ActivitySearchField(),
              ),
              SizedBox(height: 8),
              Expanded(child: _Results()),
            ],
          ),
        ),
      ),
    );
  }
}

/// „Znajdź swoje zajęcia” — przy dużym tekście pomijany, żeby zostało
/// miejsce na wyniki.
class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) {
    if (AppTheme.isLargeText(context)) return const SizedBox(height: 16);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Semantics(
        header: true,
        child: Text('Znajdź swoje zajęcia', style: AppTheme.serifStyle(28)),
      ),
    );
  }
}

/// Przełącznik lista ↔ mapa (ikona pokazuje widok, na który się przejdzie).
class _ViewToggle extends ConsumerWidget {
  const _ViewToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(searchViewProvider);
    final toMap = view == SearchView.list;
    return GlassIconButton(
      icon: toMap ? Icons.map_outlined : Icons.view_agenda_outlined,
      tooltip: toMap ? 'Pokaż mapę' : 'Pokaż listę',
      onPressed: () => ref
          .read(searchViewProvider.notifier)
          .set(toMap ? SearchView.map : SearchView.list),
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
        AsyncData(:final value?) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: PlacesMap(location: value),
          ),
        ),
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
        final n = sorted.length;
        return RefreshIndicator(
          onRefresh: () => ref.refresh(placesResultsProvider.future),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            itemCount: n + 1,
            separatorBuilder: (_, i) => SizedBox(height: i == 0 ? 0 : 12),
            itemBuilder: (_, i) => i == 0
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
                    child: SectionHeader(
                      '$n ${pluralPl(n, 'obiekt', 'obiekty', 'obiektów')}'
                      ' w pobliżu',
                      trailing: 'do ${filters.radiusKm} km',
                    ),
                  )
                : PlaceTile(sorted[i - 1]),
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
            const IconTile(Icons.travel_explore, size: 64),
            const SizedBox(height: 20),
            Text(
              'Gdzie szukać zajęć?',
              textAlign: TextAlign.center,
              style: AppTheme.serifStyle(26),
            ),
            const SizedBox(height: 8),
            Text(
              'Wpisz miejscowość albo pozwól aplikacji użyć Twojej lokalizacji.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.text2,
              ),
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
