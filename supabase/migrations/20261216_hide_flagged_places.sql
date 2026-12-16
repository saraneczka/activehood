-- Porządki po zbieraniu zajęć ze stron www (2026-12-01):
-- ukrycie obiektów zamkniętych, przejętych domen i niebędących obiektami
-- sportowymi oraz usunięcie błędnych linków do stron www.
--
-- Obiekty NIE są usuwane: ponowny import z OSM (upsert po osm_id)
-- dodałby je z powrotem. Zamiast tego:
--   places.hidden_reason   — gdy ustawione, obiekt jest niewidoczny w aplikacji
--                            (restrykcyjna reguła RLS; wszystkie funkcje
--                            wyszukiwania są SECURITY INVOKER, więc obejmuje je też);
--   places.website_rejected — odrzucony adres www; import z OSM nie przywróci
--                            go, ale przyjmie inny (poprawiony) adres.

begin;

alter table public.places
  add column if not exists hidden_reason    text,
  add column if not exists website_rejected text;

drop policy if exists "obiekty: bez ukrytych" on public.places;
create policy "obiekty: bez ukrytych" on public.places
  as restrictive
  for select
  to anon, authenticated
  using (hidden_reason is null);

-- Ukryte obiekty (znalezione po osm_id; nazwy dla czytelności).
update public.places p
set hidden_reason = v.reason,
    website_rejected = coalesce(p.website, p.website_rejected),
    website = null
from (values
  ('node/1390993696', 'Wild Power Gym (Kraków)',   'domena przejęta – strona hazardowa (2026-12-01)'),
  ('node/2714729942', 'Klub Hawana (Wrocław)',     'domena przejęta – strona kasyna (2026-12-01)'),
  ('node/9215974838', 'Squash Arena (Katowice)',   'zamknięty – ostatni dzień działania 31.07.2026 (wg strony)'),
  ('way/954412805',   'Budojo (Warszawa)',         'zamknięty – dojo zamknięte wiosną 2025 (wg strony)'),
  ('node/6126203261', 'Aria (Łazy)',               'nie obiekt sportowy – sala bankietowa'),
  ('node/13410245158','Pole Position (Warszawa)',  'nie obiekt sportowy – tor kartingowy'),
  ('node/4964250634', 'Wiking (Wrocław)',          'nie obiekt sportowy – rzut toporem'),
  ('node/7813499940', '7 Siekier (Wrocław)',       'nie obiekt sportowy – rzut toporem')
) as v(osm_id, label, reason)
where p.osm_id = v.osm_id;

-- Obiekty zostają, ale ich link prowadzi do innego miejsca.
update public.places p
set website_rejected = p.website,
    website = null
from (values
  ('node/5118154057', 'Studio BO.SO. Body&Soul (Gdynia)'),  -- strona studia w Warszawie
  ('node/8465735769', 'Calypso, Rajska 10 (Gdańsk)'),       -- strona klubu w Galerii Mokotów
  ('node/7200745312', 'Akademos – Klub fitness (Gdańsk)')   -- portal z artykułami
) as v(osm_id, label)
where p.osm_id = v.osm_id
  and p.website is not null;

commit;

-- Kontrola (oczekiwane: 8 ukrytych, 11 z website_rejected):
-- select name, city, hidden_reason, website, website_rejected
-- from public.places
-- where hidden_reason is not null or website_rejected is not null
-- order by hidden_reason nulls last, city;
