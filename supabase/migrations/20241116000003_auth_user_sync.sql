-- ============================================================================
-- MIGRATION: Sync auth.users -> public.users
-- ============================================================================
-- Fixes the "login redirects back to sign-in" issue:
-- signInWithEmail() authenticates against auth.users, then reads the profile
-- from public.users. Without this trigger, accounts created before/without a
-- public.users row make every login fail with USER_NOT_FOUND.
--
-- NOTE: public.users has NO email column (see initial schema). Only
-- id / full_name / role / account_status are populated here.
-- ============================================================================

-- Trigger function: runs as table owner (SECURITY DEFINER) so it bypasses
-- the users_admin_insert RLS policy, which cannot be satisfied by a
-- brand-new user who has no profile row yet.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.users (id, full_name, role, account_status)
  VALUES (
    NEW.id,
    COALESCE(
      NULLIF(NEW.raw_user_meta_data ->> 'full_name', ''),
      NULLIF(NEW.raw_user_meta_data ->> 'name', ''),
      split_part(COALESCE(NEW.email, 'user'), '@', 1)
    ),
    'shopkeeper',
    'active'
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Backfill: create profiles for auth users that already exist
-- (accounts created before this migration ran).
INSERT INTO public.users (id, full_name, role, account_status)
SELECT
  u.id,
  COALESCE(
    NULLIF(u.raw_user_meta_data ->> 'full_name', ''),
    NULLIF(u.raw_user_meta_data ->> 'name', ''),
    split_part(COALESCE(u.email, 'user'), '@', 1)
  ),
  'shopkeeper',
  'active'
FROM auth.users u
LEFT JOIN public.users pu ON pu.id = u.id
WHERE pu.id IS NULL
ON CONFLICT (id) DO NOTHING;

-- Promote your founder/admin account after running this migration:
--   SELECT public.promote_to_admin('<your-auth-user-uuid>');
