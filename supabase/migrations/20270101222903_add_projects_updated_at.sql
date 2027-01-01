-- Add updated_at column to projects
ALTER TABLE public.projects
ADD COLUMN updated_at timestamptz NOT NULL DEFAULT now();

-- Automatically update projects.updated_at
CREATE TRIGGER set_projects_updated_at
BEFORE UPDATE ON public.projects
FOR EACH ROW
EXECUTE FUNCTION public.set_updated_at();