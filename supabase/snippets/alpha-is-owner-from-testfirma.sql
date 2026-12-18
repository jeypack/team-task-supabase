select
  o.id as organization_id,
  o.name,
  p.id as owner_id,
  p.display_name,
  m.role
from public.organizations o
join public.memberships m
  on m.organization_id = o.id
join public.profiles p
  on p.id = m.user_id
where o.id = '99b43aa4-d9f6-4ab7-b929-b19119366fad';