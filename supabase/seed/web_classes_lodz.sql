-- Zajęcia zebrane ze stron www obiektów: Łódź
-- (tool/web_classes.py z supabase/seed/raw/web_classes_lodz.json)
-- 18 zajęć w 2 obiektach, sprawdzono 2026-12-01.
-- Wymaga migracji 20261202_classes_source.sql.

begin;

delete from public.classes
where source = 'web' and place_id in ('7aad850e-437b-4f03-971d-5e37000737fc'::uuid, 'e4dee843-5d0b-4ac2-8fbb-fc449dfa08a2'::uuid);

insert into public.classes
  (place_id, activity_type_id, title, description, level, format,
   price_pln, schedule_note, is_active, source, source_url, checked_at)
select v.place_id, a.id, v.title, v.description,
       v.level::class_level, v.format::class_format,
       v.price_pln::numeric, v.schedule_note, true, 'web', v.source_url,
       date '2026-12-01'
from (values
  ('7aad850e-437b-4f03-971d-5e37000737fc'::uuid, 'Zajęcia dla dzieci', 'Zabawy z Tańcem i Muzyką', 'Dla dzieci od 3 lat.', 'all_levels', 'group', null, null, 'https://egurrola.com/lokalizacje/szkola-tanca-lodz/'),
  ('7aad850e-437b-4f03-971d-5e37000737fc'::uuid, 'Balet / Barre', 'Balet', null, 'all_levels', 'group', null, null, 'https://egurrola.com/lokalizacje/szkola-tanca-lodz/'),
  ('7aad850e-437b-4f03-971d-5e37000737fc'::uuid, 'Jazz / modern', 'Taniec nowoczesny', null, 'all_levels', 'group', null, null, 'https://egurrola.com/lokalizacje/szkola-tanca-lodz/'),
  ('7aad850e-437b-4f03-971d-5e37000737fc'::uuid, 'Jazz / modern', 'Taniec nowoczesny (4–5 lat)', null, 'all_levels', 'group', null, null, 'https://egurrola.com/lokalizacje/szkola-tanca-lodz/'),
  ('7aad850e-437b-4f03-971d-5e37000737fc'::uuid, 'Hip-hop', 'Hip Hop', null, 'all_levels', 'group', null, null, 'https://egurrola.com/lokalizacje/szkola-tanca-lodz/'),
  ('7aad850e-437b-4f03-971d-5e37000737fc'::uuid, 'Hip-hop', 'Hip Hop dla dzieci', null, 'all_levels', 'group', null, null, 'https://egurrola.com/lokalizacje/szkola-tanca-lodz/'),
  ('7aad850e-437b-4f03-971d-5e37000737fc'::uuid, 'Jazz / modern', 'Jazz', null, 'all_levels', 'group', null, null, 'https://egurrola.com/lokalizacje/szkola-tanca-lodz/'),
  ('7aad850e-437b-4f03-971d-5e37000737fc'::uuid, 'Jazz / modern', 'Contemporary Jazz', null, 'all_levels', 'group', null, null, 'https://egurrola.com/lokalizacje/szkola-tanca-lodz/'),
  ('7aad850e-437b-4f03-971d-5e37000737fc'::uuid, 'Gimnastyka / akrobatyka', 'Akrobatyka', null, 'all_levels', 'group', null, null, 'https://egurrola.com/lokalizacje/szkola-tanca-lodz/'),
  ('7aad850e-437b-4f03-971d-5e37000737fc'::uuid, 'High heels', 'High Heels', null, 'all_levels', 'group', null, null, 'https://egurrola.com/lokalizacje/szkola-tanca-lodz/'),
  ('7aad850e-437b-4f03-971d-5e37000737fc'::uuid, 'Taniec towarzyski', 'Latino Solo', null, 'all_levels', 'group', null, null, 'https://egurrola.com/lokalizacje/szkola-tanca-lodz/'),
  ('7aad850e-437b-4f03-971d-5e37000737fc'::uuid, 'Salsa / bachata', 'Bachata Solo', null, 'all_levels', 'group', null, null, 'https://egurrola.com/lokalizacje/szkola-tanca-lodz/'),
  ('e4dee843-5d0b-4ac2-8fbb-fc449dfa08a2'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'StressOut Joga', null, 'beginner', 'group', null, null, 'https://verasport.pl/'),
  ('e4dee843-5d0b-4ac2-8fbb-fc449dfa08a2'::uuid, 'Padel', 'Kids / Teens Padel', null, 'intermediate', 'group', null, null, 'https://verasport.pl/'),
  ('e4dee843-5d0b-4ac2-8fbb-fc449dfa08a2'::uuid, 'Padel', 'Sekcja Pro (grupy 4-osobowe)', null, 'advanced', 'group', null, null, 'https://verasport.pl/'),
  ('e4dee843-5d0b-4ac2-8fbb-fc449dfa08a2'::uuid, 'Padel', 'Sekcja Padla (grupy 6-osobowe)', null, 'advanced', 'group', null, null, 'https://verasport.pl/'),
  ('e4dee843-5d0b-4ac2-8fbb-fc449dfa08a2'::uuid, 'Padel', 'Matchplay', null, 'advanced', 'group', null, null, 'https://verasport.pl/'),
  ('e4dee843-5d0b-4ac2-8fbb-fc449dfa08a2'::uuid, 'Padel', 'Mexicano w parach', null, 'intermediate', 'group', null, null, 'https://verasport.pl/')
) as v(place_id, activity, title, description, level, format,
       price_pln, schedule_note, source_url)
join public.places p on p.id = v.place_id
join public.activity_types a on a.name = v.activity;

commit;
