begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '0f9a57b6-c0aa-4160-80b4-288f9aeb44ba',
  true
);

select *
from public.admin_find_user_by_email('alpha@test.local');

rollback;