-- Rollback for 20270102000001_owner_data_sheet_rpcs.sql
DROP FUNCTION IF EXISTS public.shopkeeper_upsert_product_rpc(UUID, TEXT, TEXT, BIGINT, BIGINT, TEXT, UUID);
DROP FUNCTION IF EXISTS public.shopkeeper_delete_expense_rpc(UUID, UUID);
DROP FUNCTION IF EXISTS public.shopkeeper_upsert_expense_rpc(UUID, DATE, TEXT, BIGINT, TEXT, UUID);
