-- ============================================================================
-- Hotfix: Explicit least-privilege service_role grants for qr-checkin Function
-- ============================================================================
-- Grants ONLY what the server-side qr-checkin Edge Function needs.
-- Keeps anon and authenticated completely locked down (public.customers stays
-- inaccessible to authenticated/anon).
-- ============================================================================

GRANT USAGE ON SCHEMA public TO service_role;

GRANT SELECT ON public.businesses TO service_role;
GRANT SELECT, INSERT ON public.customers TO service_role;
GRANT SELECT, INSERT, UPDATE ON public.business_customers TO service_role;
GRANT SELECT, INSERT ON public.customer_visits TO service_role;
GRANT INSERT ON public.feedback TO service_role;
