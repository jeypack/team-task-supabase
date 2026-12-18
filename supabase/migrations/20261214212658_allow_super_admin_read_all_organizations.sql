create policy "Super admins can read all organizations" on public.organizations for
select
  to authenticated using (
    (
      select
        public.is_super_admin ()
    )
  );