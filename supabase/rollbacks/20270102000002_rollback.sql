-- Rollback for 20270102000002_custom_register_and_rpc.sql
DROP FUNCTION IF EXISTS public.sync_custom_register_day_rpc(UUID, DATE, JSONB, JSONB);
DROP FUNCTION IF EXISTS public.save_sheet_config_rpc(UUID, JSONB);
DROP TABLE IF EXISTS public.custom_register_days;
DROP TABLE IF EXISTS public.business_sheet_configs;
