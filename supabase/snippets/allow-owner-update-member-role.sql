begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '67df98a2-4d37-4a78-82b4-cd9eddc68948',
  true
);

select public.update_member_role(
  '36cef10f-ddd1-47f3-b81c-687020987771',
  '3f882dd3-ea06-4c06-93c0-7f40907819b9',
  'admin'
);

select user_id, role
from public.memberships
where organization_id = '36cef10f-ddd1-47f3-b81c-687020987771'
  and user_id = '3f882dd3-ea06-4c06-93c0-7f40907819b9';

rollback;