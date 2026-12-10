
-- ============================================
-- 1. PROFILES
-- Verknüpfung mit Supabase Auth
-- ============================================

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  avatar_url text,
  created_at timestamptz not null default now()
);


-- ============================================
-- 2. ORGANIZATIONS
-- ============================================

create table public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_at timestamptz not null default now()
);


-- ============================================
-- 3. MEMBERSHIPS
-- User können mehreren Organizations angehören
-- ============================================

create table public.memberships (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  organization_id uuid not null references public.organizations(id) on delete cascade,
  role text not null default 'member'
    check (role in ('owner', 'admin', 'member')),
  created_at timestamptz not null default now(),

  unique (user_id, organization_id)
);


-- ============================================
-- 4. PROJECTS
-- ============================================

create table public.projects (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  name text not null,
  description text,
  created_at timestamptz not null default now()
);


-- ============================================
-- 5. TASKS
-- ============================================

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  title text not null,
  description text,
  completed boolean not null default false,
  assigned_to uuid references public.profiles(id) on delete set null,
  due_date date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);


-- ============================================
-- 6. INDEXES
-- ============================================

create index memberships_user_id_idx
  on public.memberships(user_id);

create index memberships_organization_id_idx
  on public.memberships(organization_id);

create index projects_organization_id_idx
  on public.projects(organization_id);

create index tasks_project_id_idx
  on public.tasks(project_id);

create index tasks_assigned_to_idx
  on public.tasks(assigned_to);


-- ============================================
-- 7. AUTOMATIC PROFILE CREATION
-- ============================================

create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id)
  values (new.id);

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_user();
