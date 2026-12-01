-- Zajęcia zebrane ze stron www obiektów: Chorzów
-- (tool/web_classes.py z supabase/seed/raw/web_classes_chorzow.json)
-- 27 zajęć w 3 obiektach, sprawdzono 2026-12-01.
-- Wymaga migracji 20261202_classes_source.sql.

begin;

delete from public.classes
where source = 'web' and place_id in ('75a8bd44-674a-423b-b155-1f64a6fd270c'::uuid, '3bfaf98b-1dcd-4df5-a5c7-28fd4cc0cbcc'::uuid, 'a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid);

insert into public.classes
  (place_id, activity_type_id, title, description, level, format,
   price_pln, schedule_note, is_active, source, source_url, checked_at)
select v.place_id, a.id, v.title, v.description,
       v.level::class_level, v.format::class_format,
       v.price_pln::numeric, v.schedule_note, true, 'web', v.source_url,
       date '2026-12-01'
from (values
  ('75a8bd44-674a-423b-b155-1f64a6fd270c'::uuid, 'Jazz / modern', 'Zespoły contemporary / modern jazz', 'Zespoły reprezentacyjne (Tańcóweczka, Kids, Teens, Junior).', 'all_levels', 'group', null, null, 'https://tancowka-artstudio.pl/'),
  ('75a8bd44-674a-423b-b155-1f64a6fd270c'::uuid, 'Hip-hop', 'Zespoły new age / hip-hop', 'Zespoły reprezentacyjne.', 'all_levels', 'group', null, null, 'https://tancowka-artstudio.pl/'),
  ('75a8bd44-674a-423b-b155-1f64a6fd270c'::uuid, 'Gimnastyka / akrobatyka', 'Akrobatyka – zespoły reprezentacyjne', null, 'all_levels', 'group', null, null, 'https://tancowka-artstudio.pl/'),
  ('75a8bd44-674a-423b-b155-1f64a6fd270c'::uuid, 'Gimnastyka / akrobatyka', 'Gimnastyka Smyka / Akro Baby / Akro Mini', '3–5 lat.', 'all_levels', 'group', null, null, 'https://tancowka-artstudio.pl/'),
  ('75a8bd44-674a-423b-b155-1f64a6fd270c'::uuid, 'Gimnastyka / akrobatyka', 'Akro Kids / Akro Skrzaty', '6–9 lat.', 'all_levels', 'group', null, null, 'https://tancowka-artstudio.pl/'),
  ('75a8bd44-674a-423b-b155-1f64a6fd270c'::uuid, 'Gimnastyka / akrobatyka', 'Akro Junior', '9–12 lat.', 'all_levels', 'group', null, null, 'https://tancowka-artstudio.pl/'),
  ('75a8bd44-674a-423b-b155-1f64a6fd270c'::uuid, 'Balet / Barre', 'Baby Balet / Mini Balet', '3–5 lat.', 'all_levels', 'group', null, null, 'https://tancowka-artstudio.pl/'),
  ('75a8bd44-674a-423b-b155-1f64a6fd270c'::uuid, 'Jazz / modern', 'Modern dzieci', '6–10 lat.', 'all_levels', 'group', null, null, 'https://tancowka-artstudio.pl/'),
  ('75a8bd44-674a-423b-b155-1f64a6fd270c'::uuid, 'Jazz / modern', 'Modern 11+', 'Od 11 lat.', 'all_levels', 'group', null, null, 'https://tancowka-artstudio.pl/'),
  ('75a8bd44-674a-423b-b155-1f64a6fd270c'::uuid, 'Hip-hop', 'Hip-hop Kids', '6–10 lat.', 'all_levels', 'group', null, null, 'https://tancowka-artstudio.pl/'),
  ('75a8bd44-674a-423b-b155-1f64a6fd270c'::uuid, 'Hip-hop', 'Hip-hop Junior', 'Od 11 lat.', 'all_levels', 'group', null, null, 'https://tancowka-artstudio.pl/'),
  ('3bfaf98b-1dcd-4df5-a5c7-28fd4cc0cbcc'::uuid, 'Trening funkcjonalny', 'Młodzież – zajęcia ogólnorozwojowe', 'Od 11 lat.', 'all_levels', 'group', null, null, 'https://sbody.pl/'),
  ('3bfaf98b-1dcd-4df5-a5c7-28fd4cc0cbcc'::uuid, 'Trening funkcjonalny', 'Dorośli – Sprawność i zdrowie', 'Dla początkujących, wracających po przerwie, seniorów 60+ i osób po urazach; także indywidualnie.', 'beginner', 'group', null, null, 'https://sbody.pl/'),
  ('3bfaf98b-1dcd-4df5-a5c7-28fd4cc0cbcc'::uuid, 'Trening funkcjonalny', 'Dorośli – Forma i Sport', 'Dla osób z doświadczeniem treningowym; także indywidualnie.', 'advanced', 'group', null, null, 'https://sbody.pl/'),
  ('a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid, 'Tabata', 'Tabata', null, 'all_levels', 'group', null, null, 'https://cityfit.pl/kluby/chorzow-aks/'),
  ('a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid, 'Zumba', 'Zumba', null, 'all_levels', 'group', null, null, 'https://cityfit.pl/kluby/chorzow-aks/'),
  ('a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid, 'Cardio', 'Cardio & Shape', null, 'all_levels', 'group', null, null, 'https://cityfit.pl/kluby/chorzow-aks/'),
  ('a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid, 'TRX', 'TRX', null, 'all_levels', 'group', null, null, 'https://cityfit.pl/kluby/chorzow-aks/'),
  ('a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid, 'Zajęcia fitness', 'TBC', null, 'all_levels', 'group', null, null, 'https://cityfit.pl/kluby/chorzow-aks/'),
  ('a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid, 'Stretching', 'Stretching', null, 'all_levels', 'group', null, null, 'https://cityfit.pl/kluby/chorzow-aks/'),
  ('a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid, 'Pilates', 'Pilates', null, 'all_levels', 'group', null, null, 'https://cityfit.pl/kluby/chorzow-aks/'),
  ('a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid, 'Zdrowy kręgosłup', 'Zdrowy kręgosłup', null, 'all_levels', 'group', null, null, 'https://cityfit.pl/kluby/chorzow-aks/'),
  ('a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid, 'Crossfit / Cross training', 'City Cross', null, 'all_levels', 'group', null, null, 'https://cityfit.pl/kluby/chorzow-aks/'),
  ('a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid, 'Trening funkcjonalny', 'HYROX', null, 'all_levels', 'group', null, null, 'https://cityfit.pl/kluby/chorzow-aks/'),
  ('a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid, 'ABT (brzuch, uda, pośladki)', 'Brazylijskie pośladki', null, 'all_levels', 'group', null, null, 'https://cityfit.pl/kluby/chorzow-aks/'),
  ('a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid, 'Trening obwodowy', 'Trening obwodowy', null, 'all_levels', 'group', null, null, 'https://cityfit.pl/kluby/chorzow-aks/'),
  ('a29d4900-7682-4f26-8635-c4f710d6e20f'::uuid, 'Fat burning', 'Fat Burning', null, 'all_levels', 'group', null, null, 'https://cityfit.pl/kluby/chorzow-aks/')
) as v(place_id, activity, title, description, level, format,
       price_pln, schedule_note, source_url)
join public.places p on p.id = v.place_id
join public.activity_types a on a.name = v.activity;

commit;
