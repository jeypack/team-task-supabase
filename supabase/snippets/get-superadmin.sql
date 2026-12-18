select
  sr.user_id,
  sr.role,
  m.organization_id,
  o.name as organization_name
from public.system_roles sr
left join public.memberships m
  on m.user_id = sr.user_id
left join public.organizations o
  on o.id = m.organization_id
where sr.user_id = '0f9a57b6-c0aa-4160-80b4-288f9aeb44ba';