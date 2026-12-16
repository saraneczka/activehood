-- Kategorie z nazwy (tool/osm_common.dart: reguła dla sieci siłowni) dla obiektów
-- z importu Łódź / Lublin / Szczecin / Bydgoszcz (2026-12-16), które nie miały kategorii z tagów.
insert into public.place_categories (place_id, category_id)
select v.place_id::uuid, k.id
from (values
  ('0382c590-4fb8-47d0-83da-d917a735229a', 'fitness'),
  ('0382c590-4fb8-47d0-83da-d917a735229a', 'silownia'),
  ('137c4292-da54-4fdc-9d38-bf2835de6622', 'fitness'),
  ('137c4292-da54-4fdc-9d38-bf2835de6622', 'silownia'),
  ('1be64069-615a-46e5-8337-3b04b8adb186', 'fitness'),
  ('1be64069-615a-46e5-8337-3b04b8adb186', 'silownia'),
  ('3ccab7cd-3d1a-4c29-87fe-503e8f56a12a', 'fitness'),
  ('3ccab7cd-3d1a-4c29-87fe-503e8f56a12a', 'silownia'),
  ('44b61b24-8b98-46a4-b21b-d3ef83ce1dd3', 'fitness'),
  ('44b61b24-8b98-46a4-b21b-d3ef83ce1dd3', 'silownia'),
  ('92150ca8-06be-44a4-a23d-202e1161734c', 'fitness'),
  ('92150ca8-06be-44a4-a23d-202e1161734c', 'silownia'),
  ('e2618b30-56b8-4fc1-83ed-c105bb5d7a16', 'fitness'),
  ('e2618b30-56b8-4fc1-83ed-c105bb5d7a16', 'silownia')
) as v(place_id, slug)
join public.activity_categories k on k.slug = v.slug
on conflict do nothing;
