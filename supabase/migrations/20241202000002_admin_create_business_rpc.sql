-- ============================================================================
-- MIGRATION: Admin RPC to create a business for an already-registered user
-- ============================================================================
-- Allows Super Admins to create a business, membership, and subscription
-- directly from the Flutter app by looking up the owner's email in auth.users
-- without requiring a deployed Edge Function.
-- ============================================================================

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
  p_price_paise INTEGER DEFAULT 99900
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_owner_id UUID;
  v_business_id UUID;
  v_clean_email TEXT;
BEGIN
  -- 1. Verify caller is an active admin
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Unauthorized: only active admins can create businesses.';
  END IF;

  v_clean_email := lower(trim(COALESCE(p_owner_email, '')));
  IF v_clean_email = '' THEN
    RAISE EXCEPTION 'Owner email is required.';
  END IF;

  -- 2. Look up existing Supabase Auth user by email
  SELECT id
  INTO v_owner_id
  FROM auth.users
  WHERE lower(email) = v_clean_email
  LIMIT 1;

  IF v_owner_id IS NULL THEN
    RAISE EXCEPTION 'USER_NOT_FOUND: No registered user found for email "%". Please create the user in Supabase Authentication -> Users first.', v_clean_email;
  END IF;

  -- 3. Ensure public.users profile exists (preserve existing role if already set)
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

  -- 4. Create the business
  INSERT INTO public.businesses (
    business_name,
    category,
    owner_id,
    address,
    city,
    state,
    status
  )
  VALUES (
    trim(p_business_name),
    p_category,
    v_owner_id,
    NULLIF(trim(COALESCE(p_address, '')), ''),
    NULLIF(trim(COALESCE(p_city, '')), ''),
    NULLIF(trim(COALESCE(p_state, '')), ''),
    'active'
  )
  RETURNING id INTO v_business_id;

  -- 5. Create owner membership
  INSERT INTO public.business_memberships (user_id, business_id, role, status)
  VALUES (v_owner_id, v_business_id, 'owner', 'active')
  ON CONFLICT (user_id, business_id) DO UPDATE
  SET role = 'owner', status = 'active';

  -- 6. Create initial 30-day subscription
  INSERT INTO public.subscriptions (
    business_id,
    plan_name,
    start_date,
    end_date,
    price_paise,
    payment_status,
    subscription_status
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

  RETURN jsonb_build_object(
    'success', true,
    'business_id', v_business_id,
    'owner_id', v_owner_id
  );
END;
$$;

REVOKE ALL ON FUNCTION public.admin_create_business_for_owner(TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, INTEGER) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.admin_create_business_for_owner(TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, INTEGER) TO authenticated;
