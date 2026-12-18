create type public.organization_status as enum (
  'active',
  'suspended',
  'archived'
);

alter table public.organizations
add column status public.organization_status
not null default 'active';