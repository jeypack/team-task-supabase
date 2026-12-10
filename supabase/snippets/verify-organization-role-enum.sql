select
  column_name,
  data_type,
  udt_name,
  column_default
from information_schema.columns
where table_schema = 'public'
  and table_name = 'memberships'
  and column_name = 'role';