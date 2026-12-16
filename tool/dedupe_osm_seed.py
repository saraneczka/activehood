#!/usr/bin/env python3
"""Usuwa z pliku osm_places_<miasto>.sql obiekty, które już są w bazie.

Po co: obiekty z własnej listy (source = 'manual') nie mają osm_id, więc
upsert po osm_id ich nie rozpozna — import z OSM dodałby drugą pinezkę
w tym samym miejscu, a zajęcia ze stron www zostałyby przy starym wpisie.

Duplikat = istniejący obiekt w bazie (dowolnego źródła poza tym samym
osm_id) w odległości:
  * do 40 m — niezależnie od nazwy (ten sam budynek / wejście),
  * do 250 m — gdy nazwy mają wspólne słowo (min. 4 litery, bez słów
    ogólnych typu „fitness”, „klub”) albo jedna zawiera drugą.

Istniejące obiekty: RPC search_places_nearby (klucz publiczny z
config/dev.json), promień 30 km od środka obiektów z pliku.

Użycie:
  python3 tool/dedupe_osm_seed.py supabase/seed/osm_places_lodz.sql [...]
Plik jest nadpisywany; pominięte obiekty trafiają do
supabase/seed/raw/osm_duplicates_<miasto>.tsv (do przejrzenia).
"""

import json
import math
import re
import sys
import unicodedata
import urllib.request
from pathlib import Path

ROW = re.compile(
    r"^  \('((?:node|way|relation)/\d+)', '((?:[^']|'')*)', (?:null|'(?:[^']|'')*'), "
    r"'(?:[^']|'')*', st_setsrid\(st_makepoint\(([-\d.]+), ([-\d.]+)\), 4326\).*$"
)
CAT = re.compile(r"^  \('((?:node|way|relation)/\d+)', '[a-z_]+'\),?$")

GENERIC = {
    'fitness', 'klub', 'club', 'centrum', 'studio', 'sport', 'sportu', 'sportowa',
    'sportowy', 'sportowe', 'hala', 'szkola', 'szkoly', 'silownia', 'gym', 'basen',
    'plywalnia', 'osrodek', 'mosir', 'osir', 'lodz', 'lublin', 'szczecin',
    'bydgoszcz', 'park', 'tanca', 'taniec', 'dance', 'academy', 'akademia',
}


def norm(s: str) -> str:
    s = unicodedata.normalize('NFKD', s.lower().replace('ł', 'l'))
    return ''.join(c for c in s if not unicodedata.combining(c))


def words(s: str) -> set[str]:
    return {w for w in re.findall(r'[a-z0-9]+', norm(s)) if len(w) >= 4} - GENERIC


def similar(a: str, b: str) -> bool:
    na, nb = re.sub(r'[^a-z0-9]', '', norm(a)), re.sub(r'[^a-z0-9]', '', norm(b))
    if len(na) >= 5 and len(nb) >= 5 and (na in nb or nb in na):
        return True
    return bool(words(a) & words(b))


def dist_m(lat1, lng1, lat2, lng2) -> float:
    r = 6371000
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp, dl = p2 - p1, math.radians(lng2 - lng1)
    h = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * r * math.asin(math.sqrt(h))


def existing_places(lat: float, lng: float) -> list[dict]:
    cfg = json.loads(Path('config/dev.json').read_text())
    req = urllib.request.Request(
        cfg['SUPABASE_URL'] + '/rest/v1/rpc/search_places_nearby',
        data=json.dumps({'lat': lat, 'lng': lng, 'radius_m': 30000}).encode(),
        headers={
            'apikey': cfg['SUPABASE_ANON_KEY'],
            'Authorization': 'Bearer ' + cfg['SUPABASE_ANON_KEY'],
            'Content-Type': 'application/json',
        },
    )
    with urllib.request.urlopen(req, timeout=60) as res:
        return json.load(res)


def dedupe(path: Path) -> None:
    lines = path.read_text().split('\n')
    rows = []
    for i, line in enumerate(lines):
        m = ROW.match(line)
        if m:
            osm_id, name, lng, lat = m.groups()
            rows.append((i, osm_id, name.replace("''", "'"), float(lat), float(lng)))
    if not rows:
        print(f'{path}: brak wierszy obiektów')
        return

    clat = sum(r[3] for r in rows) / len(rows)
    clng = sum(r[4] for r in rows) / len(rows)
    db = existing_places(clat, clng)

    dupes = {}
    for _, osm_id, name, lat, lng in rows:
        for p in db:
            d = dist_m(lat, lng, p['place_lat'], p['place_lng'])
            if d <= 40 or (d <= 250 and similar(name, p['name'])):
                # Uwaga: RPC nie zwraca osm_id, więc ponowny import miasta
                # już zaimportowanego z OSM oznaczy wszystko jako duplikaty —
                # narzędzie jest do pierwszego importu nowego miasta.
                dupes[osm_id] = (name, p['name'], round(d))
                break

    keep = [l for l in lines if not (
        (m := ROW.match(l) or CAT.match(l)) and m.group(1) in dupes)]
    # przecinek po ostatnim wierszu listy values → zamiana na brak przecinka
    text = '\n'.join(keep)
    text = re.sub(r",\n(on conflict|\) as v)", r"\n\1", text)
    kept = len(rows) - len(dupes)
    text = re.sub(r'\((\d+) miejsc\)', f'({kept} miejsc)', text, count=1)
    path.write_text(text)

    city = path.stem.removeprefix('osm_places_')
    report = Path(f'supabase/seed/raw/osm_duplicates_{city}.tsv')
    report.write_text('osm_id\tnazwa_osm\tobiekt_w_bazie\todleglosc_m\n' + ''.join(
        f'{k}\t{a}\t{b}\t{d}\n' for k, (a, b, d) in sorted(dupes.items())))
    print(f'{path.name}: {len(rows)} z OSM, {len(dupes)} już w bazie → {kept} nowych '
          f'(lista pominiętych: {report})')


if __name__ == '__main__':
    for arg in sys.argv[1:]:
        dedupe(Path(arg))
