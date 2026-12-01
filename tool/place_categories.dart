// Przypisuje obiektom z bazy kategorie aktywności (tabela place_categories).
//
// Źródła, w tej kolejności:
//   1. tagi OSM (leisure / amenity / sport) — pobierane z Overpass po osm_id,
//   2. nazwa obiektu (np. „Szkoła Tańca…”, „Basen…”),
//   3. kategoria z własnej listy (supabase/seed/raw/obiekty_wlasne.csv)
//      — dla obiektów spoza OSM, dopasowanie po nazwie i miejscowości.
// Reguły: tool/osm_common.dart (categoriesOf, categoriesFromName).
//
// Wejście: .osm_cache/db_places.tsv — eksport tabeli places z bazy
// (kolumny: id, name, address, city, lat, lng, phone, website, osm_id, status).
// Odśwież go po każdym imporcie, np. w SQL Editorze:
//   select id, name, coalesce(address,''), coalesce(city,''),
//          st_y(location::geometry), st_x(location::geometry),
//          coalesce(phone,''), coalesce(website,''), coalesce(osm_id,''), status
//   from places order by city, name;
// i zapisz wynik jako TSV bez nagłówka.
//
// Użycie:  dart run tool/place_categories.dart
// Wynik:   supabase/seed/place_categories.sql — wklej w Supabase SQL Editor
//          (po migracji 20261201_place_categories.sql).
//
// Dane © OpenStreetMap contributors, licencja ODbL.

import 'dart:io';

import 'osm_common.dart';

const _snapshot = '.osm_cache/db_places.tsv';
const _manualCsv = 'supabase/seed/raw/obiekty_wlasne.csv';
const _out = 'supabase/seed/place_categories.sql';

typedef _Place = ({String id, String name, String city, String osmId});

Future<void> main() async {
  final places = _readSnapshot();
  stdout.writeln('Obiekty w bazie: ${places.length}');

  final tags = await _fetchTags([
    for (final p in places)
      if (p.osmId.isNotEmpty) p.osmId,
  ]);
  stdout.writeln('Tagi OSM: ${tags.length}');

  final manual = _readManual();

  final result = <String, Set<String>>{};
  final bySource = {'osm': 0, 'nazwa': 0, 'lista': 0};
  for (final p in places) {
    final cats = <String>{};
    final t = tags[p.osmId];
    if (t != null) {
      cats.addAll(categoriesOf({...t, 'name': p.name}));
      if (cats.isNotEmpty) bySource['osm'] = bySource['osm']! + 1;
    } else {
      cats.addAll(categoriesFromName(p.name));
      if (cats.isNotEmpty) bySource['nazwa'] = bySource['nazwa']! + 1;
    }
    final fromList = manual[_key(p.name, p.city)];
    if (fromList != null && !cats.containsAll(fromList)) {
      cats.addAll(fromList);
      bySource['lista'] = bySource['lista']! + 1;
    }
    if (cats.isNotEmpty) result[p.id] = cats;
  }

  stdout.writeln(
    'Z kategorią: ${result.length} z ${places.length} '
    '(OSM: ${bySource['osm']}, sama nazwa: ${bySource['nazwa']}, '
    'uzupełnione z listy: ${bySource['lista']})',
  );
  final perCategory = <String, int>{};
  for (final cats in result.values) {
    for (final c in cats) {
      perCategory.update(c, (v) => v + 1, ifAbsent: () => 1);
    }
  }
  for (final e in perCategory.entries.toList()
    ..sort((a, b) => b.value - a.value)) {
    stdout.writeln('  ${e.key.padRight(20)} ${e.value}');
  }

  await File(_out).writeAsString(_toSql(result));
  stdout.writeln('Zapisano: $_out');
}

List<_Place> _readSnapshot() {
  final f = File(_snapshot);
  if (!f.existsSync()) {
    stderr.writeln('Brak $_snapshot — zobacz instrukcję w nagłówku pliku.');
    exit(1);
  }
  return [
    for (final line in f.readAsLinesSync())
      if (line.trim().isNotEmpty)
        () {
          final c = line.split('\t');
          return (id: c[0], name: c[1], city: c[3], osmId: c[8]);
        }(),
  ];
}

/// Mapa „nazwa|miasto” → kategorie z własnej listy.
Map<String, List<String>> _readManual() {
  final out = <String, List<String>>{};
  final lines = File(_manualCsv).readAsLinesSync().skip(1);
  for (final line in lines) {
    final c = line.split(';');
    if (c.length < 3) continue;
    final cats = manualCategoryMap[c[0].trim()];
    if (cats != null) out[_key(c[1], c[2])] = cats;
  }
  return out;
}

String _key(String name, String city) =>
    '${name.trim().toLowerCase()}|${city.trim().toLowerCase()}';

/// Tagi obiektów po osm_id ('node/1', 'way/2', 'relation/3'), paczkami.
Future<Map<String, Map<String, String>>> _fetchTags(List<String> ids) async {
  final out = <String, Map<String, String>>{};
  const batch = 800;
  for (var i = 0; i < ids.length; i += batch) {
    final chunk = ids.sublist(i, (i + batch).clamp(0, ids.length));
    final byType = <String, List<String>>{};
    for (final id in chunk) {
      final [type, num] = id.split('/');
      byType.putIfAbsent(type == 'relation' ? 'rel' : type, () => []).add(num);
    }
    final query = StringBuffer('[out:json][timeout:180];(');
    byType.forEach((t, nums) => query.write('$t(id:${nums.join(',')});'));
    query.write(');out tags;');
    stdout.writeln('Overpass: ${i + chunk.length}/${ids.length} ...');
    for (final e in await overpass(query.toString())) {
      final m = e as Map<String, dynamic>;
      out['${m['type']}/${m['id']}'] =
          (m['tags'] as Map?)?.cast<String, String>() ?? {};
    }
  }
  return out;
}

String _toSql(Map<String, Set<String>> byPlace) {
  final rows = [
    for (final e in byPlace.entries)
      for (final c in e.value.toList()..sort()) "  ('${e.key}'::uuid, '$c')",
  ];
  return '''
-- Kategorie aktywności obiektów — wygenerowane przez tool/place_categories.dart
-- (tagi OSM + nazwa + kategoria z własnej listy). ${byPlace.length} obiektów.
-- Wygenerowano: ${DateTime.now().toIso8601String()}
-- Dane OSM © OpenStreetMap contributors, ODbL 1.0
--
-- Wymaga migracji 20261201_place_categories.sql.
-- Plik zastępuje całą zawartość place_categories (wynik jest w pełni wyliczany).

begin;

delete from public.place_categories;

insert into public.place_categories (place_id, category_id)
select p.id, k.id
from (values
${rows.join(',\n')}
) as v(place_id, slug)
join public.places p on p.id = v.place_id
join public.activity_categories k on k.slug = v.slug
on conflict do nothing;

commit;
''';
}
