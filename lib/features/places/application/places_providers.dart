import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../location/application/location_providers.dart';
import '../../search/application/search_providers.dart';
import '../data/places_repository.dart';
import '../domain/place_details.dart';
import '../domain/place_result.dart';

/// Obiekty na listę i mapę (te same filtry i lokalizacja).
final placesResultsProvider = FutureProvider<List<PlaceResult>>((ref) async {
  final filters = ref.watch(searchFiltersProvider);
  final location = await ref.watch(locationControllerProvider.future);
  if (location == null) return const [];
  final places = await ref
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
  // Wybrane konkretne rodzaje: tylko obiekty z pasującymi zajęciami
  // (bez obiektów, które mają jedynie kategorię, a zajęć nie podały).
  return filters.activityTypeIds.isEmpty
      ? places
      : places.where((p) => p.hasClasses).toList();
});

/// Karta obiektu (dane + pełna oferta zajęć).
final placeDetailsProvider = FutureProvider.family<PlaceDetails?, String>(
  (ref, placeId) => ref.watch(placesRepositoryProvider).details(placeId),
);
