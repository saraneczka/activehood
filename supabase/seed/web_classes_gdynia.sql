-- Zajęcia zebrane ze stron www obiektów: Gdynia
-- (tool/web_classes.py z supabase/seed/raw/web_classes_gdynia.json)
-- 24 zajęć w 4 obiektach, sprawdzono 2026-12-01.
-- Wymaga migracji 20261202_classes_source.sql.

begin;

delete from public.classes
where source = 'web' and place_id in ('9c636f1b-22d6-435f-8a11-2c7951bccfba'::uuid, 'ba9f8688-0365-4764-9960-43e32891528b'::uuid, '2ae0e892-36db-403d-891a-74f1fb7214a6'::uuid, 'f6621369-4f07-46da-8212-20dbbad067ff'::uuid);

insert into public.classes
  (place_id, activity_type_id, title, description, level, format,
   price_pln, schedule_note, is_active, source, source_url, checked_at)
select v.place_id, a.id, v.title, v.description,
       v.level::class_level, v.format::class_format,
       v.price_pln::numeric, v.schedule_note, true, 'web', v.source_url,
       date '2026-12-01'
from (values
  ('9c636f1b-22d6-435f-8a11-2c7951bccfba'::uuid, 'Taniec towarzyski', 'Kurs tańca towarzyskiego', null, 'all_levels', 'group', null, null, 'https://centrumtancaszczepan.pl/'),
  ('9c636f1b-22d6-435f-8a11-2c7951bccfba'::uuid, 'Taniec towarzyski', 'Kurs tańca dla całkowicie początkujących', null, 'beginner', 'group', null, null, 'https://centrumtancaszczepan.pl/'),
  ('9c636f1b-22d6-435f-8a11-2c7951bccfba'::uuid, 'Taniec towarzyski', 'Pierwszy taniec weselny', null, 'all_levels', 'individual', null, null, 'https://centrumtancaszczepan.pl/'),
  ('9c636f1b-22d6-435f-8a11-2c7951bccfba'::uuid, 'Taniec towarzyski', 'Indywidualna nauka tańca', null, 'all_levels', 'individual', null, null, 'https://centrumtancaszczepan.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Trening personalny', 'Trening personalny', null, 'all_levels', 'individual', null, null, 'https://upgradegdynia.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Kickboxing', 'Ladies'' Fight Club', 'Małe grupy.', 'all_levels', 'group', null, null, 'https://upgradegdynia.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Kickboxing', 'Gentlemen''s Fight Club', 'Małe grupy.', 'all_levels', 'group', null, null, 'https://upgradegdynia.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Trening funkcjonalny', 'Trening motoryczny', null, 'all_levels', 'group', null, null, 'https://upgradegdynia.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Trening funkcjonalny', 'Athletic Movement', null, 'all_levels', 'group', null, null, 'https://upgradegdynia.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Kalistenika', 'Kalistenika', null, 'all_levels', 'group', null, null, 'https://upgradegdynia.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Zajęcia fitness', 'Fit Mama', null, 'all_levels', 'group', null, null, 'https://upgradegdynia.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Krav Maga', 'Krav Maga', null, 'all_levels', 'group', null, null, 'https://upgradegdynia.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Samoobrona', 'Samoobrona', null, 'all_levels', 'group', null, null, 'https://upgradegdynia.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Brazylijskie jiu-jitsu (BJJ)', 'BJJ No-Gi dla dzieci', 'Dzieci i młodzież.', 'all_levels', 'group', null, null, 'https://upgradegdynia.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Taekwondo', 'Taekwondo', 'Dzieci i młodzież.', 'all_levels', 'group', null, null, 'https://upgradegdynia.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Krav Maga', 'Krav Maga Kids', 'Dzieci i młodzież.', 'all_levels', 'group', null, null, 'https://upgradegdynia.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Trening funkcjonalny', 'Gym Junior', 'Dzieci i młodzież.', 'all_levels', 'group', null, null, 'https://upgradegdynia.pl/'),
  ('ba9f8688-0365-4764-9960-43e32891528b'::uuid, 'Boks', 'Boks dla dzieci i młodzieży', null, 'all_levels', 'group', null, null, 'https://upgradegdynia.pl/'),
  ('2ae0e892-36db-403d-891a-74f1fb7214a6'::uuid, 'Brazylijskie jiu-jitsu (BJJ)', 'Gracie Jiu-Jitsu', 'Sekcje Fundamentals i Mastery.', 'all_levels', 'group', null, null, 'https://www.vataha.pl/'),
  ('2ae0e892-36db-403d-891a-74f1fb7214a6'::uuid, 'Muay Thai', 'Muay Thai', null, 'all_levels', 'individual', null, null, 'https://www.vataha.pl/'),
  ('2ae0e892-36db-403d-891a-74f1fb7214a6'::uuid, 'Kali / Escrima', 'Kalis Ilustrisimo', null, 'all_levels', 'individual', null, null, 'https://www.vataha.pl/'),
  ('f6621369-4f07-46da-8212-20dbbad067ff'::uuid, 'Crossfit / Cross training', 'Cross training', null, 'all_levels', 'group', null, null, 'https://avanportgdynia.pl/'),
  ('f6621369-4f07-46da-8212-20dbbad067ff'::uuid, 'Brazylijskie jiu-jitsu (BJJ)', 'BJJ', null, 'all_levels', 'group', null, null, 'https://avanportgdynia.pl/'),
  ('f6621369-4f07-46da-8212-20dbbad067ff'::uuid, 'Trening personalny', 'Trening personalny', null, 'all_levels', 'individual', null, null, 'https://avanportgdynia.pl/')
) as v(place_id, activity, title, description, level, format,
       price_pln, schedule_note, source_url)
join public.places p on p.id = v.place_id
join public.activity_types a on a.name = v.activity;

commit;
