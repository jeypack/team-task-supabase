begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  'a5df4b14-8868-472a-a6ed-043d42a353c8',
  true
);

select organization_id, user_id, role
from public.memberships;

rollback;