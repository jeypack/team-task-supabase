begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  'a5df4b14-8868-472a-a6ed-043d42a353c8',
  true
);

select public.remove_organization_member(
  '36cef10f-ddd1-47f3-b81c-687020987771',
  '3f882dd3-ea06-4c06-93c0-7f40907819b9'
);

select user_id, role
from public.memberships
where organization_id = '36cef10f-ddd1-47f3-b81c-687020987771'
  and user_id = '3f882dd3-ea06-4c06-93c0-7f40907819b9';

rollback;