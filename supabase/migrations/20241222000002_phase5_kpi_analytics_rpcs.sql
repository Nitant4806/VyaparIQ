-- ============================================================================
-- VyaparIQ Phase 5 Migration: Canonical KPI Analytics & Menu Engineering RPCs
-- ============================================================================
-- Additive, tenant-isolated SQL RPCs strictly in integer paise with explicit
-- missing-day tracking and zero cross-tenant exposure.
-- ============================================================================

-- 1. Customer Analytics RPC (replaces placeholder zeros in Flutter app)
CREATE OR REPLACE FUNCTION public.get_customer_analytics_rpc(
  p_business_id UUID,
  p_start_date DATE,
  p_end_date DATE
)
RETURNS JSONB
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_new INTEGER := 0;
  v_returning INTEGER := 0;
  v_anonymous INTEGER := 0;
  v_total_identified INTEGER := 0;
  v_repeat_rate NUMERIC := 0.0;
  v_avg_rating NUMERIC := NULL;
  v_rating_count INTEGER := 0;
  v_period_net BIGINT := 0;
  v_arpc BIGINT := 0;
  v_sources JSONB := '{}'::JSONB;
  v_total_visits INTEGER := 0;
  v_avg_freq NUMERIC := 0.0;
BEGIN
  IF NOT (public.is_admin() OR public.user_has_business_access(p_business_id)) THEN
    RAISE EXCEPTION 'Access denied for business %', p_business_id;
  END IF;

  -- Identified customers visiting inside period
  SELECT
    COUNT(DISTINCT cv.customer_id) FILTER (
      WHERE bc.first_visit_at::DATE BETWEEN p_start_date AND p_end_date
    )::INTEGER,
    COUNT(DISTINCT cv.customer_id) FILTER (
      WHERE bc.first_visit_at::DATE < p_start_date
    )::INTEGER,
    COUNT(*) FILTER (WHERE cv.is_anonymous OR cv.customer_id IS NULL)::INTEGER,
    COUNT(*) FILTER (WHERE cv.customer_id IS NOT NULL)::INTEGER
  INTO v_new, v_returning, v_anonymous, v_total_visits
  FROM public.customer_visits cv
  LEFT JOIN public.business_customers bc
    ON bc.business_id = cv.business_id AND bc.customer_id = cv.customer_id
  WHERE cv.business_id = p_business_id
    AND cv.confirmed_at::DATE BETWEEN p_start_date AND p_end_date;

  v_total_identified := COALESCE(v_new, 0) + COALESCE(v_returning, 0);
  IF v_total_identified > 0 THEN
    v_repeat_rate := ROUND((v_returning::NUMERIC / v_total_identified::NUMERIC) * 100, 2);
    v_avg_freq := ROUND(v_total_visits::NUMERIC / v_total_identified::NUMERIC, 2);
  END IF;

  SELECT COALESCE(SUM(net_sales_paise), 0)::BIGINT
  INTO v_period_net
  FROM public.daily_summaries
  WHERE business_id = p_business_id
    AND summary_date BETWEEN p_start_date AND p_end_date;

  IF v_total_identified > 0 THEN
    v_arpc := (v_period_net / v_total_identified)::BIGINT;
  END IF;

  SELECT
    ROUND(AVG(rating)::NUMERIC, 2),
    COUNT(*)::INTEGER
  INTO v_avg_rating, v_rating_count
  FROM public.feedback
  WHERE business_id = p_business_id
    AND created_at::DATE BETWEEN p_start_date AND p_end_date;

  SELECT COALESCE(jsonb_object_agg(src, cnt), '{}'::JSONB)
  INTO v_sources
  FROM (
    SELECT visit_source AS src, COUNT(*)::INTEGER AS cnt
    FROM public.customer_visits
    WHERE business_id = p_business_id
      AND confirmed_at::DATE BETWEEN p_start_date AND p_end_date
    GROUP BY visit_source
  ) s;

  RETURN jsonb_build_object(
    'new_customers', COALESCE(v_new, 0),
    'returning_customers', COALESCE(v_returning, 0),
    'anonymous_visits', COALESCE(v_anonymous, 0),
    'total_customers', v_total_identified,
    'repeat_purchase_rate', v_repeat_rate,
    'retention_rate', v_repeat_rate,
    'average_purchase_frequency', v_avg_freq,
    'average_revenue_per_customer_paise', v_arpc,
    'average_rating', v_avg_rating,
    'rating_count', COALESCE(v_rating_count, 0),
    'acquisition_channels', v_sources
  );
END;
$$;

-- 2. Full KPI Snapshot RPC (with missing-day awareness, COGS, staffing, salon utilization & wastage)
CREATE OR REPLACE FUNCTION public.get_kpi_snapshot_rpc(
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
  v_calendar_days INTEGER;
  v_recorded_days INTEGER := 0;
  v_complete_days INTEGER := 0;
  v_partial_days INTEGER := 0;
  v_estimated_days INTEGER := 0;
  v_gross BIGINT := 0;
  v_discounts BIGINT := 0;
  v_refunds BIGINT := 0;
  v_tax BIGINT := 0;
  v_commission BIGINT := 0;
  v_net BIGINT := 0;
  v_orders INTEGER := 0;
  v_aov BIGINT := 0;
  v_prev_net BIGINT := 0;
  v_prev_orders INTEGER := 0;
  v_rev_growth NUMERIC := NULL;
  v_ord_growth NUMERIC := NULL;
  v_cogs BIGINT := 0;
  v_cost_covered_rev BIGINT := 0;
  v_expenses BIGINT := 0;
  v_expense_by_cat JSONB := '{}'::JSONB;
  v_channels JSONB := '{}'::JSONB;
  v_weekday_avg BIGINT := 0;
  v_weekend_avg BIGINT := 0;
  v_wastage BIGINT := 0;
  v_booked_min INTEGER := 0;
  v_shift_min INTEGER := 0;
  v_appt_total INTEGER := 0;
  v_appt_noshows INTEGER := 0;
  v_customer_json JSONB;
  v_employees JSONB := '[]'::JSONB;
BEGIN
  IF NOT (public.is_admin() OR public.user_has_business_access(p_business_id)) THEN
    RAISE EXCEPTION 'Access denied for business %', p_business_id;
  END IF;

  v_calendar_days := GREATEST((p_end_date - p_start_date) + 1, 0);

  SELECT
    COUNT(*)::INTEGER,
    COUNT(*) FILTER (WHERE data_completeness = 'complete')::INTEGER,
    COUNT(*) FILTER (WHERE data_completeness = 'partial')::INTEGER,
    COUNT(*) FILTER (WHERE data_completeness = 'estimated')::INTEGER,
    COALESCE(SUM(total_sales_paise), 0)::BIGINT,
    COALESCE(SUM(total_discounts_paise), 0)::BIGINT,
    COALESCE(SUM(total_refunds_paise), 0)::BIGINT,
    COALESCE(SUM(net_sales_paise), 0)::BIGINT,
    COALESCE(SUM(total_orders), 0)::INTEGER
  INTO v_recorded_days, v_complete_days, v_partial_days, v_estimated_days,
       v_gross, v_discounts, v_refunds, v_net, v_orders
  FROM public.daily_summaries
  WHERE business_id = p_business_id
    AND summary_date BETWEEN p_start_date AND p_end_date;

  IF v_orders > 0 THEN
    v_aov := (v_net / v_orders)::BIGINT;
  END IF;

  -- Tax & delivery commission from transaction ledger
  SELECT
    COALESCE(SUM(tax_paise), 0)::BIGINT,
    COALESCE(SUM(commission_paise), 0)::BIGINT
  INTO v_tax, v_commission
  FROM public.sales_transactions
  WHERE business_id = p_business_id
    AND transaction_date BETWEEN p_start_date AND p_end_date
    AND tx_status = 'completed';

  -- Comparable previous period
  IF p_prev_start IS NOT NULL AND p_prev_end IS NOT NULL THEN
    SELECT
      COALESCE(SUM(net_sales_paise), 0)::BIGINT,
      COALESCE(SUM(total_orders), 0)::INTEGER
    INTO v_prev_net, v_prev_orders
    FROM public.daily_summaries
    WHERE business_id = p_business_id
      AND summary_date BETWEEN p_prev_start AND p_prev_end;

    IF v_prev_net > 0 THEN
      v_rev_growth := ROUND(((v_net - v_prev_net)::NUMERIC / v_prev_net::NUMERIC) * 100, 2);
    END IF;
    IF v_prev_orders > 0 THEN
      v_ord_growth := ROUND(((v_orders - v_prev_orders)::NUMERIC / v_prev_orders::NUMERIC) * 100, 2);
    END IF;
  END IF;

  -- Channel breakdown
  SELECT COALESCE(jsonb_object_agg(ch, total), '{}'::JSONB)
  INTO v_channels
  FROM (
    SELECT COALESCE(channel, 'other') AS ch, SUM(net_amount_paise)::BIGINT AS total
    FROM public.sales_transactions
    WHERE business_id = p_business_id
      AND transaction_date BETWEEN p_start_date AND p_end_date
      AND tx_status = 'completed'
    GROUP BY COALESCE(channel, 'other')
  ) c;

  -- Weekday (Mon-Fri) vs Weekend (Sat-Sun) average daily net revenue
  SELECT
    COALESCE(ROUND(AVG(net_sales_paise) FILTER (WHERE EXTRACT(ISODOW FROM summary_date) BETWEEN 1 AND 5)), 0)::BIGINT,
    COALESCE(ROUND(AVG(net_sales_paise) FILTER (WHERE EXTRACT(ISODOW FROM summary_date) IN (6, 7))), 0)::BIGINT
  INTO v_weekday_avg, v_weekend_avg
  FROM public.daily_summaries
  WHERE business_id = p_business_id
    AND summary_date BETWEEN p_start_date AND p_end_date;

  -- COGS from recipes (products) or direct product/service cost
  SELECT
    COALESCE(SUM(
      CASE
        WHEN r_cost.recipe_cost IS NOT NULL THEN si.quantity * r_cost.recipe_cost
        WHEN p.unit_cost_paise IS NOT NULL THEN si.quantity * p.unit_cost_paise
        WHEN sv.product_cost_paise IS NOT NULL THEN si.quantity * sv.product_cost_paise
        ELSE 0
      END
    ), 0)::BIGINT,
    COALESCE(SUM(
      CASE
        WHEN r_cost.recipe_cost IS NOT NULL OR p.unit_cost_paise IS NOT NULL OR sv.product_cost_paise IS NOT NULL
        THEN si.line_total_paise
        ELSE 0
      END
    ), 0)::BIGINT
  INTO v_cogs, v_cost_covered_rev
  FROM public.sales_items si
  JOIN public.sales_transactions st ON st.id = si.transaction_id
  LEFT JOIN public.products p ON p.id = si.product_id
  LEFT JOIN public.services sv ON sv.id = si.service_id
  LEFT JOIN LATERAL (
    SELECT SUM(r.quantity_required * ing.unit_cost_paise * (1 + r.wastage_percent / 100.0))::BIGINT AS recipe_cost
    FROM public.recipes r
    JOIN public.ingredients ing ON ing.id = r.ingredient_id
    WHERE r.product_id = si.product_id
  ) r_cost ON si.product_id IS NOT NULL
  WHERE si.business_id = p_business_id
    AND st.transaction_date BETWEEN p_start_date AND p_end_date
    AND st.tx_status = 'completed';

  -- Expenses
  SELECT COALESCE(SUM(amount_paise), 0)::BIGINT
  INTO v_expenses
  FROM public.expenses
  WHERE business_id = p_business_id
    AND expense_date BETWEEN p_start_date AND p_end_date;

  SELECT COALESCE(jsonb_object_agg(cat, amt), '{}'::JSONB)
  INTO v_expense_by_cat
  FROM (
    SELECT expense_category AS cat, SUM(amount_paise)::BIGINT AS amt
    FROM public.expenses
    WHERE business_id = p_business_id
      AND expense_date BETWEEN p_start_date AND p_end_date
    GROUP BY expense_category
  ) e;

  -- Wastage value (Restaurant / Café)
  SELECT COALESCE(SUM(ABS(quantity) * unit_cost_paise), 0)::BIGINT
  INTO v_wastage
  FROM public.stock_movements
  WHERE business_id = p_business_id
    AND movement_type = 'wastage'
    AND movement_date BETWEEN p_start_date AND p_end_date;

  -- Salon appointment utilization & no-show rate
  SELECT
    COUNT(*)::INTEGER,
    COUNT(*) FILTER (WHERE status = 'no_show')::INTEGER,
    COALESCE(SUM(duration_minutes) FILTER (WHERE status IN ('booked', 'completed')), 0)::INTEGER
  INTO v_appt_total, v_appt_noshows, v_booked_min
  FROM public.appointments
  WHERE business_id = p_business_id
    AND scheduled_at::DATE BETWEEN p_start_date AND p_end_date;

  SELECT COALESCE(ROUND(SUM(hours_worked) * 60), 0)::INTEGER
  INTO v_shift_min
  FROM public.shifts
  WHERE business_id = p_business_id
    AND shift_date BETWEEN p_start_date AND p_end_date;

  -- Employee productivity ranking
  SELECT COALESCE(jsonb_agg(emp_row ORDER BY (emp_row->>'revenue_paise')::BIGINT DESC), '[]'::JSONB)
  INTO v_employees
  FROM (
    SELECT jsonb_build_object(
      'employee_id', e.id,
      'name', e.full_name,
      'role', e.role_title,
      'revenue_paise', COALESCE(tx.rev, 0)::BIGINT,
      'orders', COALESCE(tx.ord, 0)::INTEGER,
      'hours_worked', COALESCE(sh.hrs, 0)::NUMERIC,
      'revenue_per_hour_paise', CASE WHEN COALESCE(sh.hrs, 0) > 0 THEN ROUND(COALESCE(tx.rev, 0) / sh.hrs)::BIGINT ELSE NULL END
    ) AS emp_row
    FROM public.employees e
    LEFT JOIN (
      SELECT employee_id, SUM(net_amount_paise) AS rev, COUNT(DISTINCT transaction_reference) AS ord
      FROM public.sales_transactions
      WHERE business_id = p_business_id
        AND transaction_date BETWEEN p_start_date AND p_end_date
        AND tx_status = 'completed'
        AND employee_id IS NOT NULL
      GROUP BY employee_id
    ) tx ON tx.employee_id = e.id
    LEFT JOIN (
      SELECT employee_id, SUM(hours_worked) AS hrs
      FROM public.shifts
      WHERE business_id = p_business_id
        AND shift_date BETWEEN p_start_date AND p_end_date
      GROUP BY employee_id
    ) sh ON sh.employee_id = e.id
    WHERE e.business_id = p_business_id AND e.status = 'active'
  ) emp;

  v_customer_json := public.get_customer_analytics_rpc(p_business_id, p_start_date, p_end_date);

  RETURN jsonb_build_object(
    'period_start', p_start_date,
    'period_end', p_end_date,
    'data_quality', jsonb_build_object(
      'calendar_days', v_calendar_days,
      'recorded_days', v_recorded_days,
      'complete_days', v_complete_days,
      'partial_days', v_partial_days,
      'estimated_days', v_estimated_days,
      'missing_days', GREATEST(v_calendar_days - v_recorded_days, 0),
      'has_sufficient_cost_data', (v_net > 0 AND (v_cost_covered_rev::NUMERIC / v_net::NUMERIC) >= 0.8)
    ),
    'gross_sales_paise', v_gross,
    'discounts_paise', v_discounts,
    'refunds_paise', v_refunds,
    'tax_paise', v_tax,
    'delivery_commission_paise', v_commission,
    'net_revenue_paise', v_net,
    'total_orders', v_orders,
    'aov_paise', v_aov,
    'revenue_growth_pct', v_rev_growth,
    'orders_growth_pct', v_ord_growth,
    'cogs_paise', v_cogs,
    'gross_profit_paise', v_net - v_cogs,
    'gross_margin_pct', CASE WHEN v_net > 0 THEN ROUND(((v_net - v_cogs)::NUMERIC / v_net::NUMERIC) * 100, 2) ELSE NULL END,
    'expenses_paise', v_expenses,
    'expense_ratio_pct', CASE WHEN v_net > 0 THEN ROUND((v_expenses::NUMERIC / v_net::NUMERIC) * 100, 2) ELSE NULL END,
    'expenses_by_category', v_expense_by_cat,
    'estimated_operating_profit_paise', (v_net - v_cogs - v_expenses),
    'channel_breakdown_paise', v_channels,
    'weekday_avg_revenue_paise', v_weekday_avg,
    'weekend_avg_revenue_paise', v_weekend_avg,
    'wastage_value_paise', v_wastage,
    'salon_metrics', jsonb_build_object(
      'appointments_total', v_appt_total,
      'no_shows', v_appt_noshows,
      'no_show_rate_pct', CASE WHEN v_appt_total > 0 THEN ROUND((v_appt_noshows::NUMERIC / v_appt_total::NUMERIC) * 100, 2) ELSE NULL END,
      'utilization_pct', CASE WHEN v_shift_min > 0 THEN ROUND((v_booked_min::NUMERIC / v_shift_min::NUMERIC) * 100, 2) ELSE NULL END
    ),
    'employees', v_employees,
    'customers', v_customer_json
  );
END;
$$;

-- 3. Menu / Service Engineering Matrix RPC (Stars / Plowhorses / Puzzles / Dogs)
CREATE OR REPLACE FUNCTION public.get_menu_engineering_rpc(
  p_business_id UUID,
  p_start_date DATE,
  p_end_date DATE
)
RETURNS JSONB
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_result JSONB := '[]'::JSONB;
BEGIN
  IF NOT (public.is_admin() OR public.user_has_business_access(p_business_id)) THEN
    RAISE EXCEPTION 'Access denied for business %', p_business_id;
  END IF;

  WITH item_stats AS (
    SELECT
      si.product_name AS item_name,
      COALESCE(si.category, 'Uncategorized') AS category,
      SUM(si.quantity)::INTEGER AS qty_sold,
      SUM(si.line_total_paise)::BIGINT AS revenue_paise,
      ROUND(AVG(si.unit_price_paise))::BIGINT AS avg_price_paise,
      COALESCE(MAX(p.unit_cost_paise), MAX(sv.product_cost_paise), 0)::BIGINT AS unit_cost_paise
    FROM public.sales_items si
    JOIN public.sales_transactions st ON st.id = si.transaction_id
    LEFT JOIN public.products p ON p.id = si.product_id
    LEFT JOIN public.services sv ON sv.id = si.service_id
    WHERE si.business_id = p_business_id
      AND st.transaction_date BETWEEN p_start_date AND p_end_date
      AND st.tx_status = 'completed'
    GROUP BY si.product_name, COALESCE(si.category, 'Uncategorized')
  ),
  with_margin AS (
    SELECT
      *,
      (avg_price_paise - unit_cost_paise) AS unit_margin_paise,
      ((avg_price_paise - unit_cost_paise) * qty_sold)::BIGINT AS contribution_margin_paise
    FROM item_stats
  ),
  thresholds AS (
    SELECT
      COALESCE(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY qty_sold), 0) AS med_qty,
      COALESCE(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY unit_margin_paise), 0) AS med_margin
    FROM with_margin
  )
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'item_name', w.item_name,
    'category', w.category,
    'qty_sold', w.qty_sold,
    'revenue_paise', w.revenue_paise,
    'unit_cost_paise', w.unit_cost_paise,
    'unit_margin_paise', w.unit_margin_paise,
    'contribution_margin_paise', w.contribution_margin_paise,
    'quadrant', CASE
      WHEN w.qty_sold >= t.med_qty AND w.unit_margin_paise >= t.med_margin THEN 'star'
      WHEN w.qty_sold >= t.med_qty AND w.unit_margin_paise < t.med_margin THEN 'plowhorse'
      WHEN w.qty_sold < t.med_qty AND w.unit_margin_paise >= t.med_margin THEN 'puzzle'
      ELSE 'dog'
    END
  ) ORDER BY w.contribution_margin_paise DESC), '[]'::JSONB)
  INTO v_result
  FROM with_margin w
  CROSS JOIN thresholds t;

  RETURN v_result;
END;
$$;

REVOKE ALL ON FUNCTION public.get_customer_analytics_rpc(UUID, DATE, DATE) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.get_kpi_snapshot_rpc(UUID, DATE, DATE, DATE, DATE) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.get_menu_engineering_rpc(UUID, DATE, DATE) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.get_customer_analytics_rpc(UUID, DATE, DATE) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_kpi_snapshot_rpc(UUID, DATE, DATE, DATE, DATE) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_menu_engineering_rpc(UUID, DATE, DATE) TO authenticated;
