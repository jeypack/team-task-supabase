create table
  public.system_roles (
    user_id uuid primary key references public.profiles (id) on delete cascade,
    role text not null check (role in ('super_admin')),
    created_at timestamptz not null default now ()
  );

alter table public.system_roles enable row level security;

create policy "Users can read their own system role" on public.system_roles for
select
  to authenticated using (
    user_id = (
      select
        auth.uid ()
    )
  );