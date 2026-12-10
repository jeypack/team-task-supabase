-- Prüft, ob der zugewiesene Benutzer
-- Mitglied derselben Organisation ist wie das Projekt.
create or replace function public.is_valid_task_assignee(
  _project_id uuid,
  _assigned_to uuid
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    _assigned_to is null
    or exists (
      select 1
      from public.projects p
      join public.memberships m
        on m.organization_id = p.organization_id
      where p.id = _project_id
        and m.user_id = _assigned_to
    );
$$;

revoke all on function public.is_valid_task_assignee(uuid, uuid)
from public, anon;

grant execute on function public.is_valid_task_assignee(uuid, uuid)
to authenticated;


-- INSERT-Policy ersetzen
drop policy "Members can create tasks"
on public.tasks;

create policy "Members can create tasks"
on public.tasks
for insert
to authenticated
with check (
  public.is_project_member(project_id)
  and public.is_valid_task_assignee(project_id, assigned_to)
);


-- UPDATE-Policy ersetzen
drop policy "Members can update tasks"
on public.tasks;

create policy "Members can update tasks"
on public.tasks
for update
to authenticated
using (
  public.is_project_member(project_id)
)
with check (
  public.is_project_member(project_id)
  and public.is_valid_task_assignee(project_id, assigned_to)
);