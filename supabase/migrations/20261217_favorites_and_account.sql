-- Ulubione obiekty (synchronizowane między urządzeniami po zalogowaniu)
-- i usuwanie konta z poziomu aplikacji (wymóg App Store 5.1.1(v)).
--
-- Bez logowania aplikacja trzyma ulubione na telefonie; po zalogowaniu
-- łączy je z tymi z konta (tabela favorite_places).

begin;

create table if not exists public.favorite_places (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  place_id   uuid not null references public.places(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, place_id)
);

alter table public.favorite_places enable row level security;
revoke all on public.favorite_places from anon, authenticated;
grant select, insert, delete on public.favorite_places to authenticated;

drop policy if exists "ulubione: własne" on public.favorite_places;
create policy "ulubione: własne" on public.favorite_places
  for all
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- Obiekty po identyfikatorach (ekran „Ulubione”), w tym samym kształcie co
-- search_places_nearby; odległość od podanego punktu (null, gdy brak).
-- SECURITY INVOKER: ukryte obiekty (hidden_reason) odfiltrowuje RLS.
create or replace function public.get_places_by_ids(
  p_ids uuid[],
  lat double precision default null,
  lng double precision default null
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
  select
    p.id, p.name, p.address, p.city,
    st_y(p.location::geometry), st_x(p.location::geometry),
    p.phone, p.website,
    (select count(*)::integer from classes c where c.place_id = p.id and c.is_active),
    case when lat is not null and lng is not null
         then st_distance(p.location, st_point(lng, lat)::geography) end,
    coalesce(
      (select array_agg(k.name order by k.sort_order)
       from place_categories pc
       join activity_categories k on k.id = pc.category_id
       where pc.place_id = p.id),
      '{}'
    )
  from places p
  where p.id = any(p_ids)
  order by p.name;
$$;

grant execute on function public.get_places_by_ids(uuid[], double precision, double precision)
  to anon, authenticated;

-- Usunięcie własnego konta: auth.users → kaskadowo profiles i favorite_places.
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path to ''
as $$
begin
  if auth.uid() is null then
    raise exception 'not authenticated';
  end if;
  delete from auth.users where id = auth.uid();
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

commit;

-- Kontrola:
-- select * from get_places_by_ids(array(select id from places limit 3), 51.11, 17.03);
