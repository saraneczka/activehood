// Pobiera obiekty sportowe z OpenStreetMap (Overpass API) dla wybranego miasta
// i generuje plik SQL, który wstawia je do tabeli public.places.
//
// Użycie:
//   dart run tool/import_osm.dart                 # Warszawa
//   dart run tool/import_osm.dart "Kraków"
//
// Wynik: supabase/seed/osm_places_<miasto>.sql — wklej w Supabase SQL Editor.
// Wymaga migracji supabase/migrations/20261122_places_osm_id.sql.
// Dane © OpenStreetMap contributors, licencja ODbL.

import 'dart:io';

import 'osm_common.dart';

/// Tagi OSM oznaczające miejsca, w których mogą odbywać się zajęcia.
/// Wymagamy nazwy, żeby pominąć np. prywatne baseny i anonimowe boiska.
String _query(String city) => '''
[out:json][timeout:180];
area["name"="$city"]["boundary"="administrative"]["admin_level"~"^(6|7|8)\$"]->.a;
(
  nwr["leisure"="fitness_centre"]["name"](area.a);
  nwr["leisure"="sports_centre"]["name"](area.a);
  nwr["leisure"="sports_hall"]["name"](area.a);
  nwr["leisure"="dance"]["name"](area.a);
  nwr["amenity"="dojo"]["name"](area.a);
  nwr["amenity"="dancing_school"]["name"](area.a);
  nwr["leisure"="swimming_pool"]["access"!~"private|no"]["name"](area.a);
  nwr["leisure"="ice_rink"]["name"](area.a);
  nwr["sport"~"climbing|yoga|pilates|martial_arts|boxing|karate|judo|taekwondo|crossfit"]["name"](area.a);
);
out center tags;
''';

Future<void> main(List<String> args) async {
  final city = args.isNotEmpty ? args.first : 'Warszawa';
  stdout.writeln('Pobieram obiekty z OSM dla: $city ...');

  final elements = await overpass(_query(city));
  final places = <String, Map<String, Object?>>{};
  for (final e in elements) {
    final m = e as Map<String, dynamic>;
    final tags = (m['tags'] as Map?)?.cast<String, String>() ?? {};
    final lat = (m['lat'] ?? m['center']?['lat']) as num?;
    final lng = (m['lon'] ?? m['center']?['lon']) as num?;
    if (lat == null || lng == null || !isClassPlace(tags)) continue;
    final p = toPlace(
      osmId: '${m['type']}/${m['id']}',
      tags: tags,
      lat: lat.toDouble(),
      lng: lng.toDouble(),
      city: city,
    );
    places[p['osm_id'] as String] = p;
  }

  if (places.isEmpty) {
    stderr.writeln('Brak wyników — sprawdź pisownię miasta (np. "Kraków", "Łódź").');
    exit(1);
  }

  stdout.writeln('Znaleziono ${places.length} miejsc:');
  printStats(places.values);

  final out = File('supabase/seed/osm_places_${slug(city)}.sql');
  await out.create(recursive: true);
  await out.writeAsString(placesToSql(places.values, city));
  stdout.writeln('Zapisano: ${out.path}');
}
