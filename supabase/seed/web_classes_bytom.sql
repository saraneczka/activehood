-- Zajęcia zebrane ze stron www obiektów: Bytom
-- (tool/web_classes.py z supabase/seed/raw/web_classes_bytom.json)
-- 4 zajęć w 2 obiektach, sprawdzono 2026-12-01.
-- Wymaga migracji 20261202_classes_source.sql.

begin;

delete from public.classes
where source = 'web' and place_id in ('9b36a637-3e34-458b-a845-5208014ae7c9'::uuid, 'b5ff1f86-81e9-4c4e-9a46-98327d5e58e8'::uuid);

insert into public.classes
  (place_id, activity_type_id, title, description, level, format,
   price_pln, schedule_note, is_active, source, source_url, checked_at)
select v.place_id, a.id, v.title, v.description,
       v.level::class_level, v.format::class_format,
       v.price_pln::numeric, v.schedule_note, true, 'web', v.source_url,
       date '2026-12-01'
from (values
  ('9b36a637-3e34-458b-a845-5208014ae7c9'::uuid, 'Stretching', 'Stretching', '55 min, w cenie karnetu.', 'all_levels', 'group', null, null, 'https://wellfitness.pl/silownia/bytom'),
  ('9b36a637-3e34-458b-a845-5208014ae7c9'::uuid, 'Kettlebell', 'Kettlebells', '55 min, w cenie karnetu.', 'all_levels', 'group', null, null, 'https://wellfitness.pl/silownia/bytom'),
  ('9b36a637-3e34-458b-a845-5208014ae7c9'::uuid, 'Body Pump', 'Be Pumpin''', '55 min, w cenie karnetu.', 'all_levels', 'group', null, null, 'https://wellfitness.pl/silownia/bytom'),
  ('b5ff1f86-81e9-4c4e-9a46-98327d5e58e8'::uuid, 'Crossfit / Cross training', 'Crossfit', null, 'all_levels', 'group', null, null, 'https://skarpabytom.pl/')
) as v(place_id, activity, title, description, level, format,
       price_pln, schedule_note, source_url)
join public.places p on p.id = v.place_id
join public.activity_types a on a.name = v.activity;

commit;
