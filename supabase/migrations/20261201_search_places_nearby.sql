-- Wyszukiwanie obiektów (places) w promieniu — do mapy.
--
-- Bez filtrów zajęć: wszystkie obiekty w promieniu (większość to obiekty z OSM
-- bez dodanych zajęć). Z filtrem (kategoria / rodzaj / poziom / forma):
-- tylko obiekty, które mają co najmniej jedne pasujące aktywne zajęcia.
-- `classes_count` = liczba aktywnych zajęć spełniających filtry.

begin;

create or replace function public.search_places_nearby(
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
  classes_count integer, distance_m double precision
)
language sql
stable
set search_path to 'public', 'extensions'
as $$
  with matching as (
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
    st_distance(p.location, st_point(lng, lat)::geography)
  from places p
  left join matching m on m.place_id = p.id
  where st_dwithin(p.location, st_point(lng, lat)::geography, radius_m)
    and (
      (p_category_id is null and p_activity_type_id is null
       and p_level is null and p_format is null)
      or m.n is not null
    )
  order by 10
  limit 1000;
$$;

grant execute on function public.search_places_nearby(
  double precision, double precision, integer, integer, class_level, class_format, integer
) to anon, authenticated;

commit;

-- Kontrola (Bytom, 5 km):
-- select name, city, classes_count, round(distance_m) from search_places_nearby(50.348, 18.915, 5000);
