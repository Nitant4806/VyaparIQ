-- ============================================================================
-- VyaparIQ Phase 2 Migration: Core Multi-Tenant Schema & RLS Hardening
-- ============================================================================
-- Additive, idempotent, backwards-compatible migration.
-- Rollback companion: supabase/rollbacks/20241222000001_phase2_rollback.sql
-- ============================================================================

-- ============================================================================
-- 1. SECURITY HARDENING: FUNCTION SEARCH_PATH, DEFAULT PRIVILEGES & HELPERS
-- ============================================================================

-- Lock down search_path on privileged SECURITY DEFINER functions
ALTER FUNCTION public.promote_to_admin(UUID) SET search_path = public;
REVOKE ALL ON FUNCTION public.promote_to_admin(UUID) FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.handle_new_user() FROM PUBLIC, anon, authenticated;

-- Tighten default privileges so future objects aren't auto-exposed to anon/PUBLIC
ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON TABLES FROM PUBLIC, anon;
ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON FUNCTIONS FROM PUBLIC, anon;
ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON SEQUENCES FROM PUBLIC, anon;

-- Ensure soft_deleted_at exists before SQL helper functions validate against it
ALTER TABLE public.businesses
  ADD COLUMN IF NOT EXISTS soft_deleted_at TIMESTAMPTZ;

-- Role-aware tenant helper (owner / manager / staff / analyst)
CREATE OR REPLACE FUNCTION public.user_has_business_role(
  p_business_id UUID,
  p_roles TEXT[]
)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.business_memberships bm
    JOIN public.users u ON u.id = bm.user_id
    JOIN public.businesses b ON b.id = bm.business_id
    WHERE bm.user_id = auth.uid()
      AND bm.business_id = p_business_id
      AND bm.role = ANY(p_roles)
      AND bm.status = 'active'
      AND u.account_status = 'active'
      AND b.status = 'active'
      AND b.soft_deleted_at IS NULL
  );
$$;

REVOKE ALL ON FUNCTION public.user_has_business_role(UUID, TEXT[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.user_has_business_role(UUID, TEXT[]) TO authenticated;

-- ============================================================================
-- 2. REPLACE ALL LEGACY RECURSIVE / STATUS-BLIND ADMIN RLS POLICIES
-- ============================================================================
-- Migration 1 policies queried public.users directly inside RLS (infinite
-- recursion risk on public.users, and bypassed account_status='active' check).

-- Re-ensure RLS is enabled on public.users (safe now that admin policies use
-- SECURITY DEFINER public.is_admin() instead of querying public.users directly)
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "users_admin_read_all" ON public.users;
DROP POLICY IF EXISTS "users_admin_insert" ON public.users;
DROP POLICY IF EXISTS "users_admin_update" ON public.users;
CREATE POLICY "users_admin_read_all" ON public.users
  FOR SELECT USING (public.is_admin());
CREATE POLICY "users_admin_insert" ON public.users
  FOR INSERT WITH CHECK (public.is_admin());
CREATE POLICY "users_admin_update" ON public.users
  FOR UPDATE USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "businesses_admin_all" ON public.businesses;
CREATE POLICY "businesses_admin_all" ON public.businesses
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "memberships_admin_all" ON public.business_memberships;
CREATE POLICY "memberships_admin_all" ON public.business_memberships
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "subscriptions_admin_all" ON public.subscriptions;
CREATE POLICY "subscriptions_admin_all" ON public.subscriptions
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "imports_admin_all" ON public.data_imports;
CREATE POLICY "imports_admin_all" ON public.data_imports
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "transactions_admin_all" ON public.sales_transactions;
CREATE POLICY "transactions_admin_all" ON public.sales_transactions
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "sales_items_admin_all" ON public.sales_items;
CREATE POLICY "sales_items_admin_all" ON public.sales_items
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "products_admin_all" ON public.products;
CREATE POLICY "products_admin_all" ON public.products
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "expenses_admin_all" ON public.expenses;
CREATE POLICY "expenses_admin_all" ON public.expenses
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "summaries_admin_all" ON public.daily_summaries;
CREATE POLICY "summaries_admin_all" ON public.daily_summaries
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "reports_admin_all" ON public.reports;
CREATE POLICY "reports_admin_all" ON public.reports
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "versions_admin_all" ON public.report_versions;
CREATE POLICY "versions_admin_all" ON public.report_versions
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "insights_admin_all" ON public.insights;
CREATE POLICY "insights_admin_all" ON public.insights
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "recommendations_admin_all" ON public.recommendations;
CREATE POLICY "recommendations_admin_all" ON public.recommendations
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "audit_logs_admin_read" ON public.audit_logs;
DROP POLICY IF EXISTS "audit_logs_admin_insert" ON public.audit_logs;
CREATE POLICY "audit_logs_admin_read" ON public.audit_logs
  FOR SELECT USING (public.is_admin());
CREATE POLICY "audit_logs_admin_insert" ON public.audit_logs
  FOR INSERT WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "notifications_admin_insert" ON public.notifications;
CREATE POLICY "notifications_admin_insert" ON public.notifications
  FOR INSERT WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "business_data_admin_all" ON storage.objects;
CREATE POLICY "business_data_admin_all" ON storage.objects
  FOR ALL USING (bucket_id = 'business-data' AND public.is_admin())
  WITH CHECK (bucket_id = 'business-data' AND public.is_admin());

DROP POLICY IF EXISTS "reports_admin_all" ON storage.objects;
CREATE POLICY "reports_admin_all" ON storage.objects
  FOR ALL USING (bucket_id = 'reports' AND public.is_admin())
  WITH CHECK (bucket_id = 'reports' AND public.is_admin());

DROP POLICY IF EXISTS "logos_admin_all" ON storage.objects;
CREATE POLICY "logos_admin_all" ON storage.objects
  FOR ALL USING (bucket_id = 'business-logos' AND public.is_admin())
  WITH CHECK (bucket_id = 'business-logos' AND public.is_admin());

-- ============================================================================
-- 3. ADDITIVE ENHANCEMENTS TO EXISTING TABLES
-- ============================================================================

-- Businesses: add 'cafe', GSTIN, opening hours, QR token, soft delete
ALTER TABLE public.businesses
  ADD COLUMN IF NOT EXISTS gstin TEXT,
  ADD COLUMN IF NOT EXISTS opening_hours JSONB DEFAULT '{}'::JSONB,
  ADD COLUMN IF NOT EXISTS subscription_tier TEXT DEFAULT 'starter'
    CHECK (subscription_tier IN ('trial', 'starter', 'growth', 'premium')),
  ADD COLUMN IF NOT EXISTS qr_token TEXT,
  ADD COLUMN IF NOT EXISTS soft_deleted_at TIMESTAMPTZ;

CREATE UNIQUE INDEX IF NOT EXISTS idx_businesses_qr_token
  ON public.businesses(qr_token) WHERE qr_token IS NOT NULL;

UPDATE public.businesses
SET qr_token = encode(gen_random_bytes(12), 'hex')
WHERE qr_token IS NULL;

ALTER TABLE public.businesses
  DROP CONSTRAINT IF EXISTS businesses_category_check;
ALTER TABLE public.businesses
  ADD CONSTRAINT businesses_category_check
  CHECK (category IN ('restaurant', 'cafe', 'salon', 'spa', 'gym', 'retail', 'other'));

-- Keep user_has_business_access aware of soft_deleted_at
CREATE OR REPLACE FUNCTION public.user_has_business_access(p_business_id UUID)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.business_memberships bm
    JOIN public.users u ON u.id = bm.user_id
    JOIN public.businesses b ON b.id = bm.business_id
    WHERE bm.user_id = auth.uid()
      AND bm.business_id = p_business_id
      AND bm.status = 'active'
      AND u.account_status = 'active'
      AND b.status = 'active'
      AND b.soft_deleted_at IS NULL
  );
$$;

-- Data imports: widen import_type for new Phase 2+ modules
ALTER TABLE public.data_imports
  DROP CONSTRAINT IF EXISTS data_imports_import_type_check;
ALTER TABLE public.data_imports
  ADD CONSTRAINT data_imports_import_type_check
  CHECK (import_type IN (
    'sales_transactions', 'daily_summary', 'products', 'services',
    'expenses', 'inventory', 'customers', 'appointments',
    'recipes', 'wastage', 'memberships', 'custom'
  ));

-- Daily notes: separate note_type so comments and update requests never collide
ALTER TABLE public.daily_notes
  ADD COLUMN IF NOT EXISTS note_type TEXT NOT NULL DEFAULT 'owner_comment'
    CHECK (note_type IN ('owner_comment', 'update_request', 'admin_note'));

UPDATE public.daily_notes
SET note_type = 'update_request'
WHERE note_type = 'owner_comment'
  AND comment LIKE '[Data Update Request]%';

ALTER TABLE public.daily_notes
  DROP CONSTRAINT IF EXISTS daily_notes_business_id_note_date_key;
CREATE UNIQUE INDEX IF NOT EXISTS idx_daily_notes_biz_date_type
  ON public.daily_notes(business_id, note_date, note_type);

-- Audit logs: append-only metadata columns
ALTER TABLE public.audit_logs
  ADD COLUMN IF NOT EXISTS ip_address INET,
  ADD COLUMN IF NOT EXISTS user_agent TEXT,
  ADD COLUMN IF NOT EXISTS source TEXT DEFAULT 'app';

-- ============================================================================
-- 4. BRANCHES (MULTI-OUTLET SUPPORT)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.branches (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  branch_name TEXT NOT NULL,
  is_primary BOOLEAN NOT NULL DEFAULT false,
  address TEXT,
  city TEXT,
  state TEXT,
  opening_hours JSONB DEFAULT '{}'::JSONB,
  qr_token TEXT UNIQUE DEFAULT encode(gen_random_bytes(12), 'hex'),
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_branches_business ON public.branches(business_id);

-- Backfill one primary branch for every existing business without branches
INSERT INTO public.branches (business_id, branch_name, is_primary, address, city, state)
SELECT b.id, 'Main Branch', true, b.address, b.city, b.state
FROM public.businesses b
WHERE NOT EXISTS (
  SELECT 1 FROM public.branches br WHERE br.business_id = b.id
);

-- ============================================================================
-- 5. SALON SERVICES CATALOG
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.services (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  service_name TEXT NOT NULL,
  category TEXT,
  duration_minutes INTEGER CHECK (duration_minutes IS NULL OR duration_minutes > 0),
  selling_price_paise BIGINT NOT NULL DEFAULT 0 CHECK (selling_price_paise >= 0),
  product_cost_paise BIGINT DEFAULT 0 CHECK (product_cost_paise >= 0),
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'discontinued')),
  source_import_id UUID REFERENCES public.data_imports(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(business_id, service_name)
);

CREATE INDEX IF NOT EXISTS idx_services_business ON public.services(business_id);

-- ============================================================================
-- 6. INGREDIENTS, RECIPES & INVENTORY (RESTAURANT / CAFÉ)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.ingredients (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  ingredient_name TEXT NOT NULL,
  unit TEXT NOT NULL, -- g, kg, ml, l, pcs
  unit_cost_paise BIGINT NOT NULL DEFAULT 0 CHECK (unit_cost_paise >= 0),
  reorder_level NUMERIC(12,3) DEFAULT 0,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(business_id, ingredient_name)
);

CREATE TABLE IF NOT EXISTS public.recipes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
  ingredient_id UUID NOT NULL REFERENCES public.ingredients(id) ON DELETE CASCADE,
  quantity_required NUMERIC(12,3) NOT NULL CHECK (quantity_required > 0),
  wastage_percent NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (wastage_percent BETWEEN 0 AND 100),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(product_id, ingredient_id)
);

CREATE TABLE IF NOT EXISTS public.inventory_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  branch_id UUID REFERENCES public.branches(id) ON DELETE SET NULL,
  ingredient_id UUID REFERENCES public.ingredients(id) ON DELETE SET NULL,
  item_name TEXT NOT NULL,
  unit TEXT NOT NULL,
  current_quantity NUMERIC(12,3) NOT NULL DEFAULT 0,
  reorder_level NUMERIC(12,3) NOT NULL DEFAULT 0,
  unit_cost_paise BIGINT NOT NULL DEFAULT 0 CHECK (unit_cost_paise >= 0),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.stock_movements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  inventory_item_id UUID NOT NULL REFERENCES public.inventory_items(id) ON DELETE CASCADE,
  movement_type TEXT NOT NULL CHECK (movement_type IN ('purchase', 'usage', 'wastage', 'adjustment')),
  quantity NUMERIC(12,3) NOT NULL,
  unit_cost_paise BIGINT NOT NULL DEFAULT 0 CHECK (unit_cost_paise >= 0),
  movement_date DATE NOT NULL DEFAULT CURRENT_DATE,
  notes TEXT,
  created_by UUID REFERENCES public.users(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ingredients_business ON public.ingredients(business_id);
CREATE INDEX IF NOT EXISTS idx_recipes_product ON public.recipes(product_id);
CREATE INDEX IF NOT EXISTS idx_inventory_items_business ON public.inventory_items(business_id);
CREATE INDEX IF NOT EXISTS idx_stock_movements_biz_date ON public.stock_movements(business_id, movement_date DESC);

-- ============================================================================
-- 7. EMPLOYEES & SHIFTS
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.employees (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  branch_id UUID REFERENCES public.branches(id) ON DELETE SET NULL,
  full_name TEXT NOT NULL,
  role_title TEXT NOT NULL,
  salary_paise BIGINT DEFAULT 0 CHECK (salary_paise >= 0),
  commission_bps INTEGER DEFAULT 0 CHECK (commission_bps BETWEEN 0 AND 10000),
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.shifts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  employee_id UUID NOT NULL REFERENCES public.employees(id) ON DELETE CASCADE,
  shift_date DATE NOT NULL,
  hours_worked NUMERIC(5,2) NOT NULL CHECK (hours_worked > 0 AND hours_worked <= 24),
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(employee_id, shift_date)
);

CREATE INDEX IF NOT EXISTS idx_employees_business ON public.employees(business_id);
CREATE INDEX IF NOT EXISTS idx_shifts_biz_date ON public.shifts(business_id, shift_date DESC);

-- ============================================================================
-- 8. CUSTOMER INTELLIGENCE, QR VISITS, APPOINTMENTS & FEEDBACK
-- ============================================================================
-- Global customer identity stores ONLY salted/peppered hash of phone (never plaintext).
-- Direct SELECT is restricted to Super Admin / Edge Functions so tenants cannot correlate.
CREATE TABLE IF NOT EXISTS public.customers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  phone_hash TEXT UNIQUE,
  consent_given_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  soft_deleted_at TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS public.business_customers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES public.customers(id) ON DELETE CASCADE,
  display_alias TEXT,
  first_visit_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_visit_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  visit_count INTEGER NOT NULL DEFAULT 0 CHECK (visit_count >= 0),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(business_id, customer_id)
);

CREATE TABLE IF NOT EXISTS public.customer_visits (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  branch_id UUID REFERENCES public.branches(id) ON DELETE SET NULL,
  customer_id UUID REFERENCES public.customers(id) ON DELETE SET NULL,
  visit_source TEXT NOT NULL DEFAULT 'qr' CHECK (visit_source IN ('qr', 'appointment', 'transaction')),
  is_anonymous BOOLEAN NOT NULL DEFAULT false,
  confirmed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  idempotency_key TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_customer_visits_idempotency
  ON public.customer_visits(business_id, idempotency_key) WHERE idempotency_key IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_business_customers_biz_last
  ON public.business_customers(business_id, last_visit_at DESC);
CREATE INDEX IF NOT EXISTS idx_customer_visits_biz_confirmed
  ON public.customer_visits(business_id, confirmed_at DESC);

CREATE TABLE IF NOT EXISTS public.appointments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  branch_id UUID REFERENCES public.branches(id) ON DELETE SET NULL,
  customer_id UUID REFERENCES public.customers(id) ON DELETE SET NULL,
  employee_id UUID REFERENCES public.employees(id) ON DELETE SET NULL,
  service_id UUID REFERENCES public.services(id) ON DELETE SET NULL,
  scheduled_at TIMESTAMPTZ NOT NULL,
  duration_minutes INTEGER NOT NULL DEFAULT 30 CHECK (duration_minutes > 0),
  status TEXT NOT NULL DEFAULT 'booked'
    CHECK (status IN ('booked', 'completed', 'cancelled', 'no_show')),
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.feedback (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  visit_id UUID REFERENCES public.customer_visits(id) ON DELETE SET NULL,
  rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_appointments_biz_sched ON public.appointments(business_id, scheduled_at DESC);
CREATE INDEX IF NOT EXISTS idx_feedback_biz_created ON public.feedback(business_id, created_at DESC);

-- ============================================================================
-- 9. ENRICH TRANSACTION / SUMMARY / EXPENSE FOREIGN KEYS (NULLABLE, SAFE)
-- ============================================================================
ALTER TABLE public.sales_transactions
  ADD COLUMN IF NOT EXISTS branch_id UUID REFERENCES public.branches(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS tax_paise BIGINT NOT NULL DEFAULT 0 CHECK (tax_paise >= 0),
  ADD COLUMN IF NOT EXISTS channel TEXT DEFAULT 'other'
    CHECK (channel IN ('dine_in', 'takeaway', 'delivery', 'walk_in', 'online', 'other')),
  ADD COLUMN IF NOT EXISTS commission_paise BIGINT NOT NULL DEFAULT 0 CHECK (commission_paise >= 0),
  ADD COLUMN IF NOT EXISTS tx_status TEXT NOT NULL DEFAULT 'completed'
    CHECK (tx_status IN ('completed', 'cancelled', 'refunded')),
  ADD COLUMN IF NOT EXISTS employee_id UUID REFERENCES public.employees(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS customer_id UUID REFERENCES public.customers(id) ON DELETE SET NULL;

ALTER TABLE public.sales_items
  ADD COLUMN IF NOT EXISTS service_id UUID REFERENCES public.services(id) ON DELETE SET NULL;

ALTER TABLE public.daily_summaries
  ADD COLUMN IF NOT EXISTS branch_id UUID REFERENCES public.branches(id) ON DELETE SET NULL;

ALTER TABLE public.expenses
  ADD COLUMN IF NOT EXISTS branch_id UUID REFERENCES public.branches(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_sales_tx_branch_date
  ON public.sales_transactions(branch_id, transaction_date DESC) WHERE branch_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_sales_tx_channel
  ON public.sales_transactions(business_id, channel);
CREATE INDEX IF NOT EXISTS idx_sales_tx_employee
  ON public.sales_transactions(employee_id) WHERE employee_id IS NOT NULL;

-- ============================================================================
-- 10. TARGETS, DIAGNOSTICS & CAMPAIGNS
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.targets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  branch_id UUID REFERENCES public.branches(id) ON DELETE SET NULL,
  metric_type TEXT NOT NULL
    CHECK (metric_type IN ('net_sales', 'gross_revenue', 'orders', 'aov', 'customers')),
  period_type TEXT NOT NULL DEFAULT 'daily' CHECK (period_type IN ('daily', 'monthly')),
  period_key TEXT NOT NULL DEFAULT 'default', -- 'default' or 'YYYY-MM'
  target_value NUMERIC(14,2) NOT NULL CHECK (target_value > 0),
  updated_by UUID REFERENCES public.users(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_targets_unique_scope
  ON public.targets(
    business_id,
    COALESCE(branch_id, '00000000-0000-0000-0000-000000000000'::UUID),
    metric_type,
    period_type,
    period_key
  );

CREATE TABLE IF NOT EXISTS public.diagnostics (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  period_start DATE NOT NULL,
  period_end DATE NOT NULL,
  kpi_key TEXT NOT NULL,
  title TEXT NOT NULL,
  summary TEXT NOT NULL,
  delta_percent NUMERIC(8,2),
  severity TEXT NOT NULL DEFAULT 'medium' CHECK (severity IN ('low', 'medium', 'high', 'critical')),
  segmentation JSONB DEFAULT '{}'::JSONB,
  evidence JSONB DEFAULT '{}'::JSONB,
  hypotheses JSONB DEFAULT '[]'::JSONB,
  owner_context_question TEXT,
  owner_context_answer TEXT,
  owner_answered_at TIMESTAMPTZ,
  status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'resolved', 'archived')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.recommendations
  ADD COLUMN IF NOT EXISTS diagnostic_id UUID REFERENCES public.diagnostics(id) ON DELETE SET NULL;

CREATE TABLE IF NOT EXISTS public.campaigns (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  campaign_type TEXT NOT NULL DEFAULT 'promotion'
    CHECK (campaign_type IN ('promotion', 'loyalty', 'combo', 'happy_hour', 'retention', 'other')),
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  target_metric TEXT NOT NULL,
  notes TEXT,
  status TEXT NOT NULL DEFAULT 'planned' CHECK (status IN ('planned', 'active', 'completed', 'cancelled')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  CHECK (end_date >= start_date)
);

CREATE TABLE IF NOT EXISTS public.campaign_results (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  campaign_id UUID NOT NULL REFERENCES public.campaigns(id) ON DELETE CASCADE,
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  baseline_value NUMERIC(14,2),
  actual_value NUMERIC(14,2),
  delta_percent NUMERIC(8,2),
  outcome TEXT CHECK (outcome IN ('improved', 'unchanged', 'declined', 'insufficient_data')),
  evaluated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_targets_business ON public.targets(business_id);
CREATE INDEX IF NOT EXISTS idx_diagnostics_biz_period ON public.diagnostics(business_id, period_end DESC);
CREATE INDEX IF NOT EXISTS idx_campaigns_biz_dates ON public.campaigns(business_id, start_date DESC);

-- ============================================================================
-- 11. ENABLE RLS & POLICIES FOR ALL NEW PHASE 2 TABLES
-- ============================================================================
ALTER TABLE public.branches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stock_movements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.employees ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shifts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.business_customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customer_visits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.targets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.diagnostics ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.campaigns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.campaign_results ENABLE ROW LEVEL SECURITY;

-- branches
DROP POLICY IF EXISTS "branches_admin_all" ON public.branches;
CREATE POLICY "branches_admin_all" ON public.branches
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "branches_tenant_read" ON public.branches;
CREATE POLICY "branches_tenant_read" ON public.branches
  FOR SELECT USING (public.user_has_business_access(business_id));
DROP POLICY IF EXISTS "branches_owner_update" ON public.branches;
CREATE POLICY "branches_owner_update" ON public.branches
  FOR UPDATE USING (public.user_has_business_role(business_id, ARRAY['owner', 'manager']))
  WITH CHECK (public.user_has_business_role(business_id, ARRAY['owner', 'manager']));

-- services
DROP POLICY IF EXISTS "services_admin_all" ON public.services;
CREATE POLICY "services_admin_all" ON public.services
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "services_tenant_read" ON public.services;
CREATE POLICY "services_tenant_read" ON public.services
  FOR SELECT USING (public.user_has_business_access(business_id));

-- ingredients / recipes / inventory_items / stock_movements
DROP POLICY IF EXISTS "ingredients_admin_all" ON public.ingredients;
CREATE POLICY "ingredients_admin_all" ON public.ingredients
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "ingredients_tenant_read" ON public.ingredients;
CREATE POLICY "ingredients_tenant_read" ON public.ingredients
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "recipes_admin_all" ON public.recipes;
CREATE POLICY "recipes_admin_all" ON public.recipes
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "recipes_tenant_read" ON public.recipes;
CREATE POLICY "recipes_tenant_read" ON public.recipes
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "inventory_items_admin_all" ON public.inventory_items;
CREATE POLICY "inventory_items_admin_all" ON public.inventory_items
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "inventory_items_tenant_read" ON public.inventory_items;
CREATE POLICY "inventory_items_tenant_read" ON public.inventory_items
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "stock_movements_admin_all" ON public.stock_movements;
CREATE POLICY "stock_movements_admin_all" ON public.stock_movements
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "stock_movements_tenant_read" ON public.stock_movements;
CREATE POLICY "stock_movements_tenant_read" ON public.stock_movements
  FOR SELECT USING (public.user_has_business_access(business_id));

-- employees / shifts
DROP POLICY IF EXISTS "employees_admin_all" ON public.employees;
CREATE POLICY "employees_admin_all" ON public.employees
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "employees_tenant_read" ON public.employees;
CREATE POLICY "employees_tenant_read" ON public.employees
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "shifts_admin_all" ON public.shifts;
CREATE POLICY "shifts_admin_all" ON public.shifts
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "shifts_tenant_read" ON public.shifts;
CREATE POLICY "shifts_tenant_read" ON public.shifts
  FOR SELECT USING (public.user_has_business_access(business_id));

-- customers: STRICT admin-only (never cross-tenant readable by business owners)
DROP POLICY IF EXISTS "customers_admin_all" ON public.customers;
CREATE POLICY "customers_admin_all" ON public.customers
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

-- business_customers / customer_visits / feedback
DROP POLICY IF EXISTS "business_customers_admin_all" ON public.business_customers;
CREATE POLICY "business_customers_admin_all" ON public.business_customers
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "business_customers_tenant_read" ON public.business_customers;
CREATE POLICY "business_customers_tenant_read" ON public.business_customers
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "customer_visits_admin_all" ON public.customer_visits;
CREATE POLICY "customer_visits_admin_all" ON public.customer_visits
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "customer_visits_tenant_read" ON public.customer_visits;
CREATE POLICY "customer_visits_tenant_read" ON public.customer_visits
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "feedback_admin_all" ON public.feedback;
CREATE POLICY "feedback_admin_all" ON public.feedback
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "feedback_tenant_read" ON public.feedback;
CREATE POLICY "feedback_tenant_read" ON public.feedback
  FOR SELECT USING (public.user_has_business_access(business_id));

-- appointments (staff can update status e.g. completed/no_show)
DROP POLICY IF EXISTS "appointments_admin_all" ON public.appointments;
CREATE POLICY "appointments_admin_all" ON public.appointments
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "appointments_tenant_read" ON public.appointments;
CREATE POLICY "appointments_tenant_read" ON public.appointments
  FOR SELECT USING (public.user_has_business_access(business_id));
DROP POLICY IF EXISTS "appointments_tenant_write" ON public.appointments;
CREATE POLICY "appointments_tenant_write" ON public.appointments
  FOR INSERT WITH CHECK (public.user_has_business_role(business_id, ARRAY['owner', 'manager', 'staff']));
DROP POLICY IF EXISTS "appointments_tenant_update" ON public.appointments;
CREATE POLICY "appointments_tenant_update" ON public.appointments
  FOR UPDATE USING (public.user_has_business_role(business_id, ARRAY['owner', 'manager', 'staff']))
  WITH CHECK (public.user_has_business_role(business_id, ARRAY['owner', 'manager', 'staff']));

-- targets (owners/managers can create & edit their targets; synced across devices)
DROP POLICY IF EXISTS "targets_admin_all" ON public.targets;
CREATE POLICY "targets_admin_all" ON public.targets
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "targets_tenant_read" ON public.targets;
CREATE POLICY "targets_tenant_read" ON public.targets
  FOR SELECT USING (public.user_has_business_access(business_id));
DROP POLICY IF EXISTS "targets_owner_write" ON public.targets;
CREATE POLICY "targets_owner_write" ON public.targets
  FOR INSERT WITH CHECK (public.user_has_business_role(business_id, ARRAY['owner', 'manager']));
DROP POLICY IF EXISTS "targets_owner_update" ON public.targets;
CREATE POLICY "targets_owner_update" ON public.targets
  FOR UPDATE USING (public.user_has_business_role(business_id, ARRAY['owner', 'manager']))
  WITH CHECK (public.user_has_business_role(business_id, ARRAY['owner', 'manager']));

-- diagnostics (owners see published only; answer context via guarded RPC below)
DROP POLICY IF EXISTS "diagnostics_admin_all" ON public.diagnostics;
CREATE POLICY "diagnostics_admin_all" ON public.diagnostics
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "diagnostics_tenant_read" ON public.diagnostics;
CREATE POLICY "diagnostics_tenant_read" ON public.diagnostics
  FOR SELECT USING (
    public.user_has_business_access(business_id)
    AND status IN ('published', 'resolved')
  );

-- campaigns / campaign_results
DROP POLICY IF EXISTS "campaigns_admin_all" ON public.campaigns;
CREATE POLICY "campaigns_admin_all" ON public.campaigns
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "campaigns_tenant_read" ON public.campaigns;
CREATE POLICY "campaigns_tenant_read" ON public.campaigns
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "campaign_results_admin_all" ON public.campaign_results;
CREATE POLICY "campaign_results_admin_all" ON public.campaign_results
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "campaign_results_tenant_read" ON public.campaign_results;
CREATE POLICY "campaign_results_tenant_read" ON public.campaign_results
  FOR SELECT USING (public.user_has_business_access(business_id));

-- Grant table permissions strictly to authenticated (RLS enforces tenant scope)
GRANT SELECT ON public.branches, public.services, public.ingredients, public.recipes,
  public.inventory_items, public.stock_movements, public.employees, public.shifts,
  public.business_customers, public.customer_visits, public.appointments, public.feedback,
  public.targets, public.diagnostics, public.campaigns, public.campaign_results
TO authenticated;
GRANT UPDATE ON public.branches TO authenticated;
GRANT INSERT, UPDATE ON public.appointments, public.targets TO authenticated;

-- Updated_at triggers for new mutable tables
DROP TRIGGER IF EXISTS update_branches_updated_at ON public.branches;
CREATE TRIGGER update_branches_updated_at BEFORE UPDATE ON public.branches
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_services_updated_at ON public.services;
CREATE TRIGGER update_services_updated_at BEFORE UPDATE ON public.services
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_ingredients_updated_at ON public.ingredients;
CREATE TRIGGER update_ingredients_updated_at BEFORE UPDATE ON public.ingredients
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_employees_updated_at ON public.employees;
CREATE TRIGGER update_employees_updated_at BEFORE UPDATE ON public.employees
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_business_customers_updated_at ON public.business_customers;
CREATE TRIGGER update_business_customers_updated_at BEFORE UPDATE ON public.business_customers
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_appointments_updated_at ON public.appointments;
CREATE TRIGGER update_appointments_updated_at BEFORE UPDATE ON public.appointments
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_targets_updated_at ON public.targets;
CREATE TRIGGER update_targets_updated_at BEFORE UPDATE ON public.targets
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_diagnostics_updated_at ON public.diagnostics;
CREATE TRIGGER update_diagnostics_updated_at BEFORE UPDATE ON public.diagnostics
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_campaigns_updated_at ON public.campaigns;
CREATE TRIGGER update_campaigns_updated_at BEFORE UPDATE ON public.campaigns
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- ============================================================================
-- 12. HARDENED RPCs
-- ============================================================================

-- Harden shopkeeper_upsert_daily_summary_rpc: BIGINT, server-derived net & AOV,
-- owner/manager role guard, audit logging, avoids overwriting tx-backed days.
DROP FUNCTION IF EXISTS public.shopkeeper_upsert_daily_summary_rpc(UUID, DATE, INTEGER, INTEGER, INTEGER, INTEGER, INTEGER, INTEGER);
CREATE OR REPLACE FUNCTION public.shopkeeper_upsert_daily_summary_rpc(
  p_business_id UUID,
  p_summary_date DATE,
  p_total_sales_paise BIGINT,
  p_total_orders INTEGER,
  p_total_discounts_paise BIGINT DEFAULT 0,
  p_total_refunds_paise BIGINT DEFAULT 0,
  p_net_sales_paise BIGINT DEFAULT NULL, -- ignored; server computes canonical net
  p_total_customers INTEGER DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_net BIGINT;
  v_aov INTEGER := 0;
  v_has_tx BOOLEAN := false;
BEGIN
  IF NOT (
    public.is_admin()
    OR public.user_has_business_role(p_business_id, ARRAY['owner', 'manager'])
  ) THEN
    RAISE EXCEPTION 'Unauthorized: owner, manager, or admin role required.';
  END IF;

  IF p_total_sales_paise < 0
     OR p_total_orders < 0
     OR p_total_discounts_paise < 0
     OR p_total_refunds_paise < 0 THEN
    RAISE EXCEPTION 'Invalid negative metrics are not allowed.';
  END IF;

  IF p_total_discounts_paise + p_total_refunds_paise > p_total_sales_paise THEN
    RAISE EXCEPTION 'Discounts plus refunds cannot exceed gross sales.';
  END IF;

  -- Prevent non-admin manual entry from clobbering POS transaction-backed totals
  IF NOT public.is_admin() THEN
    SELECT EXISTS (
      SELECT 1 FROM public.sales_transactions
      WHERE business_id = p_business_id AND transaction_date = p_summary_date
    ) INTO v_has_tx;
    IF v_has_tx THEN
      RAISE EXCEPTION 'This date already has verified POS transactions. Submit an update request to Admin instead.';
    END IF;
  END IF;

  v_net := p_total_sales_paise - p_total_discounts_paise - p_total_refunds_paise;
  IF p_total_orders > 0 THEN
    v_aov := (v_net / p_total_orders)::INTEGER;
  END IF;

  INSERT INTO public.daily_summaries (
    business_id,
    summary_date,
    total_sales_paise,
    total_orders,
    average_order_value_paise,
    total_discounts_paise,
    total_refunds_paise,
    net_sales_paise,
    total_customers,
    data_completeness,
    calculation_version,
    calculated_at
  )
  VALUES (
    p_business_id,
    p_summary_date,
    p_total_sales_paise,
    p_total_orders,
    v_aov,
    p_total_discounts_paise,
    p_total_refunds_paise,
    v_net,
    p_total_customers,
    'estimated',
    1,
    NOW()
  )
  ON CONFLICT (business_id, summary_date) DO UPDATE
  SET
    total_sales_paise = EXCLUDED.total_sales_paise,
    total_orders = EXCLUDED.total_orders,
    average_order_value_paise = EXCLUDED.average_order_value_paise,
    total_discounts_paise = EXCLUDED.total_discounts_paise,
    total_refunds_paise = EXCLUDED.total_refunds_paise,
    net_sales_paise = EXCLUDED.net_sales_paise,
    total_customers = COALESCE(EXCLUDED.total_customers, public.daily_summaries.total_customers),
    data_completeness = CASE WHEN public.is_admin() THEN 'complete' ELSE 'estimated' END,
    calculation_version = public.daily_summaries.calculation_version + 1,
    calculated_at = NOW();

  INSERT INTO public.audit_logs (
    actor_id, business_id, action, entity_type, new_values, reason, source
  ) VALUES (
    auth.uid(),
    p_business_id,
    'daily_summary_upsert',
    'daily_summary',
    jsonb_build_object(
      'summary_date', p_summary_date,
      'gross_paise', p_total_sales_paise,
      'net_paise', v_net,
      'orders', p_total_orders
    ),
    CASE WHEN public.is_admin() THEN 'Admin daily summary update' ELSE 'Owner manual daily summary entry' END,
    'rpc'
  );

  RETURN jsonb_build_object('success', true, 'summary_date', p_summary_date, 'net_sales_paise', v_net);
END;
$$;

REVOKE ALL ON FUNCTION public.shopkeeper_upsert_daily_summary_rpc(UUID, DATE, BIGINT, INTEGER, BIGINT, BIGINT, BIGINT, INTEGER) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.shopkeeper_upsert_daily_summary_rpc(UUID, DATE, BIGINT, INTEGER, BIGINT, BIGINT, BIGINT, INTEGER) TO authenticated;

-- Update admin_create_business_for_owner: enforce active categories, add GSTIN, auto-create Main Branch
DROP FUNCTION IF EXISTS public.admin_create_business_for_owner(TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, INTEGER);
CREATE OR REPLACE FUNCTION public.admin_create_business_for_owner(
  p_business_name TEXT,
  p_category TEXT,
  p_owner_name TEXT,
  p_owner_email TEXT,
  p_owner_phone TEXT DEFAULT NULL,
  p_address TEXT DEFAULT NULL,
  p_city TEXT DEFAULT NULL,
  p_state TEXT DEFAULT NULL,
  p_plan_name TEXT DEFAULT 'starter',
  p_price_paise INTEGER DEFAULT 99900,
  p_gstin TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_owner_id UUID;
  v_business_id UUID;
  v_branch_id UUID;
  v_clean_email TEXT;
  v_clean_category TEXT;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Unauthorized: only active admins can create businesses.';
  END IF;

  v_clean_category := lower(trim(COALESCE(p_category, '')));
  IF v_clean_category NOT IN ('restaurant', 'cafe', 'salon') THEN
    RAISE EXCEPTION 'Invalid category "%". New businesses must be restaurant, cafe, or salon.', p_category;
  END IF;

  v_clean_email := lower(trim(COALESCE(p_owner_email, '')));
  IF v_clean_email = '' THEN
    RAISE EXCEPTION 'Owner email is required.';
  END IF;

  SELECT id INTO v_owner_id
  FROM auth.users
  WHERE lower(email) = v_clean_email
  LIMIT 1;

  IF v_owner_id IS NULL THEN
    RAISE EXCEPTION 'USER_NOT_FOUND: No registered user found for email "%".', v_clean_email;
  END IF;

  INSERT INTO public.users (id, full_name, phone, role, account_status)
  VALUES (
    v_owner_id,
    COALESCE(NULLIF(trim(p_owner_name), ''), split_part(v_clean_email, '@', 1)),
    NULLIF(trim(COALESCE(p_owner_phone, '')), ''),
    'shopkeeper',
    'active'
  )
  ON CONFLICT (id) DO UPDATE
  SET
    full_name = COALESCE(NULLIF(trim(EXCLUDED.full_name), ''), public.users.full_name),
    phone = COALESCE(EXCLUDED.phone, public.users.phone),
    updated_at = NOW();

  INSERT INTO public.businesses (
    business_name, category, owner_id, address, city, state, gstin, subscription_tier, status
  )
  VALUES (
    trim(p_business_name),
    v_clean_category,
    v_owner_id,
    NULLIF(trim(COALESCE(p_address, '')), ''),
    NULLIF(trim(COALESCE(p_city, '')), ''),
    NULLIF(trim(COALESCE(p_state, '')), ''),
    NULLIF(trim(COALESCE(p_gstin, '')), ''),
    COALESCE(NULLIF(trim(p_plan_name), ''), 'starter'),
    'active'
  )
  RETURNING id INTO v_business_id;

  INSERT INTO public.branches (business_id, branch_name, is_primary, address, city, state)
  VALUES (
    v_business_id,
    'Main Branch',
    true,
    NULLIF(trim(COALESCE(p_address, '')), ''),
    NULLIF(trim(COALESCE(p_city, '')), ''),
    NULLIF(trim(COALESCE(p_state, '')), '')
  )
  RETURNING id INTO v_branch_id;

  INSERT INTO public.business_memberships (user_id, business_id, role, status)
  VALUES (v_owner_id, v_business_id, 'owner', 'active')
  ON CONFLICT (user_id, business_id) DO UPDATE
  SET role = 'owner', status = 'active';

  INSERT INTO public.subscriptions (
    business_id, plan_name, start_date, end_date, price_paise, payment_status, subscription_status
  )
  VALUES (
    v_business_id,
    COALESCE(NULLIF(trim(p_plan_name), ''), 'starter'),
    CURRENT_DATE,
    (CURRENT_DATE + INTERVAL '30 days')::DATE,
    COALESCE(p_price_paise, 99900),
    'paid',
    'active'
  );

  INSERT INTO public.audit_logs (
    actor_id, business_id, action, entity_type, entity_id, new_values, reason, source
  ) VALUES (
    auth.uid(),
    v_business_id,
    'business_created',
    'business',
    v_business_id,
    jsonb_build_object('category', v_clean_category, 'branch_id', v_branch_id, 'plan', p_plan_name),
    'Created via admin_create_business_for_owner RPC',
    'rpc'
  );

  RETURN jsonb_build_object(
    'success', true,
    'business_id', v_business_id,
    'branch_id', v_branch_id,
    'owner_id', v_owner_id
  );
END;
$$;

REVOKE ALL ON FUNCTION public.admin_create_business_for_owner(TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, INTEGER, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_create_business_for_owner(TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, INTEGER, TEXT) TO authenticated;

-- Guarded owner reply RPC for diagnostic context questions
CREATE OR REPLACE FUNCTION public.submit_diagnostic_context_rpc(
  p_diagnostic_id UUID,
  p_answer TEXT
)
RETURNS public.diagnostics
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_row public.diagnostics;
BEGIN
  SELECT * INTO v_row FROM public.diagnostics WHERE id = p_diagnostic_id;
  IF v_row.id IS NULL THEN
    RAISE EXCEPTION 'Diagnostic % not found', p_diagnostic_id;
  END IF;

  IF NOT (
    public.is_admin()
    OR public.user_has_business_role(v_row.business_id, ARRAY['owner', 'manager'])
  ) THEN
    RAISE EXCEPTION 'Unauthorized to answer this diagnostic';
  END IF;

  IF v_row.status NOT IN ('published', 'resolved') AND NOT public.is_admin() THEN
    RAISE EXCEPTION 'Cannot answer an unpublished diagnostic';
  END IF;

  UPDATE public.diagnostics
  SET owner_context_answer = trim(p_answer),
      owner_answered_at = NOW(),
      updated_at = NOW()
  WHERE id = p_diagnostic_id
  RETURNING * INTO v_row;

  RETURN v_row;
END;
$$;

REVOKE ALL ON FUNCTION public.submit_diagnostic_context_rpc(UUID, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.submit_diagnostic_context_rpc(UUID, TEXT) TO authenticated;
