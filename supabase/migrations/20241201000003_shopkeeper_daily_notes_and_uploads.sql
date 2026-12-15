-- VyaparIQ Migration 3: Shopkeeper Daily Notes, Daily CSV Uploads & Plan Purchases

-- ============================================================================
-- DAILY NOTES (Shopkeeper comments per day for Admin & own reference)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.daily_notes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  note_date DATE NOT NULL,
  comment TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(business_id, note_date)
);

CREATE INDEX IF NOT EXISTS idx_daily_notes_business_date
  ON public.daily_notes(business_id, note_date DESC);

ALTER TABLE public.daily_notes ENABLE ROW LEVEL SECURITY;

GRANT SELECT, INSERT, UPDATE ON public.daily_notes TO authenticated;

DROP POLICY IF EXISTS "daily_notes_admin_all" ON public.daily_notes;
CREATE POLICY "daily_notes_admin_all" ON public.daily_notes
  FOR ALL USING (public.is_admin());

DROP POLICY IF EXISTS "daily_notes_shopkeeper_read" ON public.daily_notes;
CREATE POLICY "daily_notes_shopkeeper_read" ON public.daily_notes
  FOR SELECT USING (public.user_has_business_access(business_id));

DROP POLICY IF EXISTS "daily_notes_shopkeeper_write" ON public.daily_notes;
CREATE POLICY "daily_notes_shopkeeper_write" ON public.daily_notes
  FOR INSERT WITH CHECK (
    public.user_has_business_access(business_id)
    AND user_id = auth.uid()
  );

DROP POLICY IF EXISTS "daily_notes_shopkeeper_update" ON public.daily_notes;
CREATE POLICY "daily_notes_shopkeeper_update" ON public.daily_notes
  FOR UPDATE USING (public.user_has_business_access(business_id));

-- NOTE: Per strict multi-tenant RBAC security, business owners have READ-ONLY
-- access to sales_transactions, daily_summaries, data_imports, reports, and
-- subscriptions. Only admins may import/modify sales data or manage plans.
-- Owners may only add daily comments in daily_notes or request updates via
-- admin notifications.
