begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '3f882dd3-ea06-4c06-93c0-7f40907819b9',
  true
);

insert into public.tasks (
  project_id,
  title,
  description
)
values (
  '935b9a2b-3c13-486f-9e2c-6a7dc6def473',
  'Unberechtigter Task',
  'Dieser Task darf nicht angelegt werden'
)
returning *;

rollback;