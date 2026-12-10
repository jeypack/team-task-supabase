begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '67df98a2-4d37-4a78-82b4-cd9eddc68948',
  true
);

insert into public.projects (
  organization_id,
  name,
  description
)
values (
  '2e0ff698-d588-47d5-a4ca-970d80dc2bfd',
  'Unberechtigter Zugriff',
  'Dieser Eintrag darf nicht entstehen'
);

rollback;