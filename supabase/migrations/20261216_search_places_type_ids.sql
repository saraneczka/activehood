-- search_places_nearby: wybór kilku rodzajów aktywności naraz
-- (np. Fitness → Zumba + Pilates + Stretching).
--
-- Nowy parametr `p_activity_type_ids integer[]` (na końcu, z domyślnym null),
-- więc dotychczasowe wywołania z `p_activity_type_id` nadal działają.
-- Obiekt pasuje, gdy:
--   * ma aktywne zajęcia któregoś z wybranych rodzajów (i spełnia poziom/formę), albo
--   * nie wybrano poziomu ani formy i obiekt ma kategorię wybranych rodzajów
--     (rodzaje wybiera się w obrębie jednej kategorii).
-- Wynik bez zmian (te same kolumny co w 20261201_place_categories.sql).

begin;

drop function if exists public.search_places_nearby(
  double precision, double precision, integer, integer, class_level, class_format, integer);

create function public.search_places_nearby(
  lat double precision,
  lng double precision,
  radius_m integer default 5000,
  p_activity_type_id integer default null,
  p_level class_level default null,
  p_format class_format default null,
  p_category_id integer default null,
  p_activity_type_ids integer[] default null
)
returns table(
  place_id uuid, name text, address text, city text,
  place_lat double precision, place_lng double precision,
  phone text, website text,
  classes_count integer, distance_m double precision,
  categories text[]
)
language sql
stable
set search_path to 'public', 'extensions'
as $$
  with
  -- wybrane rodzaje: nowa lista albo (zgodność wstecz) pojedynczy rodzaj
  types as (
    select coalesce(
      nullif(p_activity_type_ids, '{}'),
      case when p_activity_type_id is not null then array[p_activity_type_id] end
    ) as ids
  ),
  -- kategoria do dopasowania obiektów: wybrana albo kategoria wybranych rodzajów
  wanted as (
    select coalesce(
      p_category_id,
      (select min(t.category_id) from activity_types t, types
       where t.id = any(types.ids))
    ) as category_id
  ),
  matching as (
    select c.place_id, count(*)::integer as n
    from classes c
    join activity_types a on a.id = c.activity_type_id
    cross join types
    where c.is_active
      and (p_category_id is null or a.category_id = p_category_id)
      and (types.ids is null or c.activity_type_id = any(types.ids))
      and (p_level  is null or c.level  = p_level)
      and (p_format is null or c.format = p_format)
    group by c.place_id
  )
  select
    p.id, p.name, p.address, p.city,
    st_y(p.location::geometry), st_x(p.location::geometry),
    p.phone, p.website,
    coalesce(m.n, 0),
    st_distance(p.location, st_point(lng, lat)::geography),
    coalesce(
      (select array_agg(k.name order by k.sort_order)
       from place_categories pc
       join activity_categories k on k.id = pc.category_id
       where pc.place_id = p.id),
      '{}'
    )
  from places p
  cross join wanted w
  left join matching m on m.place_id = p.id
  where st_dwithin(p.location, st_point(lng, lat)::geography, radius_m)
    and (
      m.n is not null
      or (
        p_level is null and p_format is null
        and (
          w.category_id is null
          or exists (
            select 1 from place_categories pc
            where pc.place_id = p.id and pc.category_id = w.category_id
          )
        )
      )
    )
  order by 10
  limit 1000;
$$;

grant execute on function public.search_places_nearby(
  double precision, double precision, integer, integer, class_level, class_format, integer, integer[]
) to anon, authenticated;

commit;

-- Kontrola (Wrocław, 5 km, dwa rodzaje z jednej kategorii):
-- select name, classes_count, categories, round(distance_m)
-- from search_places_nearby(51.11, 17.03, 5000,
--   p_activity_type_ids => (select array_agg(id) from (select id from activity_types
--                            where category_id = (select id from activity_categories where slug = 'fitness')
--                            order by name limit 2) x));
