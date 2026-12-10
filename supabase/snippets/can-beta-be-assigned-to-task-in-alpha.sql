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
  description,
  assigned_to
)
values (
  '9f3221d6-ff34-4285-9634-c8bf7ce8bd17',
  'Test fremde Zuweisung',
  'Darf Beta einem Task in Alpha zugewiesen werden?',
  'a5df4b14-8868-472a-a6ed-043d42a353c8'
)
returning *;

rollback;