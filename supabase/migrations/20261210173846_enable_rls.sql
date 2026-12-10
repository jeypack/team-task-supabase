
-- Enable Row Level Security on all application tables

alter table public.profiles
  enable row level security;

alter table public.organizations
  enable row level security;

alter table public.memberships
  enable row level security;

alter table public.projects
  enable row level security;

alter table public.tasks
  enable row level security;
