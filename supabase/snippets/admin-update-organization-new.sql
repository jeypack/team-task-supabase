begin;

-- Super-Admin simulieren
set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '0f9a57b6-c0aa-4160-80b4-288f9aeb44ba',
  true
);

-- Berechtigung kontrollieren
select public.is_super_admin();

-- Organisation aktualisieren
select public.admin_update_organization(
  '7989813f-5602-4988-b86b-2811ad75933c',
  'Meal Planner Org geändert',
  'suspended'::public.organization_status
);

-- Ergebnis kontrollieren
select id, name, status
from public.organizations
where id = '7989813f-5602-4988-b86b-2811ad75933c';

rollback;