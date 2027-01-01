-- Test: check-tasks-updated-at-trigger

SELECT
  trigger_name,
  event_manipulation,
  action_timing,
  action_statement
FROM information_schema.triggers
WHERE event_object_schema = 'public'
  AND event_object_table = 'tasks'
  AND trigger_name = 'set_tasks_updated_at';