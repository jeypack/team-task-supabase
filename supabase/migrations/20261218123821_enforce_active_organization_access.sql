
-- 1. Prüfen, ob Benutzer aktives Organisationsmitglied ist
create or replace function public.is_org_member(_org_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.memberships m
    join public.organizations o
      on o.id = m.organization_id
    where m.organization_id = _org_id
      and m.user_id = (select auth.uid())
      and o.status = 'active'
  );
$$;


-- 2. Prüfen, ob Benutzer eine bestimmte Rolle
--    in einer aktiven Organisation besitzt
create or replace function public.has_org_role(
  _org_id uuid,
  _roles text[]
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.memberships m
    join public.organizations o
      on o.id = m.organization_id
    where m.organization_id = _org_id
      and m.user_id = (select auth.uid())
      and m.role::text = any(_roles)
      and o.status = 'active'
  );
$$;


-- 3. Prüfen, ob Benutzer Mitglied der Organisation
--    eines Projekts ist
create or replace function public.is_project_member(
  _project_id uuid
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.projects p
    join public.organizations o
      on o.id = p.organization_id
    join public.memberships m
      on m.organization_id = p.organization_id
    where p.id = _project_id
      and m.user_id = (select auth.uid())
      and o.status = 'active'
  );
$$;


-- 4. Prüfen, ob ein Task-Assignee Mitglied
--    der aktiven Projektorganisation ist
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
      join public.organizations o
        on o.id = p.organization_id
      join public.memberships m
        on m.organization_id = p.organization_id
      where p.id = _project_id
        and m.user_id = _assigned_to
        and o.status = 'active'
    );
$$;


-- Berechtigungen sicherstellen
revoke all on function public.is_org_member(uuid)
from public, anon;
grant execute on function public.is_org_member(uuid)
to authenticated;

revoke all on function public.has_org_role(uuid, text[])
from public, anon;
grant execute on function public.has_org_role(uuid, text[])
to authenticated;

revoke all on function public.is_project_member(uuid)
from public, anon;
grant execute on function public.is_project_member(uuid)
to authenticated;

revoke all on function public.is_valid_task_assignee(uuid, uuid)
from public, anon;
grant execute on function public.is_valid_task_assignee(uuid, uuid)
to authenticated;
