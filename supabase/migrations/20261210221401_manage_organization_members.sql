
-- ==========================================
-- 1. Add organization member
-- ==========================================

create or replace function public.add_organization_member(
  _org_id uuid,
  _user_id uuid,
  _role public.organization_role default 'member'
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  _membership_id uuid;
begin
  -- Check caller permissions
  if not public.has_org_role(
    _org_id,
    array['owner', 'admin']
  ) then
    raise exception 'Insufficient permissions'
      using errcode = '42501';
  end if;

  -- Owner role cannot be assigned here
  if _role = 'owner' then
    raise exception 'Owner role cannot be assigned with this function';
  end if;

  -- Only owners can add admins
  if _role = 'admin'
     and not public.has_org_role(_org_id, array['owner']) then
    raise exception 'Only owners can add admins'
      using errcode = '42501';
  end if;

  -- Check whether user exists
  if not exists (
    select 1
    from public.profiles
    where id = _user_id
  ) then
    raise exception 'User does not exist'
      using errcode = 'P0002';
  end if;

  -- Check for existing membership
  if exists (
    select 1
    from public.memberships
    where organization_id = _org_id
      and user_id = _user_id
  ) then
    raise exception 'User is already a member'
      using errcode = '23505';
  end if;

  insert into public.memberships (
    organization_id,
    user_id,
    role
  )
  values (
    _org_id,
    _user_id,
    _role
  )
  returning id into _membership_id;

  return _membership_id;
end;
$$;


-- ==========================================
-- 2. Update member role
-- ==========================================

create or replace function public.update_member_role(
  _org_id uuid,
  _user_id uuid,
  _role public.organization_role
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- Only owners can change roles
  if not public.has_org_role(_org_id, array['owner']) then
    raise exception 'Only owners can change member roles'
      using errcode = '42501';
  end if;

  -- Owner role cannot be assigned
  if _role = 'owner' then
    raise exception 'Owner role cannot be assigned with this function';
  end if;

  update public.memberships
  set role = _role
  where organization_id = _org_id
    and user_id = _user_id
    and role <> 'owner';

  if not found then
    raise exception 'Membership not found or is owner'
      using errcode = 'P0002';
  end if;
end;
$$;


-- ==========================================
-- 3. Remove organization member
-- ==========================================

create or replace function public.remove_organization_member(
  _org_id uuid,
  _user_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  _target_role public.organization_role;
begin
  -- Check caller permissions
  if not public.has_org_role(
    _org_id,
    array['owner', 'admin']
  ) then
    raise exception 'Insufficient permissions'
      using errcode = '42501';
  end if;

  -- Lock and read target membership
  select role
  into _target_role
  from public.memberships
  where organization_id = _org_id
    and user_id = _user_id
  for update;

  if not found then
    raise exception 'Membership not found'
      using errcode = 'P0002';
  end if;

  -- Owner cannot be removed
  if _target_role = 'owner' then
    raise exception 'Owner cannot be removed';
  end if;

  -- Admins cannot remove other admins
  if _target_role = 'admin'
     and not public.has_org_role(_org_id, array['owner']) then
    raise exception 'Only owners can remove admins'
      using errcode = '42501';
  end if;

  delete from public.memberships
  where organization_id = _org_id
    and user_id = _user_id;
end;
$$;


-- ==========================================
-- Permissions
-- ==========================================

revoke all on function public.add_organization_member(
  uuid, uuid, public.organization_role
) from public, anon;

revoke all on function public.update_member_role(
  uuid, uuid, public.organization_role
) from public, anon;

revoke all on function public.remove_organization_member(
  uuid, uuid
) from public, anon;


grant execute on function public.add_organization_member(
  uuid, uuid, public.organization_role
) to authenticated;

grant execute on function public.update_member_role(
  uuid, uuid, public.organization_role
) to authenticated;

grant execute on function public.remove_organization_member(
  uuid, uuid
) to authenticated;
