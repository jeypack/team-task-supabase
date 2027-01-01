-- Create task status enum
CREATE TYPE public.task_status AS ENUM (
  'open',
  'in_progress',
  'completed'
);

-- Add new status column
ALTER TABLE public.tasks
ADD COLUMN status public.task_status;

-- Migrate existing boolean values
UPDATE public.tasks
SET status = CASE
  WHEN completed = true THEN 'completed'::public.task_status
  ELSE 'open'::public.task_status
END;

-- Set default and enforce not null
ALTER TABLE public.tasks
ALTER COLUMN status SET DEFAULT 'open',
ALTER COLUMN status SET NOT NULL;

-- Remove old boolean column
ALTER TABLE public.tasks
DROP COLUMN completed;