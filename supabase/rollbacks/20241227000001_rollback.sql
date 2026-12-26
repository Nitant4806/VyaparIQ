-- Rollback for 20241227000001_customer_crm_and_rec_actions.sql
DROP FUNCTION IF EXISTS public.rotate_business_qr_token_rpc(UUID);
DROP FUNCTION IF EXISTS public.get_customer_crm_rpc(UUID, INTEGER, INTEGER);
DROP FUNCTION IF EXISTS public.update_recommendation_action_rpc(UUID, TEXT, TEXT);

ALTER TABLE public.recommendations
  DROP COLUMN IF EXISTS owner_action_at,
  DROP COLUMN IF EXISTS owner_action_by,
  DROP COLUMN IF EXISTS rejection_reason,
  DROP COLUMN IF EXISTS owner_note;
