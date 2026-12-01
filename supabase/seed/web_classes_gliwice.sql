-- Zajęcia zebrane ze stron www obiektów: Gliwice
-- (tool/web_classes.py z supabase/seed/raw/web_classes_gliwice.json)
-- 56 zajęć w 7 obiektach, sprawdzono 2026-12-01.
-- Wymaga migracji 20261202_classes_source.sql.

begin;

delete from public.classes
where source = 'web' and place_id in ('2c6818ac-0244-45d8-9df9-096a2be16b63'::uuid, 'ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, '25f2ca82-35bd-4443-ae1a-c17be5812b5a'::uuid, '9251e41b-20c4-41ec-87eb-e6c1c2ec7a3c'::uuid, '8ab14ee7-9336-46db-8260-6a2df560809a'::uuid, 'dc7a70da-b0ad-4ed2-8109-db8cd4c8f80f'::uuid, '59094311-bb96-470c-bc4a-e569b5284e72'::uuid);

insert into public.classes
  (place_id, activity_type_id, title, description, level, format,
   price_pln, schedule_note, is_active, source, source_url, checked_at)
select v.place_id, a.id, v.title, v.description,
       v.level::class_level, v.format::class_format,
       v.price_pln::numeric, v.schedule_note, true, 'web', v.source_url,
       date '2026-12-01'
from (values
  ('2c6818ac-0244-45d8-9df9-096a2be16b63'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Joga Poranna', 'Grupa mieszana.', 'all_levels', 'group', null, 'pon i pt 8:15–9:30', 'https://joga-gliwice.eu/'),
  ('2c6818ac-0244-45d8-9df9-096a2be16b63'::uuid, 'Medytacja', 'Medytacja', null, 'all_levels', 'group', null, 'pon 17:00–17:45', 'https://joga-gliwice.eu/'),
  ('2c6818ac-0244-45d8-9df9-096a2be16b63'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Joga Ashtanga od podstaw', null, 'beginner', 'group', null, 'pon 18:00–19:15', 'https://joga-gliwice.eu/'),
  ('2c6818ac-0244-45d8-9df9-096a2be16b63'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Vinyasa wzmacniająca', null, 'all_levels', 'group', null, 'pon i śr 19:30–20:45', 'https://joga-gliwice.eu/'),
  ('2c6818ac-0244-45d8-9df9-096a2be16b63'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Zdrowy Kręgosłup', null, 'all_levels', 'group', null, 'wt 18:00–19:15', 'https://joga-gliwice.eu/'),
  ('2c6818ac-0244-45d8-9df9-096a2be16b63'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Joga dla początkujących', null, 'beginner', 'group', null, 'wt i czw 19:30–20:45, pt 17:00–18:15', 'https://joga-gliwice.eu/'),
  ('2c6818ac-0244-45d8-9df9-096a2be16b63'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Joga Hormonalna', null, 'all_levels', 'group', null, 'śr 8:15–9:30', 'https://joga-gliwice.eu/'),
  ('2c6818ac-0244-45d8-9df9-096a2be16b63'::uuid, 'Medytacja', 'Joga Nidra', null, 'all_levels', 'group', null, 'śr 17:00–17:45', 'https://joga-gliwice.eu/'),
  ('2c6818ac-0244-45d8-9df9-096a2be16b63'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Joga od podstaw', null, 'beginner', 'group', null, 'śr 18:00–19:15', 'https://joga-gliwice.eu/'),
  ('2c6818ac-0244-45d8-9df9-096a2be16b63'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Joga Ashtanga', null, 'all_levels', 'group', null, 'czw 18:00–19:15', 'https://joga-gliwice.eu/'),
  ('2c6818ac-0244-45d8-9df9-096a2be16b63'::uuid, 'Joga w hamakach (aerial yoga)', 'Joga w chustach', null, 'all_levels', 'group', null, 'sob', 'https://joga-gliwice.eu/'),
  ('2c6818ac-0244-45d8-9df9-096a2be16b63'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Zajęcia indywidualne', null, 'all_levels', 'individual', 200, null, 'https://joga-gliwice.eu/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Gimnastyka / akrobatyka', 'Akrobatyka (dzieci i młodzież)', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Hip-hop', 'Hip-hop (dzieci, młodzież, dorośli)', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Hip-hop', 'Break dance (dzieci)', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Jazz / modern', 'Taniec nowoczesny i współczesny (dzieci, młodzież)', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Balet / Barre', 'Balet (dzieci)', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Zajęcia dla dzieci', 'Maluszki', 'Zajęcia dla najmłodszych.', 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Hip-hop', 'K-pop (młodzież)', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Hip-hop', 'Popping (młodzież)', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Taniec towarzyski', 'Party dance / taniec użytkowy', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Zumba', 'Zumba', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Salsa / bachata', 'Salsa', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Salsa / bachata', 'Bachata solo', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Taniec towarzyski', 'Latino', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Joga', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Pilates', 'Pilates', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'High heels', 'High Heels', null, 'all_levels', 'group', null, null, 'https://lets-dance.pl/'),
  ('ed4dc1a9-f164-46a8-a843-aef09b653d1e'::uuid, 'Taniec towarzyski', 'Pierwszy taniec', null, 'all_levels', 'individual', null, null, 'https://lets-dance.pl/'),
  ('25f2ca82-35bd-4443-ae1a-c17be5812b5a'::uuid, 'Pole dance', 'Pole dance', null, 'all_levels', 'group', null, null, 'http://www.fitwizja.pl/'),
  ('25f2ca82-35bd-4443-ae1a-c17be5812b5a'::uuid, 'Pole dance', 'Exotic', null, 'all_levels', 'group', null, null, 'http://www.fitwizja.pl/'),
  ('25f2ca82-35bd-4443-ae1a-c17be5812b5a'::uuid, 'Pilates', 'Pilates', null, 'all_levels', 'group', null, null, 'http://www.fitwizja.pl/'),
  ('25f2ca82-35bd-4443-ae1a-c17be5812b5a'::uuid, 'Stretching', 'Stretching', null, 'all_levels', 'group', null, null, 'http://www.fitwizja.pl/'),
  ('25f2ca82-35bd-4443-ae1a-c17be5812b5a'::uuid, 'Aerial (szarfy, koło)', 'Aerial hoop', null, 'all_levels', 'group', null, null, 'http://www.fitwizja.pl/'),
  ('25f2ca82-35bd-4443-ae1a-c17be5812b5a'::uuid, 'Joga w hamakach (aerial yoga)', 'Aerial joga', null, 'all_levels', 'group', null, null, 'http://www.fitwizja.pl/'),
  ('9251e41b-20c4-41ec-87eb-e6c1c2ec7a3c'::uuid, 'Wspinaczka / bouldering', 'Sekcje wspinaczkowe dla dzieci i dorosłych', 'Niewielkie grupy, zajęcia 2 h (najmłodsi 1 h).', 'all_levels', 'group', null, null, 'https://chwyciarnia.pl/'),
  ('9251e41b-20c4-41ec-87eb-e6c1c2ec7a3c'::uuid, 'Wspinaczka / bouldering', 'Zajęcia indywidualne z instruktorem', null, 'all_levels', 'individual', null, null, 'https://chwyciarnia.pl/'),
  ('9251e41b-20c4-41ec-87eb-e6c1c2ec7a3c'::uuid, 'Wspinaczka / bouldering', 'Kursy wspinaczkowe', null, 'all_levels', 'group', null, null, 'https://chwyciarnia.pl/'),
  ('9251e41b-20c4-41ec-87eb-e6c1c2ec7a3c'::uuid, 'Wspinaczka / bouldering', 'Szkolenie z asekuracji', null, 'all_levels', 'group', null, null, 'https://chwyciarnia.pl/'),
  ('9251e41b-20c4-41ec-87eb-e6c1c2ec7a3c'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Joga dla wspinaczy', null, 'all_levels', 'group', null, null, 'https://chwyciarnia.pl/'),
  ('8ab14ee7-9336-46db-8260-6a2df560809a'::uuid, 'Stretching', 'Stretching', '55 min, w cenie karnetu.', 'all_levels', 'group', null, null, 'https://wellfitness.pl/silownia/gliwice/kolberga'),
  ('8ab14ee7-9336-46db-8260-6a2df560809a'::uuid, 'Zumba', 'Zumba', '55 min, w cenie karnetu.', 'all_levels', 'group', null, null, 'https://wellfitness.pl/silownia/gliwice/kolberga'),
  ('8ab14ee7-9336-46db-8260-6a2df560809a'::uuid, 'Zajęcia fitness', 'Be Healthy', '55 min, w cenie karnetu.', 'all_levels', 'group', null, null, 'https://wellfitness.pl/silownia/gliwice/kolberga'),
  ('8ab14ee7-9336-46db-8260-6a2df560809a'::uuid, 'ABT (brzuch, uda, pośladki)', 'Mocny brzuch', '55 min, w cenie karnetu.', 'all_levels', 'group', null, null, 'https://wellfitness.pl/silownia/gliwice/kolberga'),
  ('dc7a70da-b0ad-4ed2-8109-db8cd4c8f80f'::uuid, 'Trening obwodowy', 'Trening obwodowy', null, 'all_levels', 'group', null, null, 'https://open-sport.club/'),
  ('dc7a70da-b0ad-4ed2-8109-db8cd4c8f80f'::uuid, 'Zumba', 'Zumba', null, 'all_levels', 'group', null, null, 'https://open-sport.club/'),
  ('dc7a70da-b0ad-4ed2-8109-db8cd4c8f80f'::uuid, 'ABT (brzuch, uda, pośladki)', 'Płaski brzuch', null, 'all_levels', 'group', null, null, 'https://open-sport.club/'),
  ('dc7a70da-b0ad-4ed2-8109-db8cd4c8f80f'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Joga', null, 'all_levels', 'group', null, null, 'https://open-sport.club/'),
  ('dc7a70da-b0ad-4ed2-8109-db8cd4c8f80f'::uuid, 'Zdrowy kręgosłup', 'Zdrowy kręgosłup', null, 'all_levels', 'group', null, null, 'https://open-sport.club/'),
  ('dc7a70da-b0ad-4ed2-8109-db8cd4c8f80f'::uuid, 'Fat burning', 'Turbo spalanie', null, 'all_levels', 'group', null, null, 'https://open-sport.club/'),
  ('dc7a70da-b0ad-4ed2-8109-db8cd4c8f80f'::uuid, 'Tabata', 'Tabata', null, 'all_levels', 'group', null, null, 'https://open-sport.club/'),
  ('59094311-bb96-470c-bc4a-e569b5284e72'::uuid, 'Aqua aerobik', 'Aqua Aerobic', null, 'all_levels', 'group', null, null, 'http://www.jasna31.pl'),
  ('59094311-bb96-470c-bc4a-e569b5284e72'::uuid, 'Zajęcia fitness', 'Fitness', null, 'all_levels', 'group', null, null, 'http://www.jasna31.pl'),
  ('59094311-bb96-470c-bc4a-e569b5284e72'::uuid, 'Joga (hatha, vinyasa, ashtanga, yin, power)', 'Joga', null, 'all_levels', 'group', null, null, 'http://www.jasna31.pl'),
  ('59094311-bb96-470c-bc4a-e569b5284e72'::uuid, 'Judo', 'Judo', null, 'all_levels', 'group', null, null, 'http://www.jasna31.pl'),
  ('59094311-bb96-470c-bc4a-e569b5284e72'::uuid, 'Wing Chun', 'Wing Chun', null, 'all_levels', 'group', null, null, 'http://www.jasna31.pl')
) as v(place_id, activity, title, description, level, format,
       price_pln, schedule_note, source_url)
join public.places p on p.id = v.place_id
join public.activity_types a on a.name = v.activity;

commit;
