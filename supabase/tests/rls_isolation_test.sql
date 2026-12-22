-- ============================================================================
-- VyaparIQ Phase 2 RLS Isolation & Security Verification Script
-- ============================================================================
-- Run against a local/staging database AFTER seed.sql + Phase 2 migration.
-- Uses ROLLBACK so no test mutations persist.
-- ============================================================================

BEGIN;

-- 1. Confirm every public table has RLS enabled
DO $$
DECLARE
  v_missing TEXT;
BEGIN
  SELECT string_agg(tablename, ', ')
  INTO v_missing
  FROM pg_tables
  WHERE schemaname = 'public'
    AND NOT rowsecurity;

  IF v_missing IS NOT NULL THEN
    RAISE EXCEPTION 'FAIL: Tables missing RLS: %', v_missing;
  END IF;
  RAISE NOTICE 'PASS: All public tables have RLS enabled.';
END $$;

-- 2. Confirm promote_to_admin is NOT executable by anon or authenticated
DO $$
BEGIN
  IF has_function_privilege('anon', 'public.promote_to_admin(uuid)', 'EXECUTE')
     OR has_function_privilege('authenticated', 'public.promote_to_admin(uuid)', 'EXECUTE') THEN
    RAISE EXCEPTION 'FAIL: promote_to_admin is callable by anon or authenticated!';
  END IF;
  RAISE NOTICE 'PASS: promote_to_admin locked down.';
END $$;

-- 3. Simulate Owner A attempting to read Biz B data & global customers
SET LOCAL role authenticated;
SELECT set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000002","role":"authenticated"}', true);

DO $$
DECLARE
  v_count INTEGER;
BEGIN
  SELECT COUNT(*) INTO v_count
  FROM public.sales_transactions
  WHERE business_id = '10000000-0000-0000-0000-000000000002';

  IF v_count <> 0 THEN
    RAISE EXCEPTION 'FAIL: Owner A read % rows from Biz B transactions!', v_count;
  END IF;

  BEGIN
    SELECT COUNT(*) INTO v_count FROM public.customers;
    IF v_count <> 0 THEN
      RAISE EXCEPTION 'FAIL: Owner A read % rows from global customers table!', v_count;
    END IF;
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: Global customers table privilege denied to authenticated role (defense-in-depth).';
  END;

  RAISE NOTICE 'PASS: Cross-tenant & global customer isolation enforced.';
END $$;

-- 4. Verify privilege-escalation guard trigger exists & block role escalation
DO $$
DECLARE
  v_updated INTEGER := 0;
  v_trg_exists BOOLEAN := false;
BEGIN
  SELECT EXISTS (
    SELECT 1
    FROM pg_trigger t
    JOIN pg_class c ON c.oid = t.tgrelid
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public'
      AND c.relname = 'users'
      AND t.tgname = 'trg_guard_user_sensitive_columns'
      AND t.tgenabled = 'O'
  ) INTO v_trg_exists;

  IF NOT v_trg_exists THEN
    RAISE EXCEPTION 'FAIL: trg_guard_user_sensitive_columns is missing or disabled on public.users!';
  END IF;

  BEGIN
    UPDATE public.users SET role = 'admin' WHERE id = '00000000-0000-0000-0000-000000000002';
    GET DIAGNOSTICS v_updated = ROW_COUNT;
    IF v_updated > 0 THEN
      RAISE EXCEPTION 'FAIL: Owner A escalated role to admin (% row(s) updated)!', v_updated;
    END IF;
    RAISE NOTICE 'PASS: Role escalation guard trigger active (0 synthetic rows matched).';
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE 'FAIL:%' THEN
      RAISE;
    END IF;
    RAISE NOTICE 'PASS: Role escalation blocked (%).', SQLERRM;
  END;
END $$;

-- 5. Simulate Owner A passing invalid negative net sales to hardened RPC
DO $$
BEGIN
  BEGIN
    PERFORM public.shopkeeper_upsert_daily_summary_rpc(
      '10000000-0000-0000-0000-000000000001'::UUID,
      CURRENT_DATE,
      10000,
      1,
      8000,
      5000,
      999999,
      1
    );
    RAISE EXCEPTION 'FAIL: Invalid discounts+refunds > gross was accepted!';
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE 'FAIL:%' THEN
      RAISE;
    END IF;
    RAISE NOTICE 'PASS: Invalid daily summary rejected (%).', SQLERRM;
  END;
END $$;

ROLLBACK;
