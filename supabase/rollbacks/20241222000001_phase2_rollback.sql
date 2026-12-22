-- ============================================================================
-- MANUAL ROLLBACK ONLY: VyaparIQ Phase 2 Core Schema & RLS Migration
-- ============================================================================
-- WARNING: Review carefully before executing in production. Dropping newly
-- created tables removes any Phase 2 records inserted after migration.
-- Execute only inside a staging check or approved incident rollback.
-- ============================================================================

BEGIN;

DROP FUNCTION IF EXISTS public.submit_diagnostic_context_rpc(UUID, TEXT);
DROP FUNCTION IF EXISTS public.user_has_business_role(UUID, TEXT[]);

-- Drop Phase 2 tables in reverse dependency order
DROP TABLE IF EXISTS public.campaign_results;
DROP TABLE IF EXISTS public.campaigns;
ALTER TABLE public.recommendations DROP COLUMN IF EXISTS diagnostic_id;
DROP TABLE IF EXISTS public.diagnostics;
DROP TABLE IF EXISTS public.targets;
DROP TABLE IF EXISTS public.feedback;
DROP TABLE IF EXISTS public.appointments;
DROP TABLE IF EXISTS public.customer_visits;
DROP TABLE IF EXISTS public.business_customers;
DROP TABLE IF EXISTS public.customers;
DROP TABLE IF EXISTS public.shifts;
ALTER TABLE public.sales_transactions DROP COLUMN IF EXISTS employee_id;
ALTER TABLE public.sales_transactions DROP COLUMN IF EXISTS customer_id;
ALTER TABLE public.sales_transactions DROP COLUMN IF EXISTS tx_status;
ALTER TABLE public.sales_transactions DROP COLUMN IF EXISTS commission_paise;
ALTER TABLE public.sales_transactions DROP COLUMN IF EXISTS channel;
ALTER TABLE public.sales_transactions DROP COLUMN IF EXISTS tax_paise;
ALTER TABLE public.sales_transactions DROP COLUMN IF EXISTS branch_id;
ALTER TABLE public.sales_items DROP COLUMN IF EXISTS service_id;
ALTER TABLE public.daily_summaries DROP COLUMN IF EXISTS branch_id;
ALTER TABLE public.expenses DROP COLUMN IF EXISTS branch_id;
DROP TABLE IF EXISTS public.employees;
DROP TABLE IF EXISTS public.stock_movements;
DROP TABLE IF EXISTS public.inventory_items;
DROP TABLE IF EXISTS public.recipes;
DROP TABLE IF EXISTS public.ingredients;
DROP TABLE IF EXISTS public.services;
DROP TABLE IF EXISTS public.branches;

-- Revert additive columns on existing tables
ALTER TABLE public.audit_logs
  DROP COLUMN IF EXISTS source,
  DROP COLUMN IF EXISTS user_agent,
  DROP COLUMN IF EXISTS ip_address;

DROP INDEX IF EXISTS public.idx_daily_notes_biz_date_type;
ALTER TABLE public.daily_notes DROP COLUMN IF EXISTS note_type;

DROP INDEX IF EXISTS public.idx_businesses_qr_token;
ALTER TABLE public.businesses
  DROP COLUMN IF EXISTS soft_deleted_at,
  DROP COLUMN IF EXISTS qr_token,
  DROP COLUMN IF EXISTS subscription_tier,
  DROP COLUMN IF EXISTS opening_hours,
  DROP COLUMN IF EXISTS gstin;

COMMIT;
