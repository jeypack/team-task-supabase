begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '67df98a2-4d37-4a78-82b4-cd9eddc68948',
  true
);

select *
from public.admin_find_user_by_email('beta@test.local');

rollback;