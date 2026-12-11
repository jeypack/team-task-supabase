begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '67df98a2-4d37-4a78-82b4-cd9eddc68948',
  true
);

select public.remove_organization_member(
  '36cef10f-ddd1-47f3-b81c-687020987771',
  '9bd0e5b6-aa5e-4f75-886d-9e708d2e6790'
);

select user_id, role
from public.memberships
where organization_id = '36cef10f-ddd1-47f3-b81c-687020987771'
  and user_id = '9bd0e5b6-aa5e-4f75-886d-9e708d2e6790';

rollback;