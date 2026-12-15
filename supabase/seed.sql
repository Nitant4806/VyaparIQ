-- ============================================================================
-- VyaparIQ Synthetic Development Seed Data (SAFE FOR LOCAL/STAGING TESTING)
-- ============================================================================
-- Note: Creates two isolated test businesses (Restaurant & Salon) ONLY if
-- matching auth.users accounts exist, or via deterministic UUIDs for SQL testing.
-- Never store real customer data or hardcoded production credentials in seed.sql.

DO $$
DECLARE
  v_admin_id UUID := '00000000-0000-0000-0000-000000000001';
  v_owner_a UUID := '00000000-0000-0000-0000-000000000002';
  v_owner_b UUID := '00000000-0000-0000-0000-000000000003';
  v_biz_a UUID := '10000000-0000-0000-0000-000000000001';
  v_biz_b UUID := '10000000-0000-0000-0000-000000000002';
BEGIN
  -- Seed only when test auth users exist in auth.users
  IF EXISTS (SELECT 1 FROM auth.users WHERE id = v_admin_id)
     AND EXISTS (SELECT 1 FROM auth.users WHERE id = v_owner_a)
     AND EXISTS (SELECT 1 FROM auth.users WHERE id = v_owner_b) THEN

    INSERT INTO public.users (id, full_name, role, account_status)
    VALUES
      (v_admin_id, 'Synthetic Super Admin', 'admin', 'active'),
      (v_owner_a, 'Synthetic Restaurant Owner', 'shopkeeper', 'active'),
      (v_owner_b, 'Synthetic Salon Owner', 'shopkeeper', 'active')
    ON CONFLICT (id) DO NOTHING;

    INSERT INTO public.businesses (id, business_name, category, owner_id, city, state, status)
    VALUES
      (v_biz_a, 'Synthetic Spice Kitchen', 'restaurant', v_owner_a, 'Gandhinagar', 'Gujarat', 'active'),
      (v_biz_b, 'Synthetic Glow Studio', 'salon', v_owner_b, 'Ahmedabad', 'Gujarat', 'active')
    ON CONFLICT (id) DO NOTHING;

    INSERT INTO public.business_memberships (user_id, business_id, role, status)
    VALUES
      (v_owner_a, v_biz_a, 'owner', 'active'),
      (v_owner_b, v_biz_b, 'owner', 'active')
    ON CONFLICT (user_id, business_id) DO NOTHING;
  END IF;
END $$;
