begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  'a5df4b14-8868-472a-a6ed-043d42a353c8',
  true
);

insert into public.projects (
  organization_id,
  name,
  description
)
values (
  '2e0ff698-d588-47d5-a4ca-970d80dc2bfd',
  'App Entwicklung',
  'Neues Projekt für Team Beta'
)
returning *;

commit;