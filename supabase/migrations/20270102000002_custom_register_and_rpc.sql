-- ============================================================================
-- VyaparIQ Migration: Custom Excel-Like Business Register (Salon / Café / Rest)
-- ============================================================================
-- Stores each business's customizable spreadsheet columns (items/services +
-- prices + staff/server names) and daily bill register rows, and syncs them
-- cleanly into canonical sales_transactions, sales_items, daily_summaries, and
-- audit_logs so Home Dashboard, Daily Analytics, Hourly Rush, Top Items, and
-- Staff Performance ALL stay 100% in sync.
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.business_sheet_configs (
  business_id UUID PRIMARY KEY REFERENCES public.businesses(id) ON DELETE CASCADE,
  config_json JSONB NOT NULL DEFAULT '{}'::JSONB,
  updated_by UUID REFERENCES public.users(id),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.custom_register_days (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  register_date DATE NOT NULL,
  rows_json JSONB NOT NULL DEFAULT '[]'::JSONB,
  updated_by UUID REFERENCES public.users(id),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(business_id, register_date)
);

ALTER TABLE public.business_sheet_configs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.custom_register_days ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "sheet_configs_admin_all" ON public.business_sheet_configs;
CREATE POLICY "sheet_configs_admin_all" ON public.business_sheet_configs
  FOR ALL USING (public.is_admin());

DROP POLICY IF EXISTS "sheet_configs_tenant_read" ON public.business_sheet_configs;
CREATE POLICY "sheet_configs_tenant_read" ON public.business_sheet_configs
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "register_days_admin_all" ON public.custom_register_days;
CREATE POLICY "register_days_admin_all" ON public.custom_register_days
  FOR ALL USING (public.is_admin());

DROP POLICY IF EXISTS "register_days_tenant_read" ON public.custom_register_days;
CREATE POLICY "register_days_tenant_read" ON public.custom_register_days
  FOR SELECT USING (public.user_has_business_access(business_id));

-- Save custom column setup (items, prices, staff names)
CREATE OR REPLACE FUNCTION public.save_sheet_config_rpc(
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

  INSERT INTO public.business_sheet_configs (business_id, config_json, updated_by, updated_at)
  VALUES (p_business_id, COALESCE(p_config_json, '{}'::JSONB), auth.uid(), NOW())
  ON CONFLICT (business_id) DO UPDATE
  SET config_json = EXCLUDED.config_json,
      updated_by = auth.uid(),
      updated_at = NOW();

  RETURN jsonb_build_object('success', true);
END;
$$;

-- Sync one day's custom register rows into canonical summaries + transactions + items
CREATE OR REPLACE FUNCTION public.sync_custom_register_day_rpc(
  p_business_id UUID,
  p_register_date DATE,
  p_config_json JSONB,
  p_rows_json JSONB
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_row JSONB;
  v_item JSONB;
  v_qty INTEGER;
  v_price BIGINT;
  v_row_gross BIGINT;
  v_row_disc BIGINT;
  v_day_gross BIGINT := 0;
  v_day_disc BIGINT := 0;
  v_day_net BIGINT := 0;
  v_bill_count INTEGER := 0;
  v_tx_id UUID;
  v_tx_ref TEXT;
  v_time TEXT;
  v_pay TEXT;
  v_idx INTEGER := 0;
  v_aov INTEGER := 0;
BEGIN
  IF NOT (
    public.is_admin()
    OR public.user_has_business_role(p_business_id, ARRAY['owner', 'manager'])
  ) THEN
    RAISE EXCEPTION 'Unauthorized: owner, manager, or admin role required.';
  END IF;

  IF p_register_date IS NULL OR p_register_date > (NOW() AT TIME ZONE 'Asia/Kolkata')::DATE THEN
    RAISE EXCEPTION 'Register date cannot be empty or in the future (IST).';
  END IF;

  -- Save config + raw register snapshot for multi-device sync
  INSERT INTO public.business_sheet_configs (business_id, config_json, updated_by, updated_at)
  VALUES (p_business_id, COALESCE(p_config_json, '{}'::JSONB), auth.uid(), NOW())
  ON CONFLICT (business_id) DO UPDATE
  SET config_json = EXCLUDED.config_json,
      updated_by = auth.uid(),
      updated_at = NOW();

  INSERT INTO public.custom_register_days (business_id, register_date, rows_json, updated_by, updated_at)
  VALUES (p_business_id, p_register_date, COALESCE(p_rows_json, '[]'::JSONB), auth.uid(), NOW())
  ON CONFLICT (business_id, register_date) DO UPDATE
  SET rows_json = EXCLUDED.rows_json,
      updated_by = auth.uid(),
      updated_at = NOW();

  -- Replace only SHEET-prefixed transactions for this date (never touches external POS imports!)
  DELETE FROM public.sales_transactions
  WHERE business_id = p_business_id
    AND transaction_date = p_register_date
    AND transaction_reference LIKE 'SHEET-%';

  FOR v_row IN SELECT * FROM jsonb_array_elements(COALESCE(p_rows_json, '[]'::JSONB))
  LOOP
    v_idx := v_idx + 1;
    v_row_gross := 0;
    v_row_disc := GREATEST(COALESCE((v_row->>'discount_paise')::BIGINT, 0), 0);
    v_time := COALESCE(NULLIF(v_row->>'time', ''), '12:00');
    v_pay := COALESCE(NULLIF(LOWER(v_row->>'payment_method'), ''), 'upi');

    FOR v_item IN SELECT * FROM jsonb_array_elements(COALESCE(p_config_json->'items', '[]'::JSONB))
    LOOP
      v_qty := GREATEST(COALESCE((v_row->'item_qty'->>(v_item->>'id'))::INTEGER, 0), 0);
      v_price := GREATEST(COALESCE((v_item->>'price_paise')::BIGINT, 0), 0);
      v_row_gross := v_row_gross + (v_qty * v_price);
    END LOOP;

    IF v_row_gross <= 0 THEN
      CONTINUE;
    END IF;

    v_row_disc := LEAST(v_row_disc, v_row_gross);
    v_bill_count := v_bill_count + 1;
    v_day_gross := v_day_gross + v_row_gross;
    v_day_disc := v_day_disc + v_row_disc;
    v_tx_ref := 'SHEET-' || TO_CHAR(p_register_date, 'YYMMDD') || '-' || LPAD(v_idx::TEXT, 4, '0');

    INSERT INTO public.sales_transactions (
      business_id, transaction_reference, transaction_date, transaction_time,
      gross_amount_paise, discount_paise, refund_paise, payment_method
    ) VALUES (
      p_business_id,
      v_tx_ref,
      p_register_date,
      (CASE WHEN v_time ~ '^\d{1,2}:\d{2}' THEN v_time || ':00' ELSE '12:00:00' END)::TIME,
      v_row_gross::INTEGER,
      v_row_disc::INTEGER,
      0,
      v_pay
    )
    RETURNING id INTO v_tx_id;

    -- Insert line items so Top Items / Services & Daily Analytics update automatically!
    FOR v_item IN SELECT * FROM jsonb_array_elements(COALESCE(p_config_json->'items', '[]'::JSONB))
    LOOP
      v_qty := GREATEST(COALESCE((v_row->'item_qty'->>(v_item->>'id'))::INTEGER, 0), 0);
      v_price := GREATEST(COALESCE((v_item->>'price_paise')::BIGINT, 0), 0);
      IF v_qty > 0 THEN
        INSERT INTO public.sales_items (
          business_id, transaction_id, product_name, category,
          quantity, unit_price_paise, discount_paise
        ) VALUES (
          p_business_id, v_tx_id,
          COALESCE(v_item->>'name', 'Item'),
          'Register',
          v_qty,
          v_price::INTEGER,
          0
        );
      END IF;
    END LOOP;
  END LOOP;

  v_day_net := v_day_gross - v_day_disc;
  IF v_bill_count > 0 THEN
    v_aov := (v_day_net / v_bill_count)::INTEGER;
  END IF;

  INSERT INTO public.daily_summaries (
    business_id, summary_date, total_sales_paise, total_orders,
    average_order_value_paise, total_discounts_paise, total_refunds_paise,
    net_sales_paise, total_customers, data_completeness, calculation_version, calculated_at
  ) VALUES (
    p_business_id, p_register_date, v_day_gross, v_bill_count,
    v_aov, v_day_disc, 0, v_day_net, v_bill_count, 'complete', 1, NOW()
  )
  ON CONFLICT (business_id, summary_date) DO UPDATE
  SET total_sales_paise = EXCLUDED.total_sales_paise,
      total_orders = EXCLUDED.total_orders,
      average_order_value_paise = EXCLUDED.average_order_value_paise,
      total_discounts_paise = EXCLUDED.total_discounts_paise,
      net_sales_paise = EXCLUDED.net_sales_paise,
      total_customers = EXCLUDED.total_customers,
      data_completeness = 'complete',
      calculation_version = public.daily_summaries.calculation_version + 1,
      calculated_at = NOW();

  INSERT INTO public.audit_logs (
    actor_id, business_id, action, entity_type, new_values, reason, source
  ) VALUES (
    auth.uid(),
    p_business_id,
    'custom_register_synced',
    'daily_summary',
    jsonb_build_object('date', p_register_date, 'bills', v_bill_count, 'net_paise', v_day_net),
    'Owner synced custom Excel register sheet',
    'rpc'
  );

  RETURN jsonb_build_object(
    'success', true,
    'register_date', p_register_date,
    'bills', v_bill_count,
    'net_sales_paise', v_day_net
  );
END;
$$;

REVOKE ALL ON FUNCTION public.save_sheet_config_rpc(UUID, JSONB) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.sync_custom_register_day_rpc(UUID, DATE, JSONB, JSONB) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_sheet_config_rpc(UUID, JSONB) TO authenticated;
GRANT EXECUTE ON FUNCTION public.sync_custom_register_day_rpc(UUID, DATE, JSONB, JSONB) TO authenticated;
