-- ============================================================================
-- MIGRATION: Shopkeeper Daily Summary Upload RPC (Tenant-Isolated)
-- ============================================================================
-- Allows an authorized business owner/member to upload daily summary records
-- for their own business so their dashboard & charts update immediately.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.shopkeeper_upsert_daily_summary_rpc(
  p_business_id UUID,
  p_summary_date DATE,
  p_total_sales_paise INTEGER,
  p_total_orders INTEGER,
  p_total_discounts_paise INTEGER DEFAULT 0,
  p_total_refunds_paise INTEGER DEFAULT 0,
  p_net_sales_paise INTEGER DEFAULT NULL,
  p_total_customers INTEGER DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_net INTEGER;
BEGIN
  IF NOT (public.is_admin() OR public.user_has_business_access(p_business_id)) THEN
    RAISE EXCEPTION 'Unauthorized: you do not have access to this business.';
  END IF;

  IF p_total_sales_paise < 0 OR p_total_orders < 0 OR p_total_discounts_paise < 0 OR p_total_refunds_paise < 0 THEN
    RAISE EXCEPTION 'Invalid negative metrics are not allowed.';
  END IF;

  v_net := COALESCE(p_net_sales_paise, p_total_sales_paise - p_total_discounts_paise - p_total_refunds_paise);

  INSERT INTO public.daily_summaries (
    business_id,
    summary_date,
    total_sales_paise,
    total_orders,
    total_discounts_paise,
    total_refunds_paise,
    net_sales_paise,
    total_customers,
    data_completeness,
    calculated_at
  )
  VALUES (
    p_business_id,
    p_summary_date,
    p_total_sales_paise,
    p_total_orders,
    p_total_discounts_paise,
    p_total_refunds_paise,
    v_net,
    p_total_customers,
    'complete',
    NOW()
  )
  ON CONFLICT (business_id, summary_date) DO UPDATE
  SET
    total_sales_paise = EXCLUDED.total_sales_paise,
    total_orders = EXCLUDED.total_orders,
    total_discounts_paise = EXCLUDED.total_discounts_paise,
    total_refunds_paise = EXCLUDED.total_refunds_paise,
    net_sales_paise = EXCLUDED.net_sales_paise,
    total_customers = COALESCE(EXCLUDED.total_customers, public.daily_summaries.total_customers),
    data_completeness = 'complete',
    calculated_at = NOW();

  RETURN jsonb_build_object('success', true, 'summary_date', p_summary_date);
END;
$$;

REVOKE ALL ON FUNCTION public.shopkeeper_upsert_daily_summary_rpc(UUID, DATE, INTEGER, INTEGER, INTEGER, INTEGER, INTEGER, INTEGER) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.shopkeeper_upsert_daily_summary_rpc(UUID, DATE, INTEGER, INTEGER, INTEGER, INTEGER, INTEGER, INTEGER) TO authenticated;
