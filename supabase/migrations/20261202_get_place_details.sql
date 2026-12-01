-- Szczegóły obiektu do ekranu „karta obiektu”: dane obiektu, kategorie
-- i wszystkie aktywne zajęcia (pełna oferta), w jednym zapytaniu.
-- Zwraca JSON albo null, gdy obiekt nie istnieje.

begin;

-- `source` (osm / manual / owner) — do podpisu źródła danych na karcie.
grant select (source) on public.places to anon, authenticated;

create or replace function public.get_place_details(p_place_id uuid)
returns json
language sql
stable
set search_path to 'public', 'extensions'
as $$
  select json_build_object(
    'place_id',    p.id,
    'name',        p.name,
    'description', p.description,
    'address',     p.address,
    'city',        p.city,
    'place_lat',   st_y(p.location::geometry),
    'place_lng',   st_x(p.location::geometry),
    'phone',       p.phone,
    'website',     p.website,
    'source',      p.source,
    'categories',  coalesce((
      select json_agg(k.name order by k.sort_order)
      from place_categories pc
      join activity_categories k on k.id = pc.category_id
      where pc.place_id = p.id
    ), '[]'::json),
    'classes',     coalesce((
      select json_agg(json_build_object(
               'class_id',      c.id,
               'title',         c.title,
               'description',   c.description,
               'activity',      a.name,
               'category',      k.name,
               'level',         c.level,
               'format',        c.format,
               'price_pln',     c.price_pln,
               'schedule_note', c.schedule_note
             ) order by k.sort_order, c.title)
      from classes c
      join activity_types a      on a.id = c.activity_type_id
      join activity_categories k on k.id = a.category_id
      where c.place_id = p.id and c.is_active
    ), '[]'::json)
  )
  from places p
  where p.id = p_place_id;
$$;

grant execute on function public.get_place_details(uuid) to anon, authenticated;

commit;

-- Kontrola (obiekt z testową jogą w Warszawie):
-- select get_place_details((select place_id from classes limit 1));
