-- Rollback for 20270102000003_restaurant_purchase_sheet.sql
-- Safe additive rollback: removes only kitchen purchase sheet tables/RPCs.
-- Tagged '[KITCHEN-SHEET]' rows in public.expenses are preserved for audit safety.

DROP FUNCTION IF EXISTS public.sync_restaurant_purchase_day_rpc(UUID, DATE, JSONB, JSONB, TEXT);
DROP FUNCTION IF EXISTS public.save_restaurant_purchase_config_rpc(UUID, JSONB);
DROP TABLE IF EXISTS public.restaurant_purchase_days;
DROP TABLE IF EXISTS public.restaurant_purchase_configs;
