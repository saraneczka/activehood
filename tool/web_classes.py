"""Zamienia zajęcia zebrane ze stron www obiektów na seed SQL.

Wejście:  supabase/seed/raw/web_classes_<miasto>.json
          (ręcznie zebrane i sprawdzone fakty ze stron obiektów: nazwa zajęć,
          rodzaj aktywności, poziom, forma, cena wejścia, terminy, link źródła)
Wyjście:  supabase/seed/web_classes_<miasto>.sql

Każdy wiersz dostaje source='web', source_url i checked_at. Ponowne
uruchomienie seeda najpierw usuwa zajęcia 'web' tych obiektów, więc
aktualizacja danych = nowy JSON + ponowny seed.

Użycie:  python3 tool/web_classes.py katowice
Wymaga migracji 20261202_classes_source.sql.
"""

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEVELS = {"beginner", "intermediate", "advanced", "all_levels"}
FORMATS = {"group", "individual"}


def known_activity_types() -> set[str]:
    sql = (ROOT / "supabase/migrations/20261125_activity_categories.sql").read_text()
    block = sql.split("insert into _types", 1)[1].split(";", 1)[0]
    return set(re.findall(r"\('((?:[^']|'')*)',\s*'[a-z_]+'\)", block))


def q(v) -> str:
    if v is None:
        return "null"
    if isinstance(v, (int, float)):
        return str(v)
    return "'" + str(v).replace("'", "''") + "'"


def main(city: str) -> None:
    src = ROOT / f"supabase/seed/raw/web_classes_{city}.json"
    data = json.loads(src.read_text())
    types = known_activity_types()
    checked = data["checked_at"]

    rows, errors = [], []
    for p in data["places"]:
        for c in p["classes"]:
            where = f"{p['name']} / {c['title']}"
            if c["activity"] not in types:
                errors.append(f"{where}: nieznany rodzaj „{c['activity']}”")
            if c.get("level", "all_levels") not in LEVELS:
                errors.append(f"{where}: zły poziom")
            if c.get("format", "group") not in FORMATS:
                errors.append(f"{where}: zła forma")
            rows.append(
                "  (" + ", ".join([
                    q(p["place_id"]) + "::uuid",
                    q(c["activity"]),
                    q(c["title"]),
                    q(c.get("description")),
                    q(c.get("level", "all_levels")),
                    q(c.get("format", "group")),
                    q(c.get("price_pln")),
                    q(c.get("schedule_note")),
                    q(c.get("source_url", p["source_url"])),
                ]) + ")"
            )
    if errors:
        sys.exit("Błędy w danych:\n  " + "\n  ".join(errors))

    values = ",\n".join(rows)
    ids = ", ".join(q(p["place_id"]) + "::uuid" for p in data["places"])
    out = ROOT / f"supabase/seed/web_classes_{city}.sql"
    out.write_text(f"""-- Zajęcia zebrane ze stron www obiektów: {data['city']}
-- (tool/web_classes.py z supabase/seed/raw/web_classes_{city}.json)
-- {len(rows)} zajęć w {len(data['places'])} obiektach, sprawdzono {checked}.
-- Wymaga migracji 20261202_classes_source.sql.

begin;

delete from public.classes
where source = 'web' and place_id in ({ids});

insert into public.classes
  (place_id, activity_type_id, title, description, level, format,
   price_pln, schedule_note, is_active, source, source_url, checked_at)
select v.place_id, a.id, v.title, v.description,
       v.level::class_level, v.format::class_format,
       v.price_pln::numeric, v.schedule_note, true, 'web', v.source_url,
       date '{checked}'
from (values
{values}
) as v(place_id, activity, title, description, level, format,
       price_pln, schedule_note, source_url)
join public.places p on p.id = v.place_id
join public.activity_types a on a.name = v.activity;

commit;
""")
    print(f"Zapisano {out.relative_to(ROOT)}: {len(rows)} zajęć")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "katowice")
