
-- Create enum for organization roles
create type public.organization_role as enum (
  'owner',
  'admin',
  'member'
);

-- Remove old CHECK constraint
alter table public.memberships
drop constraint memberships_role_check;

-- Remove old default
alter table public.memberships
alter column role drop default;

-- Convert role column to enum
alter table public.memberships
alter column role type public.organization_role
using role::public.organization_role;

-- Set new default
alter table public.memberships
alter column role set default 'member';
