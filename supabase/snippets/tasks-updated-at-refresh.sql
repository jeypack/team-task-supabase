-- Test: tasks-updated-at-refresh

BEGIN;

UPDATE public.tasks
SET title = title || ' (Test)'
WHERE id = (
  SELECT id
  FROM public.tasks
  LIMIT 1
)
RETURNING
  id,
  title,
  updated_at;

ROLLBACK;