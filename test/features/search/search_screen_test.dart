import 'package:activehood/core/router/app_router.dart';
import 'package:activehood/features/location/data/cities_repository.dart';
import 'package:activehood/features/location/data/location_prefs.dart';
import 'package:activehood/features/location/data/location_service.dart';
import 'package:activehood/features/location/domain/user_location.dart';
import 'package:activehood/features/places/data/places_repository.dart';
import 'package:activehood/features/places/domain/place_details.dart';
import 'package:activehood/features/places/domain/place_result.dart';
import 'package:activehood/features/search/data/classes_repository.dart';
import 'package:activehood/features/search/domain/class_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePlaces implements PlacesRepository {
  _FakePlaces(this.results, {this.error});

  final List<PlaceResult> results;

  /// Gdy ustawione, wyszukiwanie rzuca ten wyjątek.
  Object? error;
  final calls = <Map<String, Object?>>[];

  @override
  Future<List<PlaceResult>> searchNearby({
    required double lat,
    required double lng,
    required int radiusM,
    int? categoryId,
    Set<int> activityTypeIds = const {},
    String? level,
    String? format,
  }) async {
    calls.add({
      'lat': lat,
      'lng': lng,
      'radiusM': radiusM,
      'format': format,
      'categoryId': categoryId,
      'activityTypeIds': activityTypeIds,
      'level': level,
    });
    if (error case final e?) throw e;
    return results;
  }

  final detailsCalls = <String>[];

  @override
  Future<PlaceDetails?> details(String placeId) async {
    detailsCalls.add(placeId);
    return PlaceDetails.fromMap({
      'place_id': placeId,
      'name': placeId,
      'address': 'ul. Prosta 1',
      'city': 'Bytom',
      'place_lat': 50.34,
      'place_lng': 18.91,
      'website': 'studio.pl',
      'source': 'osm',
      'categories': ['Joga i pilates'],
      'classes': placeId == 'Studio Om'
          ? [
              {
                'class_id': 'c1',
                'title': 'Joga poranna',
                'activity': 'Joga',
                'category': 'Joga i pilates',
                'level': 'beginner',
                'format': 'group',
                'price_pln': 40,
                'schedule_note': 'pon/śr 8:00',
                'source': 'web',
                'source_url': 'https://studio.pl/zajecia',
                'checked_at': '2026-12-01',
              },
            ]
          : [],
    });
  }
}

class _FakeCatalog implements ClassesRepository {
  @override
  Future<List<ActivityCategory>> activityCatalog() async => const [
    ActivityCategory(
      id: 5,
      slug: 'taniec',
      name: 'Taniec',
      types: [ActivityType(51, 'Salsa / bachata'), ActivityType(52, 'Zumba')],
    ),
    ActivityCategory(
      id: 6,
      slug: 'woda',
      name: 'Woda',
      types: [ActivityType(61, 'Pływanie')],
    ),
    ActivityCategory(id: 7, slug: 'inne', name: 'Inne', types: []),
  ];
}

class _FakeGps implements LocationService {
  _FakeGps({this.permitted = false, this.failure});

  final bool permitted;
  final GpsFailure? failure;
  int requests = 0;

  @override
  Future<bool> hasPermission() async => permitted;

  @override
  Future<UserLocation> current({bool request = true}) async {
    if (request) requests++;
    if (failure != null) throw GpsException(failure!);
    return const UserLocation(
      lat: 52.23,
      lng: 21.01,
      label: UserLocation.gpsLabel,
      source: LocationSource.gps,
    );
  }

  @override
  Future<void> openSettings() async {}
}

class _FakePrefs implements LocationPrefs {
  _FakePrefs([this.stored]);
  UserLocation? stored;

  @override
  Future<UserLocation?> load() async => stored;

  @override
  Future<void> save(UserLocation loc) async => stored = loc;
}

class _FakeCities implements CitiesRepository {
  @override
  Future<List<CityOption>> listCities() async => const [
    CityOption(name: 'Bytom', lat: 50.35, lng: 18.91, placesCount: 24),
    CityOption(name: 'Czeladź', lat: 50.32, lng: 19.08, placesCount: 9),
    CityOption(
      name: 'Tarnowskie Góry',
      lat: 50.44,
      lng: 18.85,
      placesCount: 15,
    ),
  ];
}

PlaceResult _place(String name, double distanceM, int classes) =>
    PlaceResult.fromMap({
      'place_id': name,
      'name': name,
      'address': 'ul. Prosta 1',
      'city': 'Bytom',
      'place_lat': 50.34,
      'place_lng': 18.91,
      'phone': null,
      'website': null,
      'classes_count': classes,
      'distance_m': distanceM,
      'categories': classes > 0 ? ['Joga i pilates'] : ['Woda'],
    });

final _pool = _place('Basen Miejski', 300, 0);
final _studio = _place('Studio Om', 820, 2);

const _bytom = UserLocation(
  lat: 50.35,
  lng: 18.91,
  label: 'Bytom',
  source: LocationSource.city,
);

class _Deps {
  _Deps(this.repo, this.gps, this.prefs);
  final _FakePlaces repo;
  final _FakeGps gps;
  final _FakePrefs prefs;
}

Future<_Deps> _pump(
  WidgetTester tester, {
  List<PlaceResult> results = const [],
  _FakeGps? gps,
  UserLocation? saved,
  Object? error,
}) async {
  final deps = _Deps(
    _FakePlaces(results, error: error),
    gps ?? _FakeGps(),
    _FakePrefs(saved),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        placesRepositoryProvider.overrideWithValue(deps.repo),
        classesRepositoryProvider.overrideWithValue(_FakeCatalog()),
        locationServiceProvider.overrideWithValue(deps.gps),
        locationPrefsProvider.overrideWithValue(deps.prefs),
        citiesRepositoryProvider.overrideWithValue(_FakeCities()),
      ],
      child: MaterialApp.router(routerConfig: createRouter()),
    ),
  );
  await tester.pumpAndSettle();
  return deps;
}

/// Otwiera arkusz „Filtry”, zaznacza [chips] i zatwierdza.
Future<void> _applySheet(
  WidgetTester tester, {
  required List<String> chips,
}) async {
  await tester.tap(find.textContaining('Filtry'));
  await tester.pumpAndSettle();
  for (final label in chips) {
    await tester.tap(find.widgetWithText(ChoiceChip, label));
  }
  await tester.tap(find.text('Pokaż wyniki'));
  await tester.pumpAndSettle();
}

void main() {
  layoutTests();

  testWidgets('bez zgody i bez zapisu: nie pyta o GPS, prosi o wybór', (
    tester,
  ) async {
    final d = await _pump(tester);
    expect(find.text('Gdzie szukać zajęć?'), findsOneWidget);
    expect(find.text('Wybierz lokalizację'), findsOneWidget);
    expect(d.gps.requests, 0);
    expect(d.repo.calls, isEmpty);
  });

  testWidgets('zapamiętana miejscowość: szuka wokół niej', (tester) async {
    final d = await _pump(tester, results: [_pool, _studio], saved: _bytom);
    expect(find.text('Bytom'), findsOneWidget);
    expect(find.text('Studio Om'), findsOneWidget);
    expect(find.text('820 m'), findsOneWidget);
    expect(d.repo.calls.single['lat'], 50.35);
  });

  testWidgets('lista: obiekty z zajęciami na górze, potem wg odległości', (
    tester,
  ) async {
    await _pump(tester, results: [_pool, _studio], saved: _bytom);
    final studioY = tester.getTopLeft(find.text('Studio Om')).dy;
    final poolY = tester.getTopLeft(find.text('Basen Miejski')).dy;
    expect(studioY, lessThan(poolY));
    expect(find.text('2 zajęcia'), findsOneWidget);
    expect(find.text('Woda'), findsOneWidget); // kategorie obiektu
  });

  testWidgets('kliknięcie obiektu otwiera ekran karty z pełną ofertą', (
    tester,
  ) async {
    final d = await _pump(tester, results: [_pool, _studio], saved: _bytom);
    await tester.tap(find.text('Studio Om'));
    await tester.pumpAndSettle();

    expect(d.repo.detailsCalls, ['Studio Om']);
    expect(find.text('Oferta · 1 zajęcia'), findsOneWidget);
    expect(find.text('Joga poranna'), findsOneWidget);
    expect(find.text('40 zł'), findsOneWidget);
    expect(find.text('pon/śr 8:00'), findsOneWidget);
    expect(
      find.text('Ze strony obiektu · sprawdzono 01.12.2026'),
      findsOneWidget,
    );
    expect(find.text('Strona www'), findsOneWidget);
    expect(find.textContaining('OpenStreetMap contributors'), findsWidgets);

    // powrót do listy
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Basen Miejski'), findsOneWidget);
  });

  testWidgets('karta obiektu bez zajęć: komunikat o braku oferty', (
    tester,
  ) async {
    await _pump(tester, results: [_pool], saved: _bytom);
    await tester.tap(find.text('Basen Miejski'));
    await tester.pumpAndSettle();
    expect(find.text('Oferta'), findsOneWidget);
    expect(find.textContaining('nie ma jeszcze zajęć'), findsOneWidget);
  });

  testWidgets('pusty wynik bez filtrów: przycisk szukania dalej', (
    tester,
  ) async {
    final d = await _pump(tester, saved: _bytom);
    expect(find.text('Brak obiektów sportowych w okolicy'), findsOneWidget);
    expect(find.text('Wyczyść filtry'), findsNothing);

    await tester.tap(find.text('Szukaj do 10 km'));
    await tester.pumpAndSettle();
    expect(d.repo.calls.last['radiusM'], 10000);
    expect(find.text('Szukaj do 25 km'), findsOneWidget);
  });

  testWidgets(
    'pusty wynik z filtrem zajęć: „Wyczyść filtry” zostawia promień',
    (tester) async {
      final d = await _pump(tester, saved: _bytom);
      await _applySheet(tester, chips: ['Grupowe', 'do 3 km']);
      expect(find.text('Brak obiektów z wybranymi zajęciami'), findsOneWidget);

      await tester.tap(find.text('Wyczyść filtry'));
      await tester.pumpAndSettle();
      expect(d.repo.calls.last['format'], isNull);
      expect(d.repo.calls.last['radiusM'], 3000);
      expect(find.text('Brak obiektów sportowych w okolicy'), findsOneWidget);
    },
  );

  testWidgets(
    'błąd sieci: zrozumiały komunikat bez treści wyjątku i ponowienie',
    (tester) async {
      final d = await _pump(
        tester,
        results: [_studio],
        saved: _bytom,
        error: Exception('ClientException: Failed host lookup: x.supabase.co'),
      );
      expect(find.text('Brak połączenia'), findsOneWidget);
      expect(find.textContaining('supabase.co'), findsNothing);

      d.repo.error = null;
      await tester.tap(find.text('Spróbuj ponownie'));
      await tester.pumpAndSettle();
      expect(find.text('Studio Om'), findsOneWidget);
    },
  );

  testWidgets('arkusz filtrów: zmiany dopiero po „Pokaż wyniki”, licznik', (
    tester,
  ) async {
    final d = await _pump(tester, results: [_pool, _studio], saved: _bytom);
    await tester.tap(find.text('Filtry'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Początkujący'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'do 10 km'));
    await tester.pumpAndSettle();
    expect(d.repo.calls, hasLength(1)); // jeszcze bez zapytania

    await tester.tap(find.text('Pokaż wyniki'));
    await tester.pumpAndSettle();
    expect(d.repo.calls, hasLength(2)); // jedno zapytanie na obie zmiany
    expect(d.repo.calls.last['level'], 'beginner');
    expect(d.repo.calls.last['radiusM'], 10000);
    expect(find.text('Filtry · 2'), findsOneWidget);

    // „Wyczyść” w arkuszu przywraca domyślne
    await tester.tap(find.text('Filtry · 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wyczyść'));
    await tester.tap(find.text('Pokaż wyniki'));
    await tester.pumpAndSettle();
    expect(d.repo.calls.last['level'], isNull);
    expect(d.repo.calls.last['radiusM'], 5000);
    expect(find.text('Filtry'), findsOneWidget);
  });

  testWidgets('zamknięcie arkusza bez „Pokaż wyniki” nic nie zmienia', (
    tester,
  ) async {
    final d = await _pump(tester, results: [_pool, _studio], saved: _bytom);
    await tester.tap(find.text('Filtry'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Grupowe'));
    await tester.tapAt(const Offset(10, 10)); // tło nad arkuszem
    await tester.pumpAndSettle();
    expect(d.repo.calls, hasLength(1));
    expect(find.text('Filtry'), findsOneWidget);
  });

  testWidgets('zgoda udzielona wcześniej: używa GPS bez pytania', (
    tester,
  ) async {
    final d = await _pump(
      tester,
      results: [_pool, _studio],
      gps: _FakeGps(permitted: true),
    );
    expect(find.text(UserLocation.gpsLabel), findsOneWidget);
    expect(d.gps.requests, 0);
    expect(d.repo.calls.single['lat'], 52.23);
  });

  testWidgets('ręczne wpisanie miejscowości (bez polskich znaków)', (
    tester,
  ) async {
    final d = await _pump(tester, results: [_pool, _studio]);
    await tester.tap(find.text('Wybierz miejscowość'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'czel');
    await tester.pumpAndSettle();
    expect(find.text('Bytom'), findsNothing);
    await tester.tap(find.text('Czeladź'));
    await tester.pumpAndSettle();

    expect(find.text('Czeladź'), findsOneWidget); // w pasku lokalizacji
    expect(find.text('Studio Om'), findsOneWidget);
    expect(d.prefs.stored?.label, 'Czeladź');
    expect(d.repo.calls.single['lat'], 50.32);
  });

  testWidgets('odmowa GPS w panelu: komunikat, panel zostaje otwarty', (
    tester,
  ) async {
    final d = await _pump(
      tester,
      gps: _FakeGps(failure: GpsFailure.deniedForever),
    );
    await tester.tap(find.text('Wybierz miejscowość'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Użyj mojej lokalizacji'));
    await tester.pumpAndSettle();

    expect(d.gps.requests, 1);
    expect(find.textContaining('włączyć w Ustawieniach'), findsOneWidget);
    expect(find.text('Ustawienia'), findsOneWidget);
    expect(
      find.text('Tarnowskie Góry'),
      findsOneWidget,
    ); // lista nadal dostępna
  });

  testWidgets('zmiana filtra ponawia wyszukiwanie', (tester) async {
    final d = await _pump(tester, results: [_pool, _studio], saved: _bytom);
    expect(d.repo.calls, hasLength(1));
    await _applySheet(tester, chips: ['Indywidualne']);
    expect(d.repo.calls.last['format'], 'individual');
  });

  testWidgets('kategoria rozwija się w miejscu, kilka rodzajów naraz', (
    tester,
  ) async {
    final d = await _pump(tester, results: [_pool, _studio], saved: _bytom);
    expect(find.byType(FilterChip), findsNothing);

    await tester.tap(find.text('Aktywność'));
    await tester.pumpAndSettle();
    expect(find.text('Jaka aktywność?'), findsOneWidget);
    expect(find.text('2 rodzaje'), findsOneWidget); // Taniec, zwinięty
    expect(find.text('Zumba'), findsNothing);

    await tester.tap(find.text('Taniec'));
    await tester.pumpAndSettle();
    expect(find.text('Jaka aktywność?'), findsOneWidget); // arkusz otwarty
    expect(
      find.widgetWithText(CheckboxListTile, 'Wszystkie: taniec'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Zumba'));
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Salsa / bachata'));
    await tester.pumpAndSettle();
    expect(find.text('Wybrano 2 z 2'), findsOneWidget);
    expect(d.repo.calls, hasLength(1)); // jeszcze bez zapytania

    await tester.tap(find.text('Pokaż wyniki: Taniec · 2 rodzaje'));
    await tester.pumpAndSettle();
    expect(d.repo.calls.last['categoryId'], 5);
    expect(d.repo.calls.last['activityTypeIds'], {51, 52});
    expect(find.text('Taniec · 2 rodzaje'), findsOneWidget); // pole Aktywność

    expect(find.byType(FilterChip), findsNothing); // bez rzędu rodzajów
  });

  testWidgets('wybrane rodzaje: tylko obiekty z pasującymi zajęciami', (
    tester,
  ) async {
    await _pump(tester, results: [_pool, _studio], saved: _bytom);
    await tester.tap(find.text('Aktywność'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Taniec'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Pokaż wyniki'));
    await tester.pumpAndSettle();
    // cała kategoria: także obiekty bez podanych zajęć
    expect(find.text('Basen Miejski'), findsOneWidget);

    // pole „Aktywność” pokazuje „Taniec”; w wyszukiwarce jest już rozwinięty
    await tester.tap(find.text('Taniec'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Zumba'));
    await tester.tap(find.textContaining('Pokaż wyniki'));
    await tester.pumpAndSettle();
    expect(find.text('Studio Om'), findsOneWidget);
    expect(find.text('Basen Miejski'), findsNothing);
  });

  testWidgets('rodzaj z innej kategorii zaczyna wybór od nowa', (tester) async {
    final d = await _pump(tester, results: [_pool, _studio], saved: _bytom);
    await tester.tap(find.text('Aktywność'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Taniec'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Zumba'));
    await tester.tap(find.text('Woda').last); // w arkuszu (pod spodem lista)
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Pływanie'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Pokaż wyniki'));
    await tester.pumpAndSettle();
    expect(d.repo.calls.last['categoryId'], 6);
    expect(d.repo.calls.last['activityTypeIds'], {61});
  });

  testWidgets('kategoria bez rodzajów i „Wszystkie” wybierają od razu', (
    tester,
  ) async {
    final d = await _pump(tester, results: [_pool, _studio], saved: _bytom);
    await tester.tap(find.text('Aktywność'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inne'));
    await tester.pumpAndSettle();
    expect(find.text('Jaka aktywność?'), findsNothing);
    expect(d.repo.calls.last['categoryId'], 7);

    await tester.tap(find.text('Aktywność'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wszystkie aktywności'));
    await tester.pumpAndSettle();
    expect(d.repo.calls.last['categoryId'], isNull);
  });

  testWidgets('zamknięcie wyszukiwarki bez „Pokaż wyniki” nic nie zmienia', (
    tester,
  ) async {
    final d = await _pump(tester, results: [_pool, _studio], saved: _bytom);
    await tester.tap(find.text('Aktywność'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Taniec'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Zumba'));
    await tester.tapAt(const Offset(10, 10)); // tło nad arkuszem
    await tester.pumpAndSettle();
    expect(d.repo.calls, hasLength(1));
    expect(find.text('Wszystkie'), findsOneWidget);
  });

  testWidgets('wpisanie rodzaju bez polskich znaków i zaznaczenie go', (
    tester,
  ) async {
    final d = await _pump(tester, results: [_pool, _studio], saved: _bytom);
    await tester.tap(find.text('Aktywność'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'bach');
    await tester.pumpAndSettle();
    expect(find.text('Rodzaje zajęć'), findsOneWidget);
    expect(find.text('Zumba'), findsNothing);
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Salsa / bachata'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pokaż wyniki: Salsa / bachata'));
    await tester.pumpAndSettle();

    expect(d.repo.calls.last['categoryId'], 5);
    expect(d.repo.calls.last['activityTypeIds'], {51});
    // pole „Aktywność” pokazuje wybrany rodzaj
    expect(find.text('Salsa / bachata'), findsOneWidget);
  });

  testWidgets('brak wyników w wyszukiwarce aktywności', (tester) async {
    await _pump(tester, saved: _bytom);
    await tester.tap(find.text('Aktywność'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'curling');
    await tester.pumpAndSettle();
    expect(find.textContaining('Nie znaleziono'), findsOneWidget);
  });
}

/// Układ na małym iPhonie (SE, 375×667 pkt) przy zwykłym i dużym tekście:
/// każde przepełnienie (RenderFlex overflowed) kończy test błędem.
void layoutTests() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('iPhone SE, tekst ×$scale: ekrany bez przepełnień', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(750, 1334);
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      // Czcionka testowa (każdy znak = kwadrat) jest dużo szersza od
      // prawdziwej, więc jednowierszowy podpis OSM z flutter_map zawsze
      // się w niej przepełnia — pomijamy tylko ten przypadek.
      final onError = FlutterError.onError;
      FlutterError.onError = (details) {
        if (details.toString().contains('attribution_layer')) return;
        onError?.call(details);
      };
      addTearDown(() => FlutterError.onError = onError);

      await _pump(tester, results: [_pool, _studio], saved: _bytom);
      expect(find.text('Studio Om'), findsOneWidget);
      if (scale > 1) {
        // odległość w podtytule, nie w osobnej kolumnie
        expect(find.textContaining('820 m'), findsOneWidget);
      }

      await tester.tap(find.text('Filtry'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Pokaż wyniki'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Pokaż wyniki'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Aktywność'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Taniec'));
      await tester.pumpAndSettle();
      final zumba = find.widgetWithText(CheckboxListTile, 'Zumba');
      await tester.scrollUntilVisible(
        zumba,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(zumba);
      await tester.tap(find.textContaining('Pokaż wyniki'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Studio Om'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Joga poranna'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Joga poranna'), findsOneWidget);
    });
  }
}
