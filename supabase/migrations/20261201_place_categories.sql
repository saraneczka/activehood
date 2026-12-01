-- Kategorie aktywności przypisane do obiektów (np. basen → Woda,
-- szkoła tańca → Taniec). Źródło: tagi OSM, nazwa obiektu i kategoria
-- z własnej listy — wylicza je tool/place_categories.dart, dane w
-- supabase/seed/place_categories.sql.
--
-- Dzięki temu filtr „Aktywność” pokazuje obiekty, które daną aktywność
-- prowadzą, nawet jeśli nie mają jeszcze zajęć w aplikacji.
--
-- search_places_nearby: nowa kolumna `categories` (nazwy, wg sort_order).
-- Obiekt pasuje do filtra, gdy:
--   * ma aktywne zajęcia spełniające wszystkie filtry, albo
--   * nie wybrano poziomu ani formy (to cechy zajęć, nie obiektu)
--     i obiekt ma wybraną kategorię (przy wybranym rodzaju — jego kategorię).

begin;

create table if not exists public.place_categories (
  place_id    uuid    not null references public.places(id) on delete cascade,
  category_id integer not null references public.activity_categories(id) on delete cascade,
  primary key (place_id, category_id)
);

create index if not exists place_categories_category_idx
  on public.place_categories (category_id);

alter table public.place_categories enable row level security;
revoke all on public.place_categories from anon, authenticated;
grant select (place_id, category_id) on public.place_categories to anon, authenticated;

drop policy if exists "kategorie obiektów: odczyt dla wszystkich" on public.place_categories;
create policy "kategorie obiektów: odczyt dla wszystkich"
  on public.place_categories for select using (true);

-- Zmiana wyniku wymaga drop + create.
drop function if exists public.search_places_nearby(
  double precision, double precision, integer, integer, class_level, class_format, integer);

create function public.search_places_nearby(
  lat double precision,
  lng double precision,
  radius_m integer default 5000,
  p_activity_type_id integer default null,
  p_level class_level default null,
  p_format class_format default null,
  p_category_id integer default null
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
  -- kategoria do dopasowania obiektów: wybrana albo kategoria wybranego rodzaju
  wanted as (
    select coalesce(
      p_category_id,
      (select t.category_id from activity_types t where t.id = p_activity_type_id)
    ) as category_id
  ),
  matching as (
    select c.place_id, count(*)::integer as n
    from classes c
    join activity_types a on a.id = c.activity_type_id
    where c.is_active
      and (p_category_id is null or a.category_id = p_category_id)
      and (p_activity_type_id is null or c.activity_type_id = p_activity_type_id)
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
  double precision, double precision, integer, integer, class_level, class_format, integer
) to anon, authenticated;

commit;

-- Kontrola (Bielsko-Biała, 5 km, Taniec):
-- select name, categories, round(distance_m)
-- from search_places_nearby(49.822, 19.045, 5000,
--   p_category_id => (select id from activity_categories where slug = 'taniec'));
