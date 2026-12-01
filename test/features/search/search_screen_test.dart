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
  _FakePlaces(this.results);

  final List<PlaceResult> results;
  final calls = <Map<String, Object?>>[];

  @override
  Future<List<PlaceResult>> searchNearby({
    required double lat,
    required double lng,
    required int radiusM,
    int? categoryId,
    int? activityTypeId,
    String? level,
    String? format,
  }) async {
    calls.add({
      'lat': lat,
      'lng': lng,
      'radiusM': radiusM,
      'format': format,
      'categoryId': categoryId,
      'activityTypeId': activityTypeId,
    });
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
}) async {
  final deps = _Deps(
    _FakePlaces(results),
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

void main() {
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

  testWidgets('pusty wynik z filtrem zajęć: komunikat o filtrach', (
    tester,
  ) async {
    await _pump(tester, saved: _bytom);
    expect(find.textContaining('Brak obiektów sportowych'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'Grupowe'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Zmień filtry'), findsOneWidget);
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
    await tester.tap(find.widgetWithText(FilterChip, 'Indywidualne'));
    await tester.pumpAndSettle();
    expect(d.repo.calls.last['format'], 'individual');
  });

  testWidgets('kategoria z wyszukiwarki → druga lista z rodzajami', (
    tester,
  ) async {
    final d = await _pump(tester, results: [_pool, _studio], saved: _bytom);
    expect(find.byType(ChoiceChip), findsNothing);

    await tester.tap(find.text('Aktywność'));
    await tester.pumpAndSettle();
    expect(find.text('Jaka aktywność?'), findsOneWidget);
    await tester.tap(find.text('Taniec'));
    await tester.pumpAndSettle();

    expect(d.repo.calls.last['categoryId'], 5);
    expect(d.repo.calls.last['activityTypeId'], isNull);
    expect(
      find.widgetWithText(ChoiceChip, 'Wszystkie: taniec'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'Zumba'));
    await tester.pumpAndSettle();
    expect(d.repo.calls.last['activityTypeId'], 52);
  });

  testWidgets('wpisanie podkategorii bez polskich znaków wybiera ją od razu', (
    tester,
  ) async {
    final d = await _pump(tester, results: [_pool, _studio], saved: _bytom);
    await tester.tap(find.text('Aktywność'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'bach');
    await tester.pumpAndSettle();
    expect(find.text('Rodzaje zajęć'), findsOneWidget);
    expect(find.text('Zumba'), findsNothing);
    await tester.tap(find.text('Salsa / bachata'));
    await tester.pumpAndSettle();

    expect(d.repo.calls.last['categoryId'], 5);
    expect(d.repo.calls.last['activityTypeId'], 51);
    // pole „Aktywność” pokazuje rodzaj, a w rzędzie podkategorii jest zaznaczony
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Salsa / bachata'),
    );
    expect(chip.selected, isTrue);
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
