-- ═══════════════════════════════════════════════════════════════════
-- CARGOSTEADS — SUPABASE RLS FIX
-- Project: qmneufxvhuelqutrenth.supabase.co
--
-- INSTRUCTIONS:
-- 1. Go to https://supabase.com/dashboard/project/qmneufxvhuelqutrenth/sql/new
-- 2. Paste this ENTIRE script into the SQL Editor
-- 3. Click "Run" (green button)
-- 4. Refresh your admin panel — the error will be gone ✅
-- ═══════════════════════════════════════════════════════════════════

-- Enable UUID extension (safe if already exists)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ─── CREATE TABLES IF MISSING ────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.shipments (
    id                  UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    tracking_number     TEXT        NOT NULL UNIQUE,
    status              TEXT        NOT NULL,
    status_reason       TEXT,
    description         TEXT,
    sender_name         TEXT,
    sender_phone        TEXT,
    receiver_name       TEXT,
    receiver_phone      TEXT,
    receiver_email      TEXT,
    client_email        TEXT,
    origin              TEXT,
    origin_city         TEXT,
    origin_country      TEXT,
    origin_lat          NUMERIC,
    origin_lng          NUMERIC,
    destination         TEXT,
    destination_city    TEXT,
    destination_country TEXT,
    destination_lat     NUMERIC,
    destination_lng     NUMERIC,
    lat                 NUMERIC,
    lng                 NUMERIC,
    weight              NUMERIC,
    package_type        TEXT,
    service_type        TEXT,
    transport_type      TEXT,
    distance_km         NUMERIC,
    eta_display         TEXT,
    quantity            INTEGER,
    dimensions          TEXT,
    declared_value      TEXT,
    shipping_cost       TEXT,
    package_image_url   TEXT,
    estimated_delivery  TEXT,
    shipped_date        TEXT,
    current_stop_index  INTEGER     DEFAULT 0,
    created_at          TIMESTAMPTZ DEFAULT NOW(),
    updated_at          TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.milestones (
    id            UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    shipment_id   UUID        REFERENCES public.shipments(id) ON DELETE CASCADE,
    message       TEXT        NOT NULL,
    location      TEXT,
    location_name TEXT,
    timestamp     TIMESTAMPTZ NOT NULL,
    created_at    TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.route_stops (
    id            UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    shipment_id   UUID        REFERENCES public.shipments(id) ON DELETE CASCADE,
    stop_index    INTEGER     NOT NULL,
    name          TEXT        NOT NULL,
    lat           NUMERIC,
    lng           NUMERIC,
    stop_type     TEXT,
    reason        TEXT,
    eta           TEXT
);

CREATE TABLE IF NOT EXISTS public.quote_requests (
    id          UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    name        TEXT        NOT NULL,
    email       TEXT        NOT NULL,
    destination TEXT,
    weight      TEXT,
    message     TEXT,
    created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ─── ENABLE RLS ───────────────────────────────────────────────────

ALTER TABLE public.shipments      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.milestones     ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.route_stops    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quote_requests ENABLE ROW LEVEL SECURITY;

-- ─── DROP OLD POLICIES (safe re-run) ─────────────────────────────

DROP POLICY IF EXISTS "Enable all actions for shipments"      ON public.shipments;
DROP POLICY IF EXISTS "Enable all actions for milestones"     ON public.milestones;
DROP POLICY IF EXISTS "Enable all actions for route_stops"    ON public.route_stops;
DROP POLICY IF EXISTS "Enable all actions for quote_requests" ON public.quote_requests;
DROP POLICY IF EXISTS "Public read shipments"                 ON public.shipments;
DROP POLICY IF EXISTS "Public read milestones"                ON public.milestones;
DROP POLICY IF EXISTS "Public read route_stops"               ON public.route_stops;
DROP POLICY IF EXISTS "Public read quote_requests"            ON public.quote_requests;

-- ─── OPEN ACCESS POLICIES ─────────────────────────────────────────
-- (Admin uses hardcoded credentials, not Supabase Auth)
-- These policies allow the anon key to read/write all tables.

CREATE POLICY "Enable all actions for shipments"
  ON public.shipments FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Enable all actions for milestones"
  ON public.milestones FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Enable all actions for route_stops"
  ON public.route_stops FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Enable all actions for quote_requests"
  ON public.quote_requests FOR ALL USING (true) WITH CHECK (true);

-- ─── INDEXES ─────────────────────────────────────────────────────

CREATE INDEX IF NOT EXISTS idx_shipments_tracking   ON public.shipments(tracking_number);
CREATE INDEX IF NOT EXISTS idx_shipments_status     ON public.shipments(status);
CREATE INDEX IF NOT EXISTS idx_milestones_shipment  ON public.milestones(shipment_id);
CREATE INDEX IF NOT EXISTS idx_route_stops_shipment ON public.route_stops(shipment_id, stop_index);

-- ─── STORAGE BUCKETS ─────────────────────────────────────────────

INSERT INTO storage.buckets (id, name, public)
  VALUES ('assets', 'assets', true)
  ON CONFLICT (id) DO NOTHING;

INSERT INTO storage.buckets (id, name, public)
  VALUES ('package-images', 'package-images', true)
  ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "Public Access"              ON storage.objects;
DROP POLICY IF EXISTS "Package Images Public Access" ON storage.objects;

CREATE POLICY "Public Access"
  ON storage.objects FOR ALL
  USING (bucket_id = 'assets')
  WITH CHECK (bucket_id = 'assets');

CREATE POLICY "Package Images Public Access"
  ON storage.objects FOR ALL
  USING (bucket_id = 'package-images')
  WITH CHECK (bucket_id = 'package-images');

-- ─── DONE ✅ ──────────────────────────────────────────────────────
-- RLS policies are now open for all tables.
-- Your admin panel should load shipments without errors.

