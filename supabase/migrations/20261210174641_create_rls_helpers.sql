
-- ============================================
-- 1. Check organization membership
-- ============================================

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
    where m.organization_id = _org_id
      and m.user_id = (select auth.uid())
  );
$$;


-- ============================================
-- 2. Check organization role
-- ============================================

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
    where m.organization_id = _org_id
      and m.user_id = (select auth.uid())
      and m.role = any(_roles)
  );
$$;


-- ============================================
-- 3. Check project membership
-- ============================================

create or replace function public.is_project_member(_project_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.projects p
    join public.memberships m
      on m.organization_id = p.organization_id
    where p.id = _project_id
      and m.user_id = (select auth.uid())
  );
$$;


-- ============================================
-- 4. Restrict function execution
-- ============================================

revoke all on function public.is_org_member(uuid)
  from public, anon;

revoke all on function public.has_org_role(uuid, text[])
  from public, anon;

revoke all on function public.is_project_member(uuid)
  from public, anon;


grant execute on function public.is_org_member(uuid)
  to authenticated;

grant execute on function public.has_org_role(uuid, text[])
  to authenticated;

grant execute on function public.is_project_member(uuid)
  to authenticated;
