begin;
set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '67df98a2-4d37-4a78-82b4-cd9eddc68948',
  true
);

select id, name
from public.organizations;

rollback;