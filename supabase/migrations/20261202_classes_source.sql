-- Pochodzenie wpisu w classes:
--   source      'owner' (dodane przez właściciela / ręcznie) albo 'web'
--               (zebrane ze strony www obiektu, tool/web_classes.py)
--   source_url  strona, z której pochodzą dane
--   checked_at  dzień sprawdzenia strony
-- Karta obiektu pokazuje przy zajęciach z 'web' link do źródła i datę.

begin;

alter table public.classes
  add column if not exists source     text not null default 'owner',
  add column if not exists source_url text,
  add column if not exists checked_at date;

grant select (source, source_url, checked_at)
  on public.classes to anon, authenticated;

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
               'schedule_note', c.schedule_note,
               'source',        c.source,
               'source_url',    c.source_url,
               'checked_at',    c.checked_at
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

commit;
