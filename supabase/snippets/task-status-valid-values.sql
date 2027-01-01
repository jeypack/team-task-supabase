-- Test: task-status-valid-values

SELECT
  status,
  COUNT(*) AS task_count
FROM public.tasks
GROUP BY status
ORDER BY status;