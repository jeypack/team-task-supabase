-- Test: tasks-updated-at-changed

BEGIN;

WITH original AS (
  SELECT id, updated_at AS old_updated_at
  FROM public.tasks
  LIMIT 1
),
updated AS (
  UPDATE public.tasks
  SET title = title || ' (Test)'
  WHERE id = (SELECT id FROM original)
  RETURNING id, updated_at AS new_updated_at
)
SELECT
  original.old_updated_at,
  updated.new_updated_at,
  updated.new_updated_at > original.old_updated_at AS timestamp_updated
FROM original
JOIN updated USING (id);

ROLLBACK;