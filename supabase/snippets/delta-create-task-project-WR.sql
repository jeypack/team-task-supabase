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
  assigned_to,
  due_date
)
values (
  '9f3221d6-ff34-4285-9634-c8bf7ce8bd17',
  'Startseite gestalten',
  'Entwurf und Umsetzung der neuen Startseite',
  '3f882dd3-ea06-4c06-93c0-7f40907819b9',
  '2026-12-20'
)
returning *;

commit;