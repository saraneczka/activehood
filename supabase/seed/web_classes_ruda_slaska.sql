-- Zajęcia zebrane ze stron www obiektów: Ruda Śląska
-- (tool/web_classes.py z supabase/seed/raw/web_classes_ruda_slaska.json)
-- 1 zajęć w 1 obiektach, sprawdzono 2026-12-01.
-- Wymaga migracji 20261202_classes_source.sql.

begin;

delete from public.classes
where source = 'web' and place_id in ('1759551f-3f52-4138-baa4-54a534cc2968'::uuid);

insert into public.classes
  (place_id, activity_type_id, title, description, level, format,
   price_pln, schedule_note, is_active, source, source_url, checked_at)
select v.place_id, a.id, v.title, v.description,
       v.level::class_level, v.format::class_format,
       v.price_pln::numeric, v.schedule_note, true, 'web', v.source_url,
       date '2026-12-01'
from (values
  ('1759551f-3f52-4138-baa4-54a534cc2968'::uuid, 'Zajęcia fitness', 'Trening grupowy dla kobiet', 'Grupy do 6 osób.', 'all_levels', 'group', null, null, 'https://studio.treningdlakobiet.pl/')
) as v(place_id, activity, title, description, level, format,
       price_pln, schedule_note, source_url)
join public.places p on p.id = v.place_id
join public.activity_types a on a.name = v.activity;

commit;
