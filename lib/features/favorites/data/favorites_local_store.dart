import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ulubione obiekty zapisane na telefonie (działają też bez logowania).
class FavoritesLocalStore {
  const FavoritesLocalStore();

  static const _key = 'favorites.places.v1';

  Future<Set<String>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return {...?prefs.getStringList(_key)};
    } catch (_) {
      return {};
    }
  }

  Future<void> save(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, ids.toList()..sort());
    } catch (_) {
      // brak zapisu nie blokuje aplikacji
    }
  }
}

final favoritesLocalStoreProvider = Provider<FavoritesLocalStore>(
  (ref) => const FavoritesLocalStore(),
);
