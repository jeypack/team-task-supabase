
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
      and m.role::text = any(_roles)
  );
$$;

-- Ensure function permissions remain restricted
revoke all on function public.has_org_role(uuid, text[])
from public, anon;

grant execute on function public.has_org_role(uuid, text[])
to authenticated;
