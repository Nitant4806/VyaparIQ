-- ============================================================================
-- VyaparIQ Migration: Owner In-App Data Sheet (Excel-like) Guarded RPCs
-- ============================================================================
-- Enables business owners/managers (and admins) to safely manage their own
-- Expenses and Menu/Product/Service catalog directly inside the app while
-- keeping direct table writes locked down under RLS.
-- Every mutation checks role + tenant access and writes to public.audit_logs.
-- Daily Sales writes continue using the hardened shopkeeper_upsert_daily_summary_rpc.
-- ============================================================================

-- 1. Upsert Expense (create or update)
CREATE OR REPLACE FUNCTION public.shopkeeper_upsert_expense_rpc(
  p_business_id UUID,
  p_expense_date DATE,
  p_expense_category TEXT,
  p_amount_paise BIGINT,
  p_description TEXT DEFAULT NULL,
  p_id UUID DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_clean_cat TEXT := NULLIF(BTRIM(COALESCE(p_expense_category, '')), '');
  v_clean_desc TEXT := NULLIF(BTRIM(COALESCE(p_description, '')), '');
  v_row public.expenses%ROWTYPE;
  v_action TEXT;
BEGIN
  IF NOT (
    public.is_admin()
    OR public.user_has_business_role(p_business_id, ARRAY['owner', 'manager'])
  ) THEN
    RAISE EXCEPTION 'Unauthorized: owner, manager, or admin role required.';
  END IF;

  IF v_clean_cat IS NULL THEN
    RAISE EXCEPTION 'Expense category is required.';
  END IF;

  IF p_amount_paise IS NULL OR p_amount_paise <= 0 THEN
    RAISE EXCEPTION 'Expense amount must be greater than zero.';
  END IF;

  IF p_expense_date IS NULL OR p_expense_date > (NOW() AT TIME ZONE 'Asia/Kolkata')::DATE THEN
    RAISE EXCEPTION 'Expense date cannot be empty or in the future (IST).';
  END IF;

  IF p_id IS NOT NULL THEN
    UPDATE public.expenses
    SET
      expense_date = p_expense_date,
      expense_category = v_clean_cat,
      amount_paise = p_amount_paise::INTEGER,
      description = v_clean_desc
    WHERE id = p_id
      AND business_id = p_business_id
    RETURNING * INTO v_row;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'Expense % not found for this business.', p_id;
    END IF;
    v_action := 'expense_updated';
  ELSE
    INSERT INTO public.expenses (
      business_id, expense_category, expense_date, amount_paise, description
    ) VALUES (
      p_business_id, v_clean_cat, p_expense_date, p_amount_paise::INTEGER, v_clean_desc
    )
    RETURNING * INTO v_row;
    v_action := 'expense_created';
  END IF;

  INSERT INTO public.audit_logs (
    actor_id, business_id, action, entity_type, entity_id, new_values, reason, source
  ) VALUES (
    auth.uid(),
    p_business_id,
    v_action,
    'expenses',
    v_row.id,
    jsonb_build_object(
      'expense_date', v_row.expense_date,
      'expense_category', v_row.expense_category,
      'amount_paise', v_row.amount_paise
    ),
    'Owner in-app Data Sheet entry',
    'rpc'
  );

  RETURN to_jsonb(v_row);
END;
$$;

-- 2. Delete Expense (owner/manager/admin only, tenant-checked)
CREATE OR REPLACE FUNCTION public.shopkeeper_delete_expense_rpc(
  p_business_id UUID,
  p_expense_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_deleted public.expenses%ROWTYPE;
BEGIN
  IF NOT (
    public.is_admin()
    OR public.user_has_business_role(p_business_id, ARRAY['owner', 'manager'])
  ) THEN
    RAISE EXCEPTION 'Unauthorized: owner, manager, or admin role required.';
  END IF;

  DELETE FROM public.expenses
  WHERE id = p_expense_id
    AND business_id = p_business_id
  RETURNING * INTO v_deleted;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Expense % not found for this business.', p_expense_id;
  END IF;

  INSERT INTO public.audit_logs (
    actor_id, business_id, action, entity_type, entity_id, old_values, reason, source
  ) VALUES (
    auth.uid(),
    p_business_id,
    'expense_deleted',
    'expenses',
    v_deleted.id,
    to_jsonb(v_deleted),
    'Owner deleted expense row in Data Sheet',
    'rpc'
  );

  RETURN jsonb_build_object('success', true, 'id', v_deleted.id);
END;
$$;

-- 3. Upsert Product / Menu Item / Service (catalog sheet)
CREATE OR REPLACE FUNCTION public.shopkeeper_upsert_product_rpc(
  p_business_id UUID,
  p_product_name TEXT,
  p_category TEXT DEFAULT NULL,
  p_selling_price_paise BIGINT DEFAULT 0,
  p_unit_cost_paise BIGINT DEFAULT NULL,
  p_status TEXT DEFAULT 'active',
  p_id UUID DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_clean_name TEXT := NULLIF(BTRIM(COALESCE(p_product_name, '')), '');
  v_clean_cat TEXT := NULLIF(BTRIM(COALESCE(p_category, '')), '');
  v_clean_status TEXT := LOWER(BTRIM(COALESCE(p_status, 'active')));
  v_row public.products%ROWTYPE;
  v_action TEXT;
BEGIN
  IF NOT (
    public.is_admin()
    OR public.user_has_business_role(p_business_id, ARRAY['owner', 'manager'])
  ) THEN
    RAISE EXCEPTION 'Unauthorized: owner, manager, or admin role required.';
  END IF;

  IF v_clean_name IS NULL THEN
    RAISE EXCEPTION 'Item or service name is required.';
  END IF;

  IF p_selling_price_paise IS NULL OR p_selling_price_paise < 0 THEN
    RAISE EXCEPTION 'Selling price cannot be negative.';
  END IF;

  IF p_unit_cost_paise IS NOT NULL AND p_unit_cost_paise < 0 THEN
    RAISE EXCEPTION 'Unit cost cannot be negative.';
  END IF;

  IF v_clean_status NOT IN ('active', 'inactive', 'discontinued') THEN
    RAISE EXCEPTION 'Invalid status "%".', p_status;
  END IF;

  IF p_id IS NOT NULL THEN
    UPDATE public.products
    SET
      product_name = v_clean_name,
      category = v_clean_cat,
      selling_price_paise = p_selling_price_paise::INTEGER,
      unit_cost_paise = CASE WHEN p_unit_cost_paise IS NULL THEN NULL ELSE p_unit_cost_paise::INTEGER END,
      status = v_clean_status,
      updated_at = NOW()
    WHERE id = p_id
      AND business_id = p_business_id
    RETURNING * INTO v_row;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'Catalog item % not found for this business.', p_id;
    END IF;
    v_action := 'product_updated';
  ELSE
    INSERT INTO public.products (
      business_id, product_name, category, selling_price_paise, unit_cost_paise, status
    ) VALUES (
      p_business_id,
      v_clean_name,
      v_clean_cat,
      p_selling_price_paise::INTEGER,
      CASE WHEN p_unit_cost_paise IS NULL THEN NULL ELSE p_unit_cost_paise::INTEGER END,
      v_clean_status
    )
    RETURNING * INTO v_row;
    v_action := 'product_created';
  END IF;

  INSERT INTO public.audit_logs (
    actor_id, business_id, action, entity_type, entity_id, new_values, reason, source
  ) VALUES (
    auth.uid(),
    p_business_id,
    v_action,
    'products',
    v_row.id,
    jsonb_build_object(
      'product_name', v_row.product_name,
      'category', v_row.category,
      'selling_price_paise', v_row.selling_price_paise,
      'unit_cost_paise', v_row.unit_cost_paise,
      'status', v_row.status
    ),
    'Owner in-app Data Sheet catalog update',
    'rpc'
  );

  RETURN to_jsonb(v_row);
END;
$$;

-- 4. Least-privilege grants
REVOKE ALL ON FUNCTION public.shopkeeper_upsert_expense_rpc(UUID, DATE, TEXT, BIGINT, TEXT, UUID) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.shopkeeper_delete_expense_rpc(UUID, UUID) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.shopkeeper_upsert_product_rpc(UUID, TEXT, TEXT, BIGINT, BIGINT, TEXT, UUID) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.shopkeeper_upsert_expense_rpc(UUID, DATE, TEXT, BIGINT, TEXT, UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.shopkeeper_delete_expense_rpc(UUID, UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.shopkeeper_upsert_product_rpc(UUID, TEXT, TEXT, BIGINT, BIGINT, TEXT, UUID) TO authenticated;
