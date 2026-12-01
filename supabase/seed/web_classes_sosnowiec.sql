-- Zajęcia zebrane ze stron www obiektów: Sosnowiec
-- (tool/web_classes.py z supabase/seed/raw/web_classes_sosnowiec.json)
-- 19 zajęć w 3 obiektach, sprawdzono 2026-12-01.
-- Wymaga migracji 20261202_classes_source.sql.

begin;

delete from public.classes
where source = 'web' and place_id in ('792d73e1-5b66-4243-984d-f2f1073abcba'::uuid, 'c955e091-8b6f-4877-8e5f-1a714fb20499'::uuid, '874d134b-bde7-476f-8b29-0c5bb3532b8e'::uuid);

insert into public.classes
  (place_id, activity_type_id, title, description, level, format,
   price_pln, schedule_note, is_active, source, source_url, checked_at)
select v.place_id, a.id, v.title, v.description,
       v.level::class_level, v.format::class_format,
       v.price_pln::numeric, v.schedule_note, true, 'web', v.source_url,
       date '2026-12-01'
from (values
  ('792d73e1-5b66-4243-984d-f2f1073abcba'::uuid, 'Wspinaczka / bouldering', 'Sekcje wspinaczkowe dla dzieci', 'Od 3. roku życia.', 'all_levels', 'group', null, null, 'https://www.poziom450.pl/'),
  ('792d73e1-5b66-4243-984d-f2f1073abcba'::uuid, 'Wspinaczka / bouldering', 'Sekcje i kursy wspinaczkowe', null, 'all_levels', 'group', null, null, 'https://www.poziom450.pl/'),
  ('792d73e1-5b66-4243-984d-f2f1073abcba'::uuid, 'Wspinaczka / bouldering', 'Szkolenia dla początkujących', null, 'beginner', 'group', null, null, 'https://www.poziom450.pl/'),
  ('c955e091-8b6f-4877-8e5f-1a714fb20499'::uuid, 'Pilates', 'Pilates – trening grupowy', null, 'all_levels', 'group', null, null, 'https://aurastudiososnowiec.pl/'),
  ('c955e091-8b6f-4877-8e5f-1a714fb20499'::uuid, 'Pilates', 'Pilates – trening indywidualny', null, 'all_levels', 'individual', null, null, 'https://aurastudiososnowiec.pl/'),
  ('c955e091-8b6f-4877-8e5f-1a714fb20499'::uuid, 'Pilates', 'Pilates mat', null, 'all_levels', 'group', null, null, 'https://aurastudiososnowiec.pl/'),
  ('c955e091-8b6f-4877-8e5f-1a714fb20499'::uuid, 'Trening funkcjonalny', 'Aura Fit & EMS – trening grupowy', null, 'all_levels', 'group', null, null, 'https://aurastudiososnowiec.pl/'),
  ('c955e091-8b6f-4877-8e5f-1a714fb20499'::uuid, 'Trening personalny', 'Trening indywidualny / EMS', null, 'all_levels', 'individual', null, null, 'https://aurastudiososnowiec.pl/'),
  ('874d134b-bde7-476f-8b29-0c5bb3532b8e'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Joga', null, 'all_levels', 'group', null, null, 'https://gymeltoro.pl/'),
  ('874d134b-bde7-476f-8b29-0c5bb3532b8e'::uuid, 'Zumba', 'Zumba', null, 'all_levels', 'group', null, null, 'https://gymeltoro.pl/'),
  ('874d134b-bde7-476f-8b29-0c5bb3532b8e'::uuid, 'Zajęcia fitness', 'Figura Extra', null, 'all_levels', 'group', null, null, 'https://gymeltoro.pl/'),
  ('874d134b-bde7-476f-8b29-0c5bb3532b8e'::uuid, 'Pilates', 'Pilates', null, 'all_levels', 'group', null, null, 'https://gymeltoro.pl/'),
  ('874d134b-bde7-476f-8b29-0c5bb3532b8e'::uuid, 'Siłownia i trening siłowy', 'Dźwigaj mądrze', null, 'all_levels', 'group', null, null, 'https://gymeltoro.pl/'),
  ('874d134b-bde7-476f-8b29-0c5bb3532b8e'::uuid, 'Trening obwodowy', 'Trening obwodowy', null, 'all_levels', 'group', null, null, 'https://gymeltoro.pl/'),
  ('874d134b-bde7-476f-8b29-0c5bb3532b8e'::uuid, 'Kalistenika', 'Kalistenika', null, 'all_levels', 'group', null, null, 'https://gymeltoro.pl/'),
  ('874d134b-bde7-476f-8b29-0c5bb3532b8e'::uuid, 'Kettlebell', 'Kettle', null, 'all_levels', 'group', null, null, 'https://gymeltoro.pl/'),
  ('874d134b-bde7-476f-8b29-0c5bb3532b8e'::uuid, 'Twerk', 'Twerk', null, 'all_levels', 'group', null, null, 'https://gymeltoro.pl/'),
  ('874d134b-bde7-476f-8b29-0c5bb3532b8e'::uuid, 'Pole dance', 'Pole dance', null, 'all_levels', 'group', null, null, 'https://gymeltoro.pl/'),
  ('874d134b-bde7-476f-8b29-0c5bb3532b8e'::uuid, 'Pole dance', 'Pole dance exotic', null, 'all_levels', 'group', null, null, 'https://gymeltoro.pl/')
) as v(place_id, activity, title, description, level, format,
       price_pln, schedule_note, source_url)
join public.places p on p.id = v.place_id
join public.activity_types a on a.name = v.activity;

commit;
