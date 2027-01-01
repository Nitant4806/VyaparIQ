-- ============================================================================
-- VyaparIQ Migration: Restaurant Daily Kitchen Purchase / Item Cost Sheet
-- ============================================================================
-- Restaurant-only Excel-like raw-material purchase sheet (1 row = 1 day).
-- Stores custom ingredient columns (kg/L/pcs/cyl) and daily weight + price,
-- and syncs each day's total into public.expenses (category 'Raw Materials',
-- tagged with '[KITCHEN-SHEET] YYYY-MM-DD') so Food Cost %, Expense Ratio,
-- and Estimated Operating Profit update automatically without overwriting
-- manually entered expenses.
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.restaurant_purchase_configs (
  business_id UUID PRIMARY KEY REFERENCES public.businesses(id) ON DELETE CASCADE,
  config_json JSONB NOT NULL DEFAULT '{}'::JSONB,
  updated_by UUID REFERENCES public.users(id),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.restaurant_purchase_days (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  purchase_date DATE NOT NULL,
  entries_json JSONB NOT NULL DEFAULT '{}'::JSONB,
  total_cost_paise BIGINT NOT NULL DEFAULT 0 CHECK (total_cost_paise >= 0),
  total_kg NUMERIC(12, 3) NOT NULL DEFAULT 0 CHECK (total_kg >= 0),
  note TEXT,
  updated_by UUID REFERENCES public.users(id),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(business_id, purchase_date)
);

CREATE INDEX IF NOT EXISTS idx_rest_purchase_days_biz_date
  ON public.restaurant_purchase_days (business_id, purchase_date DESC);

ALTER TABLE public.restaurant_purchase_configs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.restaurant_purchase_days ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "rest_purchase_cfg_admin_all" ON public.restaurant_purchase_configs;
CREATE POLICY "rest_purchase_cfg_admin_all" ON public.restaurant_purchase_configs
  FOR ALL USING (public.is_admin());

DROP POLICY IF EXISTS "rest_purchase_cfg_tenant_read" ON public.restaurant_purchase_configs;
CREATE POLICY "rest_purchase_cfg_tenant_read" ON public.restaurant_purchase_configs
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "rest_purchase_days_admin_all" ON public.restaurant_purchase_days;
CREATE POLICY "rest_purchase_days_admin_all" ON public.restaurant_purchase_days
  FOR ALL USING (public.is_admin());

DROP POLICY IF EXISTS "rest_purchase_days_tenant_read" ON public.restaurant_purchase_days;
CREATE POLICY "rest_purchase_days_tenant_read" ON public.restaurant_purchase_days
  FOR SELECT USING (public.user_has_business_access(business_id));

-- Save custom ingredient columns (add/remove/rename)
CREATE OR REPLACE FUNCTION public.save_restaurant_purchase_config_rpc(
  p_business_id UUID,
  p_config_json JSONB
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT (
    public.is_admin()
    OR public.user_has_business_role(p_business_id, ARRAY['owner', 'manager'])
  ) THEN
    RAISE EXCEPTION 'Unauthorized: owner, manager, or admin role required.';
  END IF;

  INSERT INTO public.restaurant_purchase_configs (business_id, config_json, updated_by, updated_at)
  VALUES (p_business_id, COALESCE(p_config_json, '{}'::JSONB), auth.uid(), NOW())
  ON CONFLICT (business_id) DO UPDATE
  SET config_json = EXCLUDED.config_json,
      updated_by = auth.uid(),
      updated_at = NOW();

  RETURN jsonb_build_object('success', true);
END;
$$;

-- Sync one day's kitchen purchases and upsert tagged Raw Materials expense
CREATE OR REPLACE FUNCTION public.sync_restaurant_purchase_day_rpc(
  p_business_id UUID,
  p_purchase_date DATE,
  p_config_json JSONB,
  p_entries_json JSONB,
  p_note TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_col JSONB;
  v_entry JSONB;
  v_col_id TEXT;
  v_unit TEXT;
  v_weight NUMERIC(12, 3);
  v_cost BIGINT;
  v_total_cost BIGINT := 0;
  v_total_kg NUMERIC(12, 3) := 0;
  v_tag TEXT;
  v_existing_exp_id UUID;
BEGIN
  IF NOT (
    public.is_admin()
    OR public.user_has_business_role(p_business_id, ARRAY['owner', 'manager'])
  ) THEN
    RAISE EXCEPTION 'Unauthorized: owner, manager, or admin role required.';
  END IF;

  IF p_purchase_date IS NULL OR p_purchase_date > (NOW() AT TIME ZONE 'Asia/Kolkata')::DATE THEN
    RAISE EXCEPTION 'Purchase date cannot be empty or in the future (IST).';
  END IF;

  INSERT INTO public.restaurant_purchase_configs (business_id, config_json, updated_by, updated_at)
  VALUES (p_business_id, COALESCE(p_config_json, '{}'::JSONB), auth.uid(), NOW())
  ON CONFLICT (business_id) DO UPDATE
  SET config_json = EXCLUDED.config_json,
      updated_by = auth.uid(),
      updated_at = NOW();

  FOR v_col IN SELECT * FROM jsonb_array_elements(COALESCE(p_config_json->'columns', '[]'::JSONB))
  LOOP
    v_col_id := v_col->>'id';
    v_unit := LOWER(COALESCE(v_col->>'unit', 'kg'));
    v_entry := COALESCE(p_entries_json->v_col_id, '{}'::JSONB);
    v_weight := GREATEST(COALESCE((v_entry->>'weight_kg')::NUMERIC, 0), 0);
    v_cost := GREATEST(COALESCE((v_entry->>'cost_paise')::BIGINT, 0), 0);
    v_total_cost := v_total_cost + v_cost;
    IF v_unit = 'kg' THEN
      v_total_kg := v_total_kg + v_weight;
    END IF;
  END LOOP;

  INSERT INTO public.restaurant_purchase_days (
    business_id, purchase_date, entries_json, total_cost_paise, total_kg, note, updated_by, updated_at
  ) VALUES (
    p_business_id,
    p_purchase_date,
    COALESCE(p_entries_json, '{}'::JSONB),
    v_total_cost,
    v_total_kg,
    NULLIF(BTRIM(COALESCE(p_note, '')), ''),
    auth.uid(),
    NOW()
  )
  ON CONFLICT (business_id, purchase_date) DO UPDATE
  SET entries_json = EXCLUDED.entries_json,
      total_cost_paise = EXCLUDED.total_cost_paise,
      total_kg = EXCLUDED.total_kg,
      note = EXCLUDED.note,
      updated_by = auth.uid(),
      updated_at = NOW();

  -- Sync a dedicated tagged expense entry so Expense Breakdown stays accurate
  -- without touching manual expenses entered on the Expenses sheet.
  v_tag := '[KITCHEN-SHEET] ' || TO_CHAR(p_purchase_date, 'YYYY-MM-DD');
  SELECT id INTO v_existing_exp_id
  FROM public.expenses
  WHERE business_id = p_business_id
    AND description LIKE v_tag || '%'
  LIMIT 1;

  IF v_total_cost > 0 THEN
    IF v_existing_exp_id IS NOT NULL THEN
      UPDATE public.expenses
      SET amount_paise = v_total_cost::INTEGER,
          expense_category = 'Raw Materials',
          expense_date = p_purchase_date,
          description = v_tag || ' (' || TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM TO_CHAR(v_total_kg, 'FM9999990.00'))) || ' kg)'
      WHERE id = v_existing_exp_id;
    ELSE
      INSERT INTO public.expenses (business_id, expense_date, expense_category, amount_paise, description)
      VALUES (
        p_business_id,
        p_purchase_date,
        'Raw Materials',
        v_total_cost::INTEGER,
        v_tag || ' (' || TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM TO_CHAR(v_total_kg, 'FM9999990.00'))) || ' kg)'
      );
    END IF;
  ELSIF v_existing_exp_id IS NOT NULL THEN
    DELETE FROM public.expenses WHERE id = v_existing_exp_id;
  END IF;

  RETURN jsonb_build_object(
    'success', true,
    'purchase_date', p_purchase_date,
    'total_cost_paise', v_total_cost,
    'total_kg', v_total_kg
  );
END;
$$;

REVOKE ALL ON FUNCTION public.save_restaurant_purchase_config_rpc(UUID, JSONB) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_restaurant_purchase_config_rpc(UUID, JSONB) TO authenticated;

REVOKE ALL ON FUNCTION public.sync_restaurant_purchase_day_rpc(UUID, DATE, JSONB, JSONB, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.sync_restaurant_purchase_day_rpc(UUID, DATE, JSONB, JSONB, TEXT) TO authenticated;
