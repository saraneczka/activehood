import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/classes_repository.dart';
import '../domain/class_result.dart';

class SearchFilters {
  const SearchFilters({
    this.categoryId,
    this.activityTypeIds = const {},
    this.level,
    this.format,
    this.radiusKm = defaultRadiusKm,
  });

  /// Kategoria (np. Taniec); null = wszystkie.
  final int? categoryId;

  /// Wybrane rodzaje w obrębie kategorii (np. Salsa / bachata, Zumba);
  /// pusty zbiór = cała kategoria.
  final Set<int> activityTypeIds;
  final String? level;
  final String? format;
  final int radiusKm;

  /// Czy wybrano filtr dotyczący zajęć (wtedy liczą się tylko obiekty
  /// z pasującymi zajęciami).
  bool get hasClassFilters =>
      categoryId != null ||
      activityTypeIds.isNotEmpty ||
      level != null ||
      format != null;

  /// Ile filtrów z arkusza „Filtry” odbiega od domyślnych
  /// (poziom, forma, promień) — do licznika na przycisku.
  int get sheetFiltersCount =>
      (level != null ? 1 : 0) +
      (format != null ? 1 : 0) +
      (radiusKm != defaultRadiusKm ? 1 : 0);

  /// Następny większy promień z listy; null, gdy już największy.
  int? get widerRadiusKm =>
      radiusOptionsKm.where((km) => km > radiusKm).firstOrNull;

  static const defaultRadiusKm = 5;
  static const radiusOptionsKm = [1, 3, 5, 10, 25];
}

class SearchFiltersNotifier extends Notifier<SearchFilters> {
  @override
  SearchFilters build() => const SearchFilters();

  SearchFilters _copy({
    int? Function()? categoryId,
    Set<int>? activityTypeIds,
    String? Function()? level,
    String? Function()? format,
    int? radiusKm,
  }) => SearchFilters(
    categoryId: categoryId != null ? categoryId() : state.categoryId,
    activityTypeIds: activityTypeIds ?? state.activityTypeIds,
    level: level != null ? level() : state.level,
    format: format != null ? format() : state.format,
    radiusKm: radiusKm ?? state.radiusKm,
  );

  /// Zmiana kategorii zawsze czyści wybrane rodzaje.
  void setCategory(int? id) =>
      state = _copy(categoryId: () => id, activityTypeIds: const {});

  /// Wybór z wyszukiwarki: kategoria i (opcjonalnie) rodzaje z niej.
  void selectActivity({
    required int? categoryId,
    Set<int> activityTypeIds = const {},
  }) => state = _copy(
    categoryId: () => categoryId,
    activityTypeIds: Set.unmodifiable(activityTypeIds),
  );

  void setLevel(String? level) => state = _copy(level: () => level);

  void setFormat(String? format) => state = _copy(format: () => format);

  void setRadius(int km) => state = _copy(radiusKm: km);

  /// Zatwierdzenie arkusza „Filtry” — jedna zmiana stanu, jedno zapytanie.
  void applySheet({String? level, String? format, required int radiusKm}) =>
      state = _copy(
        level: () => level,
        format: () => format,
        radiusKm: radiusKm,
      );

  /// Czyści wszystkie filtry zajęć (aktywność, poziom, forma); promień zostaje.
  void clearClassFilters() => state = SearchFilters(radiusKm: state.radiusKm);

  /// Zwiększa promień o jeden krok (np. 5 → 10 km).
  void widenRadius() {
    final km = state.widerRadiusKm;
    if (km != null) state = _copy(radiusKm: km);
  }
}

final searchFiltersProvider =
    NotifierProvider<SearchFiltersNotifier, SearchFilters>(
      SearchFiltersNotifier.new,
    );

/// Kategorie z rodzajami do filtra; przy błędzie pusta lista (filtr bez opcji).
final activityCatalogProvider = FutureProvider<List<ActivityCategory>>((
  ref,
) async {
  try {
    return await ref.watch(classesRepositoryProvider).activityCatalog();
  } catch (_) {
    return const [];
  }
});

/// Widok wyników: lista zajęć albo mapa obiektów.
enum SearchView { list, map }

class SearchViewNotifier extends Notifier<SearchView> {
  @override
  SearchView build() => SearchView.list;

  void set(SearchView view) => state = view;
}

final searchViewProvider = NotifierProvider<SearchViewNotifier, SearchView>(
  SearchViewNotifier.new,
);
