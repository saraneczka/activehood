import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/classes_repository.dart';
import '../domain/class_result.dart';

class SearchFilters {
  const SearchFilters({
    this.categoryId,
    this.activityTypeId,
    this.level,
    this.format,
    this.radiusKm = 5,
  });

  /// Kategoria (np. Taniec); null = wszystkie.
  final int? categoryId;

  /// Rodzaj w obrębie kategorii (np. Salsa / bachata); null = cała kategoria.
  final int? activityTypeId;
  final String? level;
  final String? format;
  final int radiusKm;

  /// Czy wybrano filtr dotyczący zajęć (wtedy liczą się tylko obiekty
  /// z pasującymi zajęciami).
  bool get hasClassFilters =>
      categoryId != null ||
      activityTypeId != null ||
      level != null ||
      format != null;

  static const radiusOptionsKm = [1, 3, 5, 10, 25];
}

class SearchFiltersNotifier extends Notifier<SearchFilters> {
  @override
  SearchFilters build() => const SearchFilters();

  SearchFilters _copy({
    int? Function()? categoryId,
    int? Function()? activityTypeId,
    String? Function()? level,
    String? Function()? format,
    int? radiusKm,
  }) => SearchFilters(
    categoryId: categoryId != null ? categoryId() : state.categoryId,
    activityTypeId: activityTypeId != null
        ? activityTypeId()
        : state.activityTypeId,
    level: level != null ? level() : state.level,
    format: format != null ? format() : state.format,
    radiusKm: radiusKm ?? state.radiusKm,
  );

  /// Zmiana kategorii zawsze czyści wybrany rodzaj.
  void setCategory(int? id) =>
      state = _copy(categoryId: () => id, activityTypeId: () => null);

  void setActivityType(int? id) => state = _copy(activityTypeId: () => id);

  /// Wybór z wyszukiwarki: kategoria i (opcjonalnie) konkretny rodzaj.
  void selectActivity({required int? categoryId, int? activityTypeId}) =>
      state = _copy(
        categoryId: () => categoryId,
        activityTypeId: () => activityTypeId,
      );

  void setLevel(String? level) => state = _copy(level: () => level);

  void setFormat(String? format) => state = _copy(format: () => format);

  void setRadius(int km) => state = _copy(radiusKm: km);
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
