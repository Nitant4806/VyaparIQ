-- ============================================================================
-- VyaparIQ Migration 4: Security Hardening, Staging, Deduplication & SQL RPCs
-- ============================================================================

-- 1. CRITICAL SECURITY FIX: Lock down promote_to_admin & schema grants
-- Previously, promote_to_admin was callable by any authenticated user!
REVOKE ALL ON FUNCTION public.promote_to_admin(UUID) FROM PUBLIC, anon, authenticated;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;

-- Drop any overly permissive shopkeeper write policies if applied earlier
DROP POLICY IF EXISTS "transactions_shopkeeper_owner_insert" ON public.sales_transactions;
DROP POLICY IF EXISTS "transactions_shopkeeper_owner_update" ON public.sales_transactions;
DROP POLICY IF EXISTS "summaries_shopkeeper_owner_write" ON public.daily_summaries;
DROP POLICY IF EXISTS "imports_shopkeeper_owner_write" ON public.data_imports;
DROP POLICY IF EXISTS "subscriptions_shopkeeper_owner_insert" ON public.subscriptions;

-- 2. ACTIVE-ACCOUNT & ACTIVE-TENANT AWARE SECURITY HELPERS
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.users
    WHERE id = auth.uid()
      AND role = 'admin'
      AND account_status = 'active'
  );
$$;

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
  );
$$;

CREATE OR REPLACE FUNCTION public.get_user_business_ids()
RETURNS UUID[]
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT ARRAY(
    SELECT bm.business_id
    FROM public.business_memberships bm
    JOIN public.users u ON u.id = bm.user_id
    JOIN public.businesses b ON b.id = bm.business_id
    WHERE bm.user_id = auth.uid()
      AND bm.status = 'active'
      AND u.account_status = 'active'
      AND b.status = 'active'
  );
$$;

-- 3. IMMUTABLE PRIVILEGE TRIGGERS (prevent role/tenant escalation via UPDATE)
CREATE OR REPLACE FUNCTION public.guard_user_sensitive_columns()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF auth.uid() IS NOT NULL AND NOT public.is_admin() THEN
    IF NEW.role IS DISTINCT FROM OLD.role THEN
      RAISE EXCEPTION 'Permission denied: cannot modify role';
    END IF;
    IF NEW.account_status IS DISTINCT FROM OLD.account_status THEN
      RAISE EXCEPTION 'Permission denied: cannot modify account_status';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_guard_user_sensitive_columns ON public.users;
CREATE TRIGGER trg_guard_user_sensitive_columns
  BEFORE UPDATE ON public.users
  FOR EACH ROW EXECUTE FUNCTION public.guard_user_sensitive_columns();

CREATE OR REPLACE FUNCTION public.guard_business_sensitive_columns()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF auth.uid() IS NOT NULL AND NOT public.is_admin() THEN
    IF NEW.owner_id IS DISTINCT FROM OLD.owner_id
       OR NEW.status IS DISTINCT FROM OLD.status
       OR NEW.category IS DISTINCT FROM OLD.category
       OR NEW.currency IS DISTINCT FROM OLD.currency
       OR NEW.timezone IS DISTINCT FROM OLD.timezone THEN
      RAISE EXCEPTION 'Permission denied: restricted business fields can only be modified by Super Admin';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_guard_business_sensitive_columns ON public.businesses;
CREATE TRIGGER trg_guard_business_sensitive_columns
  BEFORE UPDATE ON public.businesses
  FOR EACH ROW EXECUTE FUNCTION public.guard_business_sensitive_columns();

-- 4. RE-ENFORCE ACTIVE ACCOUNT CHECKS ACROSS TENANT RLS POLICIES
DROP POLICY IF EXISTS "users_read_own" ON public.users;
CREATE POLICY "users_read_own" ON public.users
  FOR SELECT USING (id = auth.uid() AND account_status = 'active');

DROP POLICY IF EXISTS "users_update_own" ON public.users;
CREATE POLICY "users_update_own" ON public.users
  FOR UPDATE USING (id = auth.uid() AND account_status = 'active')
  WITH CHECK (id = auth.uid() AND account_status = 'active');

DROP POLICY IF EXISTS "businesses_shopkeeper_read" ON public.businesses;
CREATE POLICY "businesses_shopkeeper_read" ON public.businesses
  FOR SELECT USING (public.user_has_business_access(id));

DROP POLICY IF EXISTS "businesses_shopkeeper_update" ON public.businesses;
CREATE POLICY "businesses_shopkeeper_update" ON public.businesses
  FOR UPDATE USING (public.user_has_business_access(id))
  WITH CHECK (public.user_has_business_access(id));

DROP POLICY IF EXISTS "transactions_shopkeeper_read" ON public.sales_transactions;
CREATE POLICY "transactions_shopkeeper_read" ON public.sales_transactions
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "sales_items_shopkeeper_read" ON public.sales_items;
CREATE POLICY "sales_items_shopkeeper_read" ON public.sales_items
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "products_shopkeeper_read" ON public.products;
CREATE POLICY "products_shopkeeper_read" ON public.products
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "expenses_shopkeeper_read" ON public.expenses;
CREATE POLICY "expenses_shopkeeper_read" ON public.expenses
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "summaries_shopkeeper_read" ON public.daily_summaries;
CREATE POLICY "summaries_shopkeeper_read" ON public.daily_summaries
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "reports_shopkeeper_read" ON public.reports;
CREATE POLICY "reports_shopkeeper_read" ON public.reports
  FOR SELECT USING (public.user_has_business_access(business_id) AND status = 'published');

DROP POLICY IF EXISTS "versions_shopkeeper_read" ON public.report_versions;
CREATE POLICY "versions_shopkeeper_read" ON public.report_versions
  FOR SELECT USING (
    report_id IN (
      SELECT id FROM public.reports
      WHERE public.user_has_business_access(business_id) AND status = 'published'
    )
  );

DROP POLICY IF EXISTS "insights_shopkeeper_read" ON public.insights;
CREATE POLICY "insights_shopkeeper_read" ON public.insights
  FOR SELECT USING (public.user_has_business_access(business_id) AND status = 'published');

DROP POLICY IF EXISTS "recommendations_shopkeeper_read" ON public.recommendations;
CREATE POLICY "recommendations_shopkeeper_read" ON public.recommendations
  FOR SELECT USING (
    public.user_has_business_access(business_id)
    AND status IN ('approved', 'in_progress', 'completed', 'evaluated')
  );

DROP POLICY IF EXISTS "subscriptions_shopkeeper_read" ON public.subscriptions;
CREATE POLICY "subscriptions_shopkeeper_read" ON public.subscriptions
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "daily_notes_shopkeeper_read" ON public.daily_notes;
CREATE POLICY "daily_notes_shopkeeper_read" ON public.daily_notes
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "daily_notes_shopkeeper_write" ON public.daily_notes;
CREATE POLICY "daily_notes_shopkeeper_write" ON public.daily_notes
  FOR INSERT WITH CHECK (public.user_has_business_access(business_id) AND user_id = auth.uid());

DROP POLICY IF EXISTS "daily_notes_shopkeeper_update" ON public.daily_notes;
CREATE POLICY "daily_notes_shopkeeper_update" ON public.daily_notes
  FOR UPDATE USING (public.user_has_business_access(business_id) AND user_id = auth.uid())
  WITH CHECK (public.user_has_business_access(business_id) AND user_id = auth.uid());

-- 5. HARDEN VIEWS TO SECURITY INVOKER
ALTER VIEW public.v_business_with_subscription SET (security_invoker = true);
ALTER VIEW public.v_daily_sales SET (security_invoker = true);
ALTER VIEW public.v_published_reports SET (security_invoker = true);

-- 6. NON-BREAKING SCHEMA ENHANCEMENTS FOR STAGING, DEDUP & WORKFLOW
ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS email TEXT,
  ADD COLUMN IF NOT EXISTS preferred_language TEXT DEFAULT 'en' CHECK (preferred_language IN ('en', 'hi', 'gu'));

ALTER TABLE public.data_imports
  ADD COLUMN IF NOT EXISTS file_sha256 TEXT,
  ADD COLUMN IF NOT EXISTS duplicate_rows INTEGER DEFAULT 0,
  ADD COLUMN IF NOT EXISTS error_summary JSONB,
  ADD COLUMN IF NOT EXISTS completed_at TIMESTAMPTZ;

ALTER TABLE public.data_imports
  DROP CONSTRAINT IF EXISTS data_imports_status_check;
ALTER TABLE public.data_imports
  ADD CONSTRAINT data_imports_status_check
  CHECK (status IN ('pending', 'processing', 'completed', 'completed_with_errors', 'failed', 'partial'));

CREATE UNIQUE INDEX IF NOT EXISTS idx_data_imports_unique_sha256
  ON public.data_imports(business_id, file_sha256)
  WHERE file_sha256 IS NOT NULL AND status IN ('completed', 'completed_with_errors', 'partial');

CREATE TABLE IF NOT EXISTS public.import_rows (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  import_id UUID NOT NULL REFERENCES public.data_imports(id) ON DELETE CASCADE,
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  row_number INTEGER NOT NULL CHECK (row_number > 0),
  raw_payload JSONB NOT NULL,
  normalized_payload JSONB,
  row_fingerprint TEXT,
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'valid', 'invalid', 'duplicate', 'ambiguous_duplicate', 'imported')),
  validation_errors JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_import_rows_import_status
  ON public.import_rows(import_id, status);
CREATE INDEX IF NOT EXISTS idx_import_rows_business_fp
  ON public.import_rows(business_id, row_fingerprint)
  WHERE row_fingerprint IS NOT NULL;

ALTER TABLE public.import_rows ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "import_rows_admin_all" ON public.import_rows;
CREATE POLICY "import_rows_admin_all" ON public.import_rows
  FOR ALL USING (public.is_admin());

ALTER TABLE public.sales_transactions
  ADD COLUMN IF NOT EXISTS item_name TEXT,
  ADD COLUMN IF NOT EXISTS category TEXT,
  ADD COLUMN IF NOT EXISTS customer_ref_hash TEXT,
  ADD COLUMN IF NOT EXISTS staff_ref TEXT,
  ADD COLUMN IF NOT EXISTS row_fingerprint TEXT;

CREATE INDEX IF NOT EXISTS idx_sales_transactions_fingerprint
  ON public.sales_transactions(business_id, row_fingerprint)
  WHERE row_fingerprint IS NOT NULL;

ALTER TABLE public.daily_summaries
  ADD COLUMN IF NOT EXISTS total_quantity INTEGER DEFAULT 0,
  ADD COLUMN IF NOT EXISTS average_order_value_paise INTEGER DEFAULT 0,
  ADD COLUMN IF NOT EXISTS calculation_version INTEGER DEFAULT 1;

ALTER TABLE public.reports
  DROP CONSTRAINT IF EXISTS reports_status_check;
ALTER TABLE public.reports
  ADD CONSTRAINT reports_status_check
  CHECK (status IN ('draft', 'reviewed', 'published', 'archived'));

-- 7. ATOMIC BACKEND SQL RPC FUNCTIONS
CREATE OR REPLACE FUNCTION public.recalculate_daily_summary_rpc(
  p_business_id UUID,
  p_summary_date DATE
)
RETURNS public.daily_summaries
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_gross BIGINT := 0;
  v_discounts BIGINT := 0;
  v_refunds BIGINT := 0;
  v_net BIGINT := 0;
  v_orders INTEGER := 0;
  v_qty INTEGER := 0;
  v_aov INTEGER := 0;
  v_customers INTEGER := NULL;
  v_row public.daily_summaries;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Admin privileges required to recalculate daily summaries';
  END IF;

  SELECT
    COALESCE(SUM(gross_amount_paise), 0)::BIGINT,
    COALESCE(SUM(discount_paise), 0)::BIGINT,
    COALESCE(SUM(refund_paise), 0)::BIGINT,
    COALESCE(SUM(net_amount_paise), 0)::BIGINT,
    COUNT(DISTINCT transaction_reference)::INTEGER,
    NULLIF(COUNT(DISTINCT customer_ref_hash), 0)::INTEGER
  INTO v_gross, v_discounts, v_refunds, v_net, v_orders, v_customers
  FROM public.sales_transactions
  WHERE business_id = p_business_id
    AND transaction_date = p_summary_date;

  SELECT COALESCE(SUM(si.quantity), 0)::INTEGER
  INTO v_qty
  FROM public.sales_items si
  JOIN public.sales_transactions st ON st.id = si.transaction_id
  WHERE si.business_id = p_business_id
    AND st.transaction_date = p_summary_date;

  IF v_orders > 0 THEN
    v_aov := (v_net / v_orders)::INTEGER;
  END IF;

  INSERT INTO public.daily_summaries (
    business_id,
    summary_date,
    total_sales_paise,
    total_orders,
    total_quantity,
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
    v_gross,
    v_orders,
    v_qty,
    v_aov,
    v_discounts,
    v_refunds,
    v_net,
    v_customers,
    CASE WHEN v_orders > 0 THEN 'complete' ELSE 'partial' END,
    1,
    NOW()
  )
  ON CONFLICT (business_id, summary_date) DO UPDATE SET
    total_sales_paise = EXCLUDED.total_sales_paise,
    total_orders = EXCLUDED.total_orders,
    total_quantity = EXCLUDED.total_quantity,
    average_order_value_paise = EXCLUDED.average_order_value_paise,
    total_discounts_paise = EXCLUDED.total_discounts_paise,
    total_refunds_paise = EXCLUDED.total_refunds_paise,
    net_sales_paise = EXCLUDED.net_sales_paise,
    total_customers = EXCLUDED.total_customers,
    data_completeness = EXCLUDED.data_completeness,
    calculation_version = public.daily_summaries.calculation_version + 1,
    calculated_at = NOW()
  RETURNING * INTO v_row;

  RETURN v_row;
END;
$$;

CREATE OR REPLACE FUNCTION public.recalculate_all_summaries_rpc(p_business_id UUID)
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_date DATE;
  v_count INTEGER := 0;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Admin privileges required';
  END IF;

  FOR v_date IN
    SELECT DISTINCT transaction_date
    FROM public.sales_transactions
    WHERE business_id = p_business_id
    ORDER BY transaction_date
  LOOP
    PERFORM public.recalculate_daily_summary_rpc(p_business_id, v_date);
    v_count := v_count + 1;
  END LOOP;

  RETURN v_count;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_period_analytics_rpc(
  p_business_id UUID,
  p_start_date DATE,
  p_end_date DATE,
  p_prev_start DATE DEFAULT NULL,
  p_prev_end DATE DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_gross BIGINT := 0;
  v_net BIGINT := 0;
  v_discounts BIGINT := 0;
  v_refunds BIGINT := 0;
  v_orders INTEGER := 0;
  v_qty INTEGER := 0;
  v_aov INTEGER := 0;
  v_prev_net BIGINT := 0;
  v_growth NUMERIC := 0.0;
  v_payment JSONB := '{}'::JSONB;
  v_hourly JSONB := '{}'::JSONB;
BEGIN
  IF NOT (public.is_admin() OR public.user_has_business_access(p_business_id)) THEN
    RAISE EXCEPTION 'Access denied for business %', p_business_id;
  END IF;

  SELECT
    COALESCE(SUM(total_sales_paise), 0)::BIGINT,
    COALESCE(SUM(net_sales_paise), 0)::BIGINT,
    COALESCE(SUM(total_discounts_paise), 0)::BIGINT,
    COALESCE(SUM(total_refunds_paise), 0)::BIGINT,
    COALESCE(SUM(total_orders), 0)::INTEGER,
    COALESCE(SUM(total_quantity), 0)::INTEGER
  INTO v_gross, v_net, v_discounts, v_refunds, v_orders, v_qty
  FROM public.daily_summaries
  WHERE business_id = p_business_id
    AND summary_date BETWEEN p_start_date AND p_end_date;

  IF v_orders > 0 THEN
    v_aov := (v_net / v_orders)::INTEGER;
  END IF;

  IF p_prev_start IS NOT NULL AND p_prev_end IS NOT NULL THEN
    SELECT COALESCE(SUM(net_sales_paise), 0)::BIGINT
    INTO v_prev_net
    FROM public.daily_summaries
    WHERE business_id = p_business_id
      AND summary_date BETWEEN p_prev_start AND p_prev_end;

    IF v_prev_net > 0 THEN
      v_growth := ROUND(((v_net - v_prev_net)::NUMERIC / v_prev_net::NUMERIC) * 100, 2);
    END IF;
  END IF;

  SELECT COALESCE(jsonb_object_agg(pm, total), '{}'::JSONB)
  INTO v_payment
  FROM (
    SELECT payment_method AS pm, SUM(net_amount_paise)::BIGINT AS total
    FROM public.sales_transactions
    WHERE business_id = p_business_id
      AND transaction_date BETWEEN p_start_date AND p_end_date
      AND payment_method IS NOT NULL
    GROUP BY payment_method
  ) t;

  SELECT COALESCE(jsonb_object_agg(hr, total), '{}'::JSONB)
  INTO v_hourly
  FROM (
    SELECT EXTRACT(HOUR FROM transaction_time)::INTEGER::TEXT AS hr, SUM(net_amount_paise)::BIGINT AS total
    FROM public.sales_transactions
    WHERE business_id = p_business_id
      AND transaction_date BETWEEN p_start_date AND p_end_date
      AND transaction_time IS NOT NULL
    GROUP BY EXTRACT(HOUR FROM transaction_time)
    ORDER BY EXTRACT(HOUR FROM transaction_time)
  ) h;

  RETURN jsonb_build_object(
    'gross_sales_paise', v_gross,
    'net_sales_paise', v_net,
    'total_discounts_paise', v_discounts,
    'total_refunds_paise', v_refunds,
    'total_orders', v_orders,
    'total_quantity', v_qty,
    'average_order_value_paise', v_aov,
    'revenue_growth_percent', v_growth,
    'payment_method_breakdown', v_payment,
    'hourly_sales', v_hourly
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.publish_report_rpc(
  p_report_id UUID,
  p_revision_reason TEXT DEFAULT NULL
)
RETURNS public.reports
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_report public.reports;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Only Super Admin can publish reports';
  END IF;

  UPDATE public.reports
  SET status = 'published',
      published_at = NOW(),
      updated_at = NOW()
  WHERE id = p_report_id
  RETURNING * INTO v_report;

  IF v_report.id IS NULL THEN
    RAISE EXCEPTION 'Report % not found', p_report_id;
  END IF;

  INSERT INTO public.audit_logs (
    actor_id, business_id, action, entity_type, entity_id, new_values, reason
  ) VALUES (
    auth.uid(),
    v_report.business_id,
    'report_published',
    'report',
    v_report.id,
    jsonb_build_object('status', 'published', 'version', v_report.current_version),
    p_revision_reason
  );

  RETURN v_report;
END;
$$;

GRANT EXECUTE ON FUNCTION public.recalculate_daily_summary_rpc(UUID, DATE) TO authenticated;
GRANT EXECUTE ON FUNCTION public.recalculate_all_summaries_rpc(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_period_analytics_rpc(UUID, DATE, DATE, DATE, DATE) TO authenticated;
GRANT EXECUTE ON FUNCTION public.publish_report_rpc(UUID, TEXT) TO authenticated;
