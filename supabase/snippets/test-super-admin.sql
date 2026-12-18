begin;
set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  'ALPHA-UUID-HIER',
  true
);

select public.is_super_admin();

rollback;