
-- ============================================
-- 1. PROFILES
-- Benutzer darf sein eigenes Profil lesen
-- und bearbeiten.
-- ============================================

create policy "Users can view own profile"
on public.profiles
for select
to authenticated
using (id = (select auth.uid()));

create policy "Users can update own profile"
on public.profiles
for update
to authenticated
using (id = (select auth.uid()))
with check (id = (select auth.uid()));


-- ============================================
-- 2. ORGANIZATIONS
-- Mitglieder dürfen ihre Organisation sehen.
-- Owner und Admin dürfen sie bearbeiten.
-- ============================================

create policy "Members can view organizations"
on public.organizations
for select
to authenticated
using (public.is_org_member(id));

create policy "Owners and admins can update organizations"
on public.organizations
for update
to authenticated
using (
  public.has_org_role(id, array['owner', 'admin'])
)
with check (
  public.has_org_role(id, array['owner', 'admin'])
);


-- ============================================
-- 3. MEMBERSHIPS
-- Mitglieder dürfen alle Mitgliedschaften
-- ihrer Organisation sehen.
-- Schreibzugriffe zunächst nur über
-- kontrollierte Datenbankfunktionen.
-- ============================================

create policy "Members can view memberships"
on public.memberships
for select
to authenticated
using (public.is_org_member(organization_id));


-- ============================================
-- 4. PROJECTS
-- Alle Mitglieder dürfen Projekte sehen
-- und neue Projekte erstellen.
-- Owner und Admin dürfen bearbeiten/löschen.
-- ============================================

create policy "Members can view projects"
on public.projects
for select
to authenticated
using (public.is_org_member(organization_id));

create policy "Members can create projects"
on public.projects
for insert
to authenticated
with check (public.is_org_member(organization_id));

create policy "Owners and admins can update projects"
on public.projects
for update
to authenticated
using (
  public.has_org_role(organization_id, array['owner', 'admin'])
)
with check (
  public.has_org_role(organization_id, array['owner', 'admin'])
);

create policy "Owners and admins can delete projects"
on public.projects
for delete
to authenticated
using (
  public.has_org_role(organization_id, array['owner', 'admin'])
);


-- ============================================
-- 5. TASKS
-- Alle Mitglieder dürfen Aufgaben sehen,
-- erstellen und bearbeiten.
-- Owner und Admin dürfen Aufgaben löschen.
-- ============================================

create policy "Members can view tasks"
on public.tasks
for select
to authenticated
using (public.is_project_member(project_id));

create policy "Members can create tasks"
on public.tasks
for insert
to authenticated
with check (public.is_project_member(project_id));

create policy "Members can update tasks"
on public.tasks
for update
to authenticated
using (public.is_project_member(project_id))
with check (public.is_project_member(project_id));

create policy "Owners and admins can delete tasks"
on public.tasks
for delete
to authenticated
using (
  exists (
    select 1
    from public.projects p
    where p.id = tasks.project_id
      and public.has_org_role(
        p.organization_id,
        array['owner', 'admin']
      )
  )
);


-- ============================================
-- 6. CREATE ORGANIZATION
-- Erzeugt eine Organisation und weist
-- den angemeldeten Benutzer als Owner zu.
-- ============================================

create or replace function public.create_organization(_name text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  _user_id uuid;
  _org_id uuid;
begin
  _user_id := auth.uid();

  if _user_id is null then
    raise exception 'Authentication required';
  end if;

  if _name is null or length(trim(_name)) = 0 then
    raise exception 'Organization name is required';
  end if;

  insert into public.organizations (name)
  values (trim(_name))
  returning id into _org_id;

  insert into public.memberships (
    user_id,
    organization_id,
    role
  )
  values (
    _user_id,
    _org_id,
    'owner'
  );

  return _org_id;
end;
$$;

revoke all on function public.create_organization(text)
  from public, anon;

grant execute on function public.create_organization(text)
  to authenticated;
