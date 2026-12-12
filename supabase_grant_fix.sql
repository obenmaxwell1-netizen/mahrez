-- ═══════════════════════════════════════════════════════════════════
-- CARGOSTEADS — SUPABASE GRANT FIX
-- Project: qmneufxvhuelqutrenth.supabase.co
--
-- INSTRUCTIONS:
-- 1. Go to https://supabase.com/dashboard/project/qmneufxvhuelqutrenth/sql/new
-- 2. Paste this ENTIRE script and click RUN
-- ═══════════════════════════════════════════════════════════════════

-- Grant full access to the anon role (used by your site's API key)
GRANT ALL ON public.shipments      TO anon;
GRANT ALL ON public.milestones     TO anon;
GRANT ALL ON public.route_stops    TO anon;
GRANT ALL ON public.quote_requests TO anon;

-- Grant full access to the authenticated role too (future-proofing)
GRANT ALL ON public.shipments      TO authenticated;
GRANT ALL ON public.milestones     TO authenticated;
GRANT ALL ON public.route_stops    TO authenticated;
GRANT ALL ON public.quote_requests TO authenticated;

-- Grant usage on sequences (for auto-generated UUIDs/IDs)
GRANT USAGE ON SCHEMA public TO anon;
GRANT USAGE ON SCHEMA public TO authenticated;

-- Also ensure the service_role has full access
GRANT ALL ON public.shipments      TO service_role;
GRANT ALL ON public.milestones     TO service_role;
GRANT ALL ON public.route_stops    TO service_role;
GRANT ALL ON public.quote_requests TO service_role;

-- Re-confirm RLS policies are open (belt and suspenders)
DROP POLICY IF EXISTS "Enable all actions for shipments"      ON public.shipments;
DROP POLICY IF EXISTS "Enable all actions for milestones"     ON public.milestones;
DROP POLICY IF EXISTS "Enable all actions for route_stops"    ON public.route_stops;
DROP POLICY IF EXISTS "Enable all actions for quote_requests" ON public.quote_requests;

CREATE POLICY "Enable all actions for shipments"
  ON public.shipments FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Enable all actions for milestones"
  ON public.milestones FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Enable all actions for route_stops"
  ON public.route_stops FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Enable all actions for quote_requests"
  ON public.quote_requests FOR ALL USING (true) WITH CHECK (true);

-- ✅ Done — your admin panel will now load shipments correctly.

