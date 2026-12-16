import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../location/application/location_providers.dart';
import '../../search/application/search_providers.dart';
import '../data/places_repository.dart';
import '../domain/place_details.dart';
import '../domain/place_result.dart';

/// Obiekty na mapę — te same filtry i lokalizacja co lista zajęć.
final placesResultsProvider = FutureProvider<List<PlaceResult>>((ref) async {
  final filters = ref.watch(searchFiltersProvider);
  final location = await ref.watch(locationControllerProvider.future);
  if (location == null) return const [];
  return ref
      .watch(placesRepositoryProvider)
      .searchNearby(
        lat: location.lat,
        lng: location.lng,
        radiusM: filters.radiusKm * 1000,
        categoryId: filters.categoryId,
        activityTypeIds: filters.activityTypeIds,
        level: filters.level,
        format: filters.format,
      );
});

/// Karta obiektu (dane + pełna oferta zajęć).
final placeDetailsProvider = FutureProvider.family<PlaceDetails?, String>(
  (ref, placeId) => ref.watch(placesRepositoryProvider).details(placeId),
);
