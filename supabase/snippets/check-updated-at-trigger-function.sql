-- Test: check-updated-at-trigger-function

SELECT
  routine_name,
  routine_type
FROM information_schema.routines
WHERE routine_schema = 'public'
  AND routine_name = 'set_updated_at';