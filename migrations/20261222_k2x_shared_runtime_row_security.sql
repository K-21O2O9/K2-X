-- Defense-in-depth for K2-X shared application tables.
-- Only the trusted application runtime role may access these shared tables.
-- User-facing authorization remains enforced by the K2-X API middleware.
DO $$
DECLARE
  table_name text;
BEGIN
  FOREACH table_name IN ARRAY ARRAY['aliases','chunks','feedback','knowledge','lessons','messages'] LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', table_name);
    EXECUTE format('ALTER TABLE public.%I FORCE ROW LEVEL SECURITY', table_name);
    EXECUTE format('DROP POLICY IF EXISTS k2x_shared_runtime_access ON public.%I', table_name);
    EXECUTE format(
      'CREATE POLICY k2x_shared_runtime_access ON public.%I FOR ALL TO k2x_runtime USING (true) WITH CHECK (true)',
      table_name
    );
  END LOOP;
END
$$;