-- ============================================================================
-- VyaparIQ Phase 6 Migration: Automated Diagnostics & Outcome Tracking RPCs
-- ============================================================================
-- Flow: Detect -> Segment -> Evidence -> Owner Context -> Hypotheses ->
--       Actionable Recommendations -> Outcome Evaluation Loop.
-- All phrasing is strictly neutral (no guaranteed financial claims).
-- ============================================================================

CREATE OR REPLACE FUNCTION public.run_diagnostics_rpc(
  p_business_id UUID,
  p_period_start DATE,
  p_period_end DATE,
  p_prev_start DATE,
  p_prev_end DATE,
  p_auto_publish BOOLEAN DEFAULT false
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_kpi JSONB;
  v_prev_kpi JSONB;
  v_status TEXT;
  v_rec_status TEXT;
  v_gross BIGINT;
  v_net BIGINT;
  v_discounts BIGINT;
  v_rev_growth NUMERIC;
  v_expense_ratio NUMERIC;
  v_weekday_avg BIGINT;
  v_weekend_avg BIGINT;
  v_prev_weekday BIGINT;
  v_prev_weekend BIGINT;
  v_noshow NUMERIC;
  v_repeat_rate NUMERIC;
  v_identified_cust INTEGER;
  v_notes JSONB := '[]'::JSONB;
  v_diag_id UUID;
  v_created INTEGER := 0;
  v_diag_ids UUID[] := ARRAY[]::UUID[];
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Only active Super Admin can run diagnostics.';
  END IF;

  v_status := CASE WHEN p_auto_publish THEN 'published' ELSE 'draft' END;
  v_rec_status := CASE WHEN p_auto_publish THEN 'approved' ELSE 'proposed' END;

  v_kpi := public.get_kpi_snapshot_rpc(p_business_id, p_period_start, p_period_end, p_prev_start, p_prev_end);
  v_prev_kpi := public.get_kpi_snapshot_rpc(p_business_id, p_prev_start, p_prev_end, NULL, NULL);

  v_gross := COALESCE((v_kpi->>'gross_sales_paise')::BIGINT, 0);
  v_net := COALESCE((v_kpi->>'net_revenue_paise')::BIGINT, 0);
  v_discounts := COALESCE((v_kpi->>'discounts_paise')::BIGINT, 0);
  v_rev_growth := (v_kpi->>'revenue_growth_pct')::NUMERIC;
  v_expense_ratio := (v_kpi->>'expense_ratio_pct')::NUMERIC;
  v_weekday_avg := COALESCE((v_kpi->>'weekday_avg_revenue_paise')::BIGINT, 0);
  v_weekend_avg := COALESCE((v_kpi->>'weekend_avg_revenue_paise')::BIGINT, 0);
  v_prev_weekday := COALESCE((v_prev_kpi->>'weekday_avg_revenue_paise')::BIGINT, 0);
  v_prev_weekend := COALESCE((v_prev_kpi->>'weekend_avg_revenue_paise')::BIGINT, 0);
  v_noshow := (v_kpi->'salon_metrics'->>'no_show_rate_pct')::NUMERIC;
  v_repeat_rate := (v_kpi->'customers'->>'repeat_purchase_rate')::NUMERIC;
  v_identified_cust := COALESCE((v_kpi->'customers'->>'total_customers')::INTEGER, 0);

  SELECT COALESCE(jsonb_agg(jsonb_build_object('date', note_date, 'type', note_type, 'comment', comment)), '[]'::JSONB)
  INTO v_notes
  FROM public.daily_notes
  WHERE business_id = p_business_id
    AND note_date BETWEEN p_period_start AND p_period_end;

  -- Rule 1: Revenue contraction >= 10% (segmented weekday vs weekend)
  IF v_rev_growth IS NOT NULL AND v_rev_growth <= -10.0 THEN
    INSERT INTO public.diagnostics (
      business_id, period_start, period_end, kpi_key, title, summary,
      delta_percent, severity, segmentation, evidence, hypotheses,
      owner_context_question, status
    ) VALUES (
      p_business_id, p_period_start, p_period_end, 'net_revenue',
      'Revenue Change Detected (' || v_rev_growth::TEXT || '%)',
      'Net revenue declined compared to the preceding equal-length period. Review weekday vs weekend trends and recent operational notes.',
      v_rev_growth,
      CASE WHEN v_rev_growth <= -20 THEN 'critical' ELSE 'high' END,
      jsonb_build_object(
        'weekday_avg_paise', v_weekday_avg,
        'prev_weekday_avg_paise', v_prev_weekday,
        'weekend_avg_paise', v_weekend_avg,
        'prev_weekend_avg_paise', v_prev_weekend
      ),
      jsonb_build_object(
        'current_net_paise', v_net,
        'previous_net_paise', COALESCE((v_prev_kpi->>'net_revenue_paise')::BIGINT, 0),
        'missing_days', COALESCE((v_kpi->'data_quality'->>'missing_days')::INTEGER, 0),
        'owner_notes', v_notes
      ),
      jsonb_build_array(
        jsonb_build_object('hypothesis', 'Fewer operating days, local weather, or festival timing may explain part of the shift.', 'confidence', 'medium'),
        jsonb_build_object('hypothesis', 'Possible slowdown in weekday footfall or reduced promotion activity.', 'confidence', 'low')
      ),
      'Did you change opening hours, pricing, staff availability, or pause promotions during this period?',
      v_status
    ) RETURNING id INTO v_diag_id;

    INSERT INTO public.recommendations (
      business_id, diagnostic_id, title, description, business_problem,
      proposed_action, expected_outcome, priority, success_metric, status, created_by
    ) VALUES (
      p_business_id, v_diag_id,
      'Test Targeted Slow-Period Offer',
      'Net revenue fell by ' || ABS(v_rev_growth)::TEXT || '% vs the previous period. Consider testing a time-bound weekday bundle rather than blanket discounts.',
      'Period revenue contraction',
      'Launch a limited weekday combo/bundle and track order count for 30 days.',
      'Hypothesis to evaluate: stabilize or lift weekday order volume next period.',
      'high',
      'weekday_avg_revenue_paise',
      v_rec_status,
      auth.uid()
    );
    v_created := v_created + 1;
    v_diag_ids := array_append(v_diag_ids, v_diag_id);
  END IF;

  -- Rule 2: Discount ratio >= 8% of gross sales
  IF v_gross > 0 AND (v_discounts::NUMERIC / v_gross::NUMERIC) >= 0.08 THEN
    INSERT INTO public.diagnostics (
      business_id, period_start, period_end, kpi_key, title, summary,
      delta_percent, severity, segmentation, evidence, hypotheses,
      owner_context_question, status
    ) VALUES (
      p_business_id, p_period_start, p_period_end, 'discount_ratio',
      'High Discount Share Observed',
      'Discounts represented ' || ROUND((v_discounts::NUMERIC / v_gross::NUMERIC) * 100, 1)::TEXT || '% of gross sales.',
      ROUND((v_discounts::NUMERIC / v_gross::NUMERIC) * 100, 2),
      'high',
      jsonb_build_object('gross_sales_paise', v_gross, 'discounts_paise', v_discounts),
      jsonb_build_object('discount_ratio_pct', ROUND((v_discounts::NUMERIC / v_gross::NUMERIC) * 100, 2), 'owner_notes', v_notes),
      jsonb_build_array(
        jsonb_build_object('hypothesis', 'Blanket promo codes or platform discounts may be reducing realized AOV.', 'confidence', 'medium')
      ),
      'Were discounts driven by delivery platforms, seasonal offers, or staff overrides?',
      v_status
    ) RETURNING id INTO v_diag_id;

    INSERT INTO public.recommendations (
      business_id, diagnostic_id, title, description, business_problem,
      proposed_action, expected_outcome, priority, success_metric, status, created_by
    ) VALUES (
      p_business_id, v_diag_id,
      'Shift From Flat Discounts to Minimum-Order Bundles',
      'Consider replacing open-ended discounts with threshold-based offers to help protect margin.',
      'Elevated discount ratio',
      'Set a minimum bill threshold for promotional discounts and review next period.',
      'Hypothesis to evaluate: lower discount share while maintaining order count.',
      'high',
      'discount_ratio',
      v_rec_status,
      auth.uid()
    );
    v_created := v_created + 1;
    v_diag_ids := array_append(v_diag_ids, v_diag_id);
  END IF;

  -- Rule 3: Salon no-show rate >= 15%
  IF v_noshow IS NOT NULL AND v_noshow >= 15.0 THEN
    INSERT INTO public.diagnostics (
      business_id, period_start, period_end, kpi_key, title, summary,
      delta_percent, severity, evidence, hypotheses,
      owner_context_question, status
    ) VALUES (
      p_business_id, p_period_start, p_period_end, 'no_show_rate',
      'Elevated Appointment No-Show Rate (' || v_noshow::TEXT || '%)',
      'A noticeable share of scheduled appointments were marked as no-show.',
      v_noshow,
      'medium',
      v_kpi->'salon_metrics',
      jsonb_build_array(
        jsonb_build_object('hypothesis', 'Clients may be missing appointments without automated reminders.', 'confidence', 'medium')
      ),
      'Do you currently confirm bookings via WhatsApp or phone 2 hours before arrival?',
      v_status
    ) RETURNING id INTO v_diag_id;

    INSERT INTO public.recommendations (
      business_id, diagnostic_id, title, description, business_problem,
      proposed_action, expected_outcome, priority, success_metric, status, created_by
    ) VALUES (
      p_business_id, v_diag_id,
      'Test Same-Day Booking Reminders',
      'Send a brief consent-based WhatsApp reminder 2 hours before scheduled slots.',
      'Appointment no-shows',
      'Pilot reminder confirmation for peak weekend slots over 4 weeks.',
      'Hypothesis to evaluate: compare no-show rate next period vs baseline.',
      'medium',
      'no_show_rate',
      v_rec_status,
      auth.uid()
    );
    v_created := v_created + 1;
    v_diag_ids := array_append(v_diag_ids, v_diag_id);
  END IF;

  -- Rule 4: Expense ratio >= 45%
  IF v_expense_ratio IS NOT NULL AND v_expense_ratio >= 45.0 THEN
    INSERT INTO public.diagnostics (
      business_id, period_start, period_end, kpi_key, title, summary,
      delta_percent, severity, evidence, hypotheses,
      owner_context_question, status
    ) VALUES (
      p_business_id, p_period_start, p_period_end, 'expense_ratio',
      'Expenses High Relative to Net Revenue (' || v_expense_ratio::TEXT || '%)',
      'Recorded expenses reached ' || v_expense_ratio::TEXT || '% of net revenue.',
      v_expense_ratio,
      'medium',
      jsonb_build_object('expenses_by_category', v_kpi->'expenses_by_category'),
      jsonb_build_array(
        jsonb_build_object('hypothesis', 'One-time purchases or seasonal rent/utility bills may be included in this period.', 'confidence', 'low')
      ),
      'Were there any one-time repairs, bulk stock purchases, or annual bills paid this period?',
      v_status
    ) RETURNING id INTO v_diag_id;
    v_created := v_created + 1;
    v_diag_ids := array_append(v_diag_ids, v_diag_id);
  END IF;

  -- Rule 5: Repeat customer rate < 30% (requires >= 10 identified customers)
  IF v_identified_cust >= 10 AND v_repeat_rate IS NOT NULL AND v_repeat_rate < 30.0 THEN
    INSERT INTO public.diagnostics (
      business_id, period_start, period_end, kpi_key, title, summary,
      delta_percent, severity, evidence, hypotheses,
      owner_context_question, status
    ) VALUES (
      p_business_id, p_period_start, p_period_end, 'repeat_rate',
      'Opportunity to Improve Repeat Visits (' || v_repeat_rate::TEXT || '%)',
      'Less than 30% of identified QR customers returned from a prior period.',
      v_repeat_rate,
      'medium',
      v_kpi->'customers',
      jsonb_build_array(
        jsonb_build_object('hypothesis', 'Low QR scan coverage or lack of a simple repeat-visit nudge may contribute.', 'confidence', 'low')
      ),
      'Did staff invite returning guests to scan the check-in QR at billing?',
      v_status
    ) RETURNING id INTO v_diag_id;
    v_created := v_created + 1;
    v_diag_ids := array_append(v_diag_ids, v_diag_id);
  END IF;

  INSERT INTO public.audit_logs (
    actor_id, business_id, action, entity_type, new_values, reason, source
  ) VALUES (
    auth.uid(),
    p_business_id,
    'diagnostics_run',
    'diagnostics',
    jsonb_build_object('created', v_created, 'auto_publish', p_auto_publish, 'period_start', p_period_start, 'period_end', p_period_end),
    'Ran automated diagnostics engine',
    'rpc'
  );

  RETURN jsonb_build_object('success', true, 'diagnostics_created', v_created, 'diagnostic_ids', v_diag_ids);
END;
$$;

-- Outcome evaluation loop for linked recommendations
CREATE OR REPLACE FUNCTION public.evaluate_recommendation_outcomes_rpc(
  p_business_id UUID,
  p_eval_start DATE,
  p_eval_end DATE
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_kpi JSONB;
  v_rec RECORD;
  v_evaluated INTEGER := 0;
  v_before NUMERIC;
  v_after NUMERIC;
  v_result TEXT;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Only active Super Admin can evaluate recommendation outcomes.';
  END IF;

  v_kpi := public.get_kpi_snapshot_rpc(p_business_id, p_eval_start, p_eval_end, NULL, NULL);

  FOR v_rec IN
    SELECT r.id, r.success_metric, d.delta_percent AS baseline_val, d.evidence
    FROM public.recommendations r
    JOIN public.diagnostics d ON d.id = r.diagnostic_id
    WHERE r.business_id = p_business_id
      AND r.status IN ('approved', 'in_progress', 'completed')
  LOOP
    v_before := v_rec.baseline_val;
    v_after := CASE v_rec.success_metric
      WHEN 'discount_ratio' THEN
        CASE WHEN COALESCE((v_kpi->>'gross_sales_paise')::BIGINT, 0) > 0
             THEN ROUND(((v_kpi->>'discounts_paise')::NUMERIC / (v_kpi->>'gross_sales_paise')::NUMERIC) * 100, 2)
             ELSE NULL END
      WHEN 'no_show_rate' THEN (v_kpi->'salon_metrics'->>'no_show_rate_pct')::NUMERIC
      WHEN 'weekday_avg_revenue_paise' THEN (v_kpi->>'weekday_avg_revenue_paise')::NUMERIC
      ELSE NULL
    END;

    IF v_after IS NOT NULL THEN
      v_result := CASE
        WHEN v_rec.success_metric IN ('discount_ratio', 'no_show_rate') AND v_before IS NOT NULL THEN
          CASE WHEN v_after < v_before THEN 'improved' WHEN v_after > v_before THEN 'declined' ELSE 'unchanged' END
        ELSE 'recorded'
      END;

      UPDATE public.recommendations
      SET status = 'evaluated',
          outcome = 'Metric (' || v_rec.success_metric || ') evaluated for ' || p_eval_start || ' to ' || p_eval_end || ': actual=' || v_after::TEXT || COALESCE(' (baseline=' || v_before::TEXT || ')', '') || ' [' || v_result || '].',
          updated_at = NOW()
      WHERE id = v_rec.id;

      v_evaluated := v_evaluated + 1;
    END IF;
  END LOOP;

  RETURN jsonb_build_object('success', true, 'evaluated_count', v_evaluated);
END;
$$;

REVOKE ALL ON FUNCTION public.run_diagnostics_rpc(UUID, DATE, DATE, DATE, DATE, BOOLEAN) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.evaluate_recommendation_outcomes_rpc(UUID, DATE, DATE) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.run_diagnostics_rpc(UUID, DATE, DATE, DATE, DATE, BOOLEAN) TO authenticated;
GRANT EXECUTE ON FUNCTION public.evaluate_recommendation_outcomes_rpc(UUID, DATE, DATE) TO authenticated;
