
create or replace function public.admin_list_organizations()
returns table (
  organization_id uuid,
  organization_name text,
  organization_status public.organization_status,
  created_at timestamptz,
  owner_user_id uuid,
  owner_display_name text,
  owner_email text
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  -- Nur Super-Admins dürfen die Kundenübersicht abrufen
  if not public.is_super_admin() then
    raise exception 'Permission denied: super_admin required.'
      using errcode = '42501';
  end if;

  return query
    select
      o.id,
      o.name,
      o.status,
      o.created_at,
      p.id,
      p.display_name,
      u.email::text
    from public.organizations o
    left join public.memberships m
      on m.organization_id = o.id
      and m.role = 'owner'
    left join public.profiles p
      on p.id = m.user_id
    left join auth.users u
      on u.id = p.id
    order by o.created_at desc;
end;
$$;

revoke all on function public.admin_list_organizations()
from public, anon;

grant execute on function public.admin_list_organizations()
to authenticated;
