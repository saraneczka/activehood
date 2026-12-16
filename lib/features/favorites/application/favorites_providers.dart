import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_providers.dart';
import '../../location/application/location_providers.dart';
import '../../places/data/places_repository.dart';
import '../../places/domain/place_result.dart';
import '../data/favorites_local_store.dart';
import '../data/favorites_remote.dart';

/// Identyfikatory ulubionych obiektów.
///
/// Zawsze zapisane na telefonie. Po zalogowaniu: łączone z kontem
/// (ulubione z telefonu trafiają na konto, z konta — na telefon),
/// a każda zmiana idzie też do bazy. Bez sieci działa lokalna kopia.
class FavoritesNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final user = await ref.watch(authUserProvider.future);
    final local = ref.read(favoritesLocalStoreProvider);
    var ids = await local.load();
    if (user == null) return ids;

    final remote = ref.read(favoritesRemoteProvider);
    try {
      final server = await remote.fetch();
      await remote.add(ids.difference(server));
      ids = {...server, ...ids};
      await local.save(ids);
    } catch (_) {
      // bez sieci: lokalna kopia; połączenie przy następnym uruchomieniu
    }
    return ids;
  }

  bool _loggedIn() => ref.read(authUserProvider).value != null;

  /// Dodaje albo usuwa obiekt. Przy błędzie zapisu na koncie przywraca
  /// poprzedni stan i rzuca wyjątek (do komunikatu w UI).
  Future<void> toggle(String placeId) async {
    final before = state.value ?? await future;
    final adding = !before.contains(placeId);
    final after = adding
        ? {...before, placeId}
        : ({...before}..remove(placeId));
    final local = ref.read(favoritesLocalStoreProvider);

    state = AsyncData(after);
    await local.save(after);
    if (!_loggedIn()) return;
    try {
      final remote = ref.read(favoritesRemoteProvider);
      adding ? await remote.add([placeId]) : await remote.remove(placeId);
    } catch (_) {
      state = AsyncData(before);
      await local.save(before);
      rethrow;
    }
  }

  /// Przed wylogowaniem: ulubione z konta nie zostają na telefonie.
  Future<void> forgetLocal() async {
    await ref.read(favoritesLocalStoreProvider).save({});
    state = const AsyncData({});
  }
}

final favoritesProvider = AsyncNotifierProvider<FavoritesNotifier, Set<String>>(
  FavoritesNotifier.new,
);

/// Czy obiekt jest w ulubionych (false, dopóki lista się wczytuje).
final isFavoriteProvider = Provider.family<bool, String>(
  (ref, placeId) =>
      ref.watch(favoritesProvider).value?.contains(placeId) ?? false,
);

/// Ulubione obiekty z danymi do listy (odległość od bieżącej lokalizacji,
/// jeśli jest ustalona).
final favoritePlacesProvider = FutureProvider<List<PlaceResult>>((ref) async {
  final ids = await ref.watch(favoritesProvider.future);
  if (ids.isEmpty) return const [];
  final location = ref.watch(locationControllerProvider).value;
  return ref
      .watch(placesRepositoryProvider)
      .byIds(ids, lat: location?.lat, lng: location?.lng);
});
