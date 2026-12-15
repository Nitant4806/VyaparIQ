-- VyaparIQ Storage Buckets and Additional Setup
-- Run this after the initial schema migration

-- ============================================================================
-- STORAGE BUCKETS
-- ============================================================================

-- Private bucket for business data files (CSV, XLSX uploads)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'business-data',
  'business-data',
  false,
  10485760, -- 10MB
  ARRAY['text/csv', 'application/vnd.ms-excel', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet']
);

-- Private bucket for generated PDF reports
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'reports',
  'reports',
  false,
  52428800, -- 50MB
  ARRAY['application/pdf']
);

-- Private bucket for business logos
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'business-logos',
  'business-logos',
  false,
  5242880, -- 5MB
  ARRAY['image/jpeg', 'image/png', 'image/webp']
);

-- ============================================================================
-- STORAGE POLICIES
-- ============================================================================

-- Business Data Bucket Policies
CREATE POLICY "business_data_admin_all" ON storage.objects
  FOR ALL USING (
    bucket_id = 'business-data' AND
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers cannot access business-data bucket directly (admin only)

-- Reports Bucket Policies
CREATE POLICY "reports_admin_all" ON storage.objects
  FOR ALL USING (
    bucket_id = 'reports' AND
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers can read reports for their business
CREATE POLICY "reports_shopkeeper_read" ON storage.objects
  FOR SELECT USING (
    bucket_id = 'reports' AND
    (storage.foldername(name))[1] IN (
      SELECT business_id::text FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
  );

-- Business Logos Bucket Policies
CREATE POLICY "logos_admin_all" ON storage.objects
  FOR ALL USING (
    bucket_id = 'business-logos' AND
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers can read their business logo
CREATE POLICY "logos_shopkeeper_read" ON storage.objects
  FOR SELECT USING (
    bucket_id = 'business-logos' AND
    (storage.foldername(name))[1] IN (
      SELECT business_id::text FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
  );

-- Shopkeepers can upload their business logo (admin creates business, but owner can update logo)
CREATE POLICY "logos_shopkeeper_upload" ON storage.objects
  FOR INSERT WITH CHECK (
    bucket_id = 'business-logos' AND
    (storage.foldername(name))[1] IN (
      SELECT business_id::text FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active' AND role = 'owner'
    )
  );

-- ============================================================================
-- REALTIME PUBLICATION
-- ============================================================================

-- Enable realtime for key tables
ALTER PUBLICATION supabase_realtime ADD TABLE public.notifications;
ALTER PUBLICATION supabase_realtime ADD TABLE public.reports;
ALTER PUBLICATION supabase_realtime ADD TABLE public.recommendations;
ALTER PUBLICATION supabase_realtime ADD TABLE public.insights;

-- ============================================================================
-- DEFAULT ADMIN USER CREATION HELPER
-- ============================================================================

-- This function can be called after creating the first admin user in Supabase Auth
-- to set their role to 'admin' in the public.users table
-- 
-- Usage: SELECT public.promote_to_admin('user-uuid-from-auth');
CREATE OR REPLACE FUNCTION public.promote_to_admin(p_user_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Check if user exists in auth.users
  IF NOT EXISTS (SELECT 1 FROM auth.users WHERE id = p_user_id) THEN
    RAISE EXCEPTION 'User not found in auth.users';
  END IF;

  -- Upsert into public.users with admin role
  INSERT INTO public.users (id, full_name, role, account_status)
  VALUES (
    p_user_id,
    COALESCE((SELECT raw_user_meta_data->>'full_name' FROM auth.users WHERE id = p_user_id), 'Admin'),
    'admin',
    'active'
  )
  ON CONFLICT (id) DO UPDATE SET
    role = 'admin',
    account_status = 'active',
    updated_at = NOW();
END;
$$;

-- ============================================================================
-- VIEWS FOR COMMON QUERIES
-- ============================================================================

-- View: Business with subscription info
CREATE OR REPLACE VIEW public.v_business_with_subscription AS
SELECT 
  b.*,
  u.full_name as owner_name,
  s.plan_name,
  s.end_date as subscription_end_date,
  s.subscription_status,
  s.subscription_status = 'active' as subscription_active,
  (
    SELECT MAX(created_at) FROM public.data_imports WHERE business_id = b.id
  ) as last_data_upload,
  (
    SELECT MAX(published_at) FROM public.reports WHERE business_id = b.id AND status = 'published'
  ) as last_report_date
FROM public.businesses b
LEFT JOIN public.users u ON b.owner_id = u.id
LEFT JOIN public.subscriptions s ON s.business_id = b.id 
  AND s.created_at = (SELECT MAX(created_at) FROM public.subscriptions WHERE business_id = b.id);

-- View: Daily sales with business info
CREATE OR REPLACE VIEW public.v_daily_sales AS
SELECT 
  ds.*,
  b.business_name,
  b.category
FROM public.daily_summaries ds
JOIN public.businesses b ON ds.business_id = b.id;

-- View: Published reports with version info
CREATE OR REPLACE VIEW public.v_published_reports AS
SELECT 
  r.*,
  rv.report_content,
  rv.pdf_file_path,
  rv.version_number,
  rv.created_at as version_created_at
FROM public.reports r
JOIN public.report_versions rv ON rv.report_id = r.id AND rv.version_number = r.current_version
WHERE r.status = 'published';

-- ============================================================================
-- SAMPLE DATA (for development only - remove in production)
-- ============================================================================

-- Sample business categories reference
INSERT INTO public.businesses (id, business_name, category, owner_id, city, state, status)
SELECT 
  gen_random_uuid(),
  'Demo Restaurant',
  'restaurant',
  auth.uid(),
  'Gandhinagar',
  'Gujarat',
  'active'
WHERE EXISTS (SELECT 1 FROM auth.users WHERE id = auth.uid())
ON CONFLICT DO NOTHING;

-- Grant usage on schema to authenticated users
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO authenticated;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA public TO authenticated;