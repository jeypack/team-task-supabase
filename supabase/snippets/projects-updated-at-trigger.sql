-- Test: projects-updated-at-trigger

SELECT
  trigger_name,
  event_manipulation,
  action_timing,
  action_statement
FROM information_schema.triggers
WHERE event_object_schema = 'public'
  AND event_object_table = 'projects'
  AND trigger_name = 'set_projects_updated_at';