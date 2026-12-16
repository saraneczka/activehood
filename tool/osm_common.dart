// Wspólna logika importu z OpenStreetMap — używana przez:
//   tool/import_osm.dart      (Overpass API, jedno miasto)
//   tool/import_osm_pbf.dart  (plik .osm.pbf z Geofabrik, całe województwo)
//
// Dane © OpenStreetMap contributors, licencja ODbL.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

const _leisure = {
  'fitness_centre', 'sports_centre', 'sports_hall',
  'dance', 'swimming_pool', 'ice_rink',
};
const _amenity = {'dojo', 'dancing_school'};
final _sport = RegExp(
    r'climbing|yoga|pilates|martial_arts|boxing|karate|judo|taekwondo|crossfit');

/// Siłownie plenerowe i osiedlowe place — nie prowadzą zajęć.
final _junkName = RegExp(
  r'plenerow|pod chmurk|street ?workout|calisthenics park|^oś\.|^osiedle\b',
  caseSensitive: false,
);

/// Czy obiekt o tych tagach to miejsce, w którym mogą odbywać się zajęcia.
/// Ten sam zestaw reguł co zapytanie Overpass w import_osm.dart.
bool isClassPlace(Map<String, String> t) {
  final name = t['name']?.trim();
  if (name == null || name.isEmpty) return false;
  if (_junkName.hasMatch(name) || t['outdoor'] == 'yes') return false;
  // Skały i ściany wspinaczkowe (np. Jura: natural=bare_rock/cliff + sport=climbing),
  // place zabaw i parki linowe — to nie są miejsca z zajęciami.
  if (t['natural'] != null) return false;
  if (const {'playground', 'high_ropes_course', 'climbing'}.contains(t['leisure']) &&
      !_leisure.contains(t['leisure'])) {
    return false;
  }
  if (t['leisure'] == 'swimming_pool' &&
      (t['access'] == 'private' || t['access'] == 'no')) {
    return false;
  }
  return _leisure.contains(t['leisure']) ||
      _amenity.contains(t['amenity']) ||
      (t['sport'] != null && _sport.hasMatch(t['sport']!));
}

/// Wiersz do tabeli places. [city] — gdy obiekt nie ma tagu addr:city.
Map<String, Object?> toPlace({
  required String osmId,
  required Map<String, String> tags,
  required double lat,
  required double lng,
  required String? city,
}) {
  final street = tags['addr:street'] ?? tags['addr:place'];
  final number = tags['addr:housenumber'];
  return {
    'osm_id': osmId,
    'name': tags['name']!.trim(),
    'address':
        street == null ? null : (number != null ? '$street $number' : street),
    'city': tags['addr:city'] ?? city,
    'lat': lat,
    'lng': lng,
    'phone': tags['phone'] ?? tags['contact:phone'],
    'website': tags['website'] ?? tags['contact:website'],
    'kind': kindOf(tags), // tylko do statystyk w konsoli
    'categories': categoriesOf(tags),
  };
}

String kindOf(Map<String, String> t) {
  if (_leisure.contains(t['leisure'])) return 'leisure=${t['leisure']}';
  if (_amenity.contains(t['amenity'])) return 'amenity=${t['amenity']}';
  return 'sport=${t['sport']}';
}

String _sql(Object? v) {
  if (v == null) return 'null';
  if (v is num) return v.toString();
  return "'${v.toString().replaceAll("'", "''")}'";
}

/// Upsert do public.places po osm_id. Nie nadpisuje miejsc przejętych
/// przez właścicieli (status <> 'unclaimed').
String placesToSql(Iterable<Map<String, Object?>> places, String label) {
  final rows = places.map((p) => '  (${_sql(p['osm_id'])}, ${_sql(p['name'])}, '
      '${_sql(p['address'])}, ${_sql(p['city'])}, '
      "st_setsrid(st_makepoint(${p['lng']}, ${p['lat']}), 4326), "
      '${_sql(p['phone'])}, ${_sql(p['website'])}, \'osm\')');

  return '''
-- Obiekty sportowe z OpenStreetMap: $label (${places.length} miejsc)
-- Dane © OpenStreetMap contributors, ODbL 1.0
-- Wygenerowano: ${DateTime.now().toIso8601String()}
--
-- Ponowne uruchomienie aktualizuje istniejące wiersze po osm_id,
-- ale NIE nadpisuje miejsc przejętych przez właścicieli (status <> 'unclaimed').

insert into public.places (osm_id, name, address, city, location, phone, website, source)
values
${rows.join(',\n')}
on conflict (osm_id) do update set
  name     = excluded.name,
  address  = excluded.address,
  city     = excluded.city,
  location = excluded.location,
  phone    = excluded.phone,
  website  = case when excluded.website is not distinct from places.website_rejected
                  then places.website else excluded.website end,
  source   = 'osm'
where places.status = 'unclaimed';
${_categoriesSql(places)}''';
}

/// Kategorie aktywności nowych/zaktualizowanych obiektów (po osm_id).
/// Wymaga migracji 20261201_place_categories.sql.
String _categoriesSql(Iterable<Map<String, Object?>> places) {
  final rows = [
    for (final p in places)
      for (final c in ((p['categories'] as Set<String>?) ?? const {}))
        '  (${_sql(p['osm_id'])}, ${_sql(c)})',
  ];
  if (rows.isEmpty) return '';
  return '''

-- Kategorie aktywności (tool/osm_common.dart: categoriesOf)
insert into public.place_categories (place_id, category_id)
select p.id, k.id
from (values
${rows.join(',\n')}
) as v(osm_id, slug)
join public.places p on p.osm_id = v.osm_id
join public.activity_categories k on k.slug = v.slug
on conflict do nothing;
''';
}

void printStats(Iterable<Map<String, Object?>> places,
    {String key = 'kind', int limit = 1000}) {
  final counts = <String, int>{};
  for (final p in places) {
    counts.update('${p[key]}', (v) => v + 1, ifAbsent: () => 1);
  }
  for (final e in (counts.entries.toList()..sort((a, b) => b.value - a.value))
      .take(limit)) {
    stdout.writeln('  ${e.key.padRight(28)} ${e.value}');
  }
}

String slug(String s) {
  const map = {
    'ą': 'a', 'ć': 'c', 'ę': 'e', 'ł': 'l', 'ń': 'n',
    'ó': 'o', 'ś': 's', 'ź': 'z', 'ż': 'z',
  };
  return s
      .toLowerCase()
      .split('')
      .map((c) => map[c] ?? c)
      .join()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_');
}

// ---------------------------------------------------------------------------
// Kategorie aktywności obiektu (slugi z public.activity_categories).
// Ostrożnie: przypisujemy tylko to, co wynika wprost z tagów albo nazwy.
// Ogólne obiekty (sports_centre bez tagu sport, „Hala sportowa”) zostają
// bez kategorii — pojawiają się wtedy tylko bez filtra aktywności.

const _sportToCategory = <String, String>{
  // siłownia / fitness
  'fitness': 'fitness', 'aerobics': 'fitness',
  'crossfit': 'silownia', 'weightlifting': 'silownia',
  'powerlifting': 'silownia', 'calisthenics': 'silownia',
  // joga
  'yoga': 'joga', 'pilates': 'joga',
  // taniec
  'dance': 'taniec', 'ballet': 'taniec',
  // sztuki walki
  'martial_arts': 'sztuki_walki', 'boxing': 'sztuki_walki',
  'kickboxing': 'sztuki_walki', 'karate': 'sztuki_walki',
  'judo': 'sztuki_walki', 'taekwondo': 'sztuki_walki',
  'aikido': 'sztuki_walki', 'jiu-jitsu': 'sztuki_walki',
  'jiu_jitsu': 'sztuki_walki', 'brazilian_jiu-jitsu': 'sztuki_walki',
  'muay_thai': 'sztuki_walki', 'mma': 'sztuki_walki',
  'wrestling': 'sztuki_walki', 'kung_fu': 'sztuki_walki',
  'capoeira': 'sztuki_walki', 'sambo': 'sztuki_walki',
  // samoobrona / broń
  'krav_maga': 'samoobrona', 'self_defence': 'samoobrona',
  'fencing': 'bron', 'kendo': 'bron',
  // woda
  'swimming': 'woda', 'water_polo': 'woda', 'diving': 'woda',
  // sporty zespołowe i rakietowe
  'tennis': 'sporty_zespolowe', 'squash': 'sporty_zespolowe',
  'badminton': 'sporty_zespolowe', 'padel': 'sporty_zespolowe',
  'table_tennis': 'sporty_zespolowe', 'soccer': 'sporty_zespolowe',
  'volleyball': 'sporty_zespolowe', 'basketball': 'sporty_zespolowe',
  'handball': 'sporty_zespolowe', 'futsal': 'sporty_zespolowe',
  'beachvolleyball': 'sporty_zespolowe',
  // inne (wspinaczka, gimnastyka, trampoliny, parkour, rolki)
  'climbing': 'inne', 'bouldering': 'inne',
  'gymnastics': 'inne', 'acrobatics': 'inne', 'trampoline': 'inne',
  'parkour': 'inne', 'roller_skating': 'inne',
  // cardio
  'spinning': 'cardio', 'indoor_cycling': 'cardio', 'nordic_walking': 'cardio',
};

/// Reguły po nazwie (po usunięciu polskich znaków i wielkich liter),
/// dopasowanie od początku słowa.
final _nameRules = <(RegExp, List<String>)>[
  (RegExp(r'\b(basen|plywal|aquapark|aqua ?park|park wodny|wodny park|aqua\b)'), ['woda']),
  (RegExp(r'\b(fitness|fit ?club|silowni|gym|zdrofit|cityfit|calypso|my fitness place|xtreme fitness)'), ['silownia', 'fitness']),
  // sieci i nazwy bez słowa „fitness” (FitFabric, Fabryka Formy, Evergym)
  (RegExp(r'\b(fit ?fabric|fabryka formy|[a-z]+gym\b)'), ['silownia', 'fitness']),
  (RegExp(r'\b(crossfit|cross ?training|kalisteni)'), ['silownia']),
  (RegExp(r"\b(ems\b|studio ems)"), ["fitness"]),
  (RegExp(r'\b(tan(ca|iec|ce|cow|czy|czyc)|dance|balet|pole ?dance|zumb|salsa|bachat)'), ['taniec']),
  (RegExp(r'\b(joga|jogi|yoga|pilates)'), ['joga']),
  (RegExp(r'\b(karate|judo|boks|boxing|kickbox|mma\b|jiu|bjj|taekwon|aikido|muay|kung ?fu|wushu|zapas|dojo|sztuk walki|fight|capoeira|grappling)'), ['sztuki_walki']),
  (RegExp(r'\b(krav ?maga|samoobron)'), ['samoobrona']),
  (RegExp(r'\b(szermier|fencing|kendo)'), ['bron']),
  (RegExp(r'\b(wspinac|boulder|climbing|scianka)'), ['inne']),
  (RegExp(r'\b(trampolin|parkour|akrobaty|gimnasty)'), ['inne']),
  (RegExp(r'\b(squash|tenis|kort|padel|badminton)'), ['sporty_zespolowe']),
  (RegExp(r'\b(rehabilit|fizjoterap|sauna|masaz)'), ['zdrowie']),
];

/// Kategoria z własnej listy (supabase/seed/raw/obiekty_wlasne.csv).
const manualCategoryMap = <String, List<String>>{
  'Siłownia / Klub Fitness': ['silownia', 'fitness'],
  'Basen / Aquapark': ['woda'],
  'Szkoła Tańca / Pole Dance': ['taniec'],
  'Joga / Pilates': ['joga'],
  'Korty Tenisowe': ['sporty_zespolowe'],
  'Klub Sztuk Walki': ['sztuki_walki'],
  'Studio EMS': ['fitness'],
  // „Wspinaczka / Squash” i „Lodowisko” — z nazwy (bywa jedno albo drugie).
};

String _plain(String s) {
  const map = {
    'ą': 'a', 'ć': 'c', 'ę': 'e', 'ł': 'l', 'ń': 'n',
    'ó': 'o', 'ś': 's', 'ź': 'z', 'ż': 'z',
  };
  return s.toLowerCase().split('').map((c) => map[c] ?? c).join();
}

/// Kategorie z nazwy obiektu.
Set<String> categoriesFromName(String name) {
  final n = _plain(name);
  return {
    for (final (re, cats) in _nameRules)
      if (re.hasMatch(n)) ...cats,
  };
}

/// Kategorie z tagów OSM (leisure/amenity/sport) i nazwy.
Set<String> categoriesOf(Map<String, String> t) {
  final out = <String>{};
  switch (t['leisure']) {
    case 'fitness_centre':
      out.addAll(['silownia', 'fitness']);
    case 'swimming_pool' || 'water_park':
      out.add('woda');
    case 'dance':
      out.add('taniec');
  }
  if (t['amenity'] == 'dancing_school') out.add('taniec');
  if (t['amenity'] == 'dojo') out.add('sztuki_walki');
  for (final s in (t['sport'] ?? '').split(';')) {
    final c = _sportToCategory[s.trim()];
    if (c != null) out.add(c);
  }
  final name = t['name'];
  if (name != null) out.addAll(categoriesFromName(name));
  return out;
}

// ---------------------------------------------------------------------------
// Overpass API

const _overpassUrls = [
  'https://overpass-api.de/api/interpreter',
  'https://overpass.private.coffee/api/interpreter',
];
const _overpassUserAgent = 'Activehood-importer/1.0 (+https://activehood.pl)';

/// Ponawia zapytanie z rosnącym odstępem, na zmianę na kilku serwerach
/// (publiczne serwery Overpass bywają przeciążone).
Future<List<dynamic>> overpass(String query) async {
  var delay = const Duration(seconds: 5);
  for (var attempt = 1;; attempt++) {
    final url = _overpassUrls[(attempt - 1) % _overpassUrls.length];
    try {
      return await _fetchOnce(url, query).timeout(const Duration(minutes: 4));
    } on Exception catch (e) {
      // TimeoutException też jest Exception — wtedy próbujemy kolejny serwer.
      if (attempt >= 8) rethrow;
      stderr.writeln('Próba $attempt nieudana ($url): ${e.toString().split('\n').first}');
      stderr.writeln('Ponawiam za ${delay.inSeconds} s ...');
      await Future<void>.delayed(delay);
      delay *= 2;
    }
  }
}

Future<List<dynamic>> _fetchOnce(String url, String query) async {
  final client = HttpClient()..userAgent = _overpassUserAgent;
  try {
    final req = await client.postUrl(Uri.parse(url));
    req.headers.contentType =
        ContentType('application', 'x-www-form-urlencoded', charset: 'utf-8');
    req.write('data=${Uri.encodeQueryComponent(query)}');
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode != 200) {
      throw HttpException('Overpass HTTP ${res.statusCode}');
    }
    final json = jsonDecode(body) as Map<String, dynamic>;
    // Przeciążony serwer potrafi zwrócić HTTP 200 z pustą listą i komunikatem
    // w polu "remark" (np. "runtime error: Query timed out") — traktujemy to jak błąd.
    final remark = json['remark'] as String?;
    if (remark != null && remark.contains('error')) {
      throw HttpException('Overpass remark: $remark');
    }
    return json['elements'] as List;
  } finally {
    client.close();
  }
}
