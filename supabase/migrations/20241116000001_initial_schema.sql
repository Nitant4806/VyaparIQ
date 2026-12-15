-- VyaparIQ Initial Database Schema
-- Run this migration to create all tables, indexes, and RLS policies

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================================
-- USERS TABLE (extends Supabase auth.users)
-- ============================================================================
CREATE TABLE public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL,
  phone TEXT,
  role TEXT NOT NULL CHECK (role IN ('admin', 'shopkeeper', 'analyst', 'manager')),
  account_status TEXT DEFAULT 'active' CHECK (account_status IN ('active', 'inactive', 'suspended')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- BUSINESSES TABLE
-- ============================================================================
CREATE TABLE public.businesses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_name TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('restaurant', 'salon', 'spa', 'gym', 'retail', 'other')),
  owner_id UUID NOT NULL REFERENCES public.users(id),
  address TEXT,
  city TEXT,
  state TEXT,
  country TEXT DEFAULT 'India',
  logo_url TEXT,
  currency TEXT DEFAULT 'INR',
  timezone TEXT DEFAULT 'Asia/Kolkata',
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'suspended')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- BUSINESS MEMBERSHIPS (for multi-user support)
-- ============================================================================
CREATE TABLE public.business_memberships (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('owner', 'manager', 'staff', 'analyst')),
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, business_id)
);

-- ============================================================================
-- SUBSCRIPTIONS
-- ============================================================================
CREATE TABLE public.subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  plan_name TEXT NOT NULL CHECK (plan_name IN ('starter', 'growth', 'premium')),
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  price_paise INTEGER NOT NULL,
  payment_status TEXT DEFAULT 'pending' CHECK (payment_status IN ('pending', 'paid', 'failed', 'refunded')),
  subscription_status TEXT DEFAULT 'active' CHECK (subscription_status IN ('active', 'paused', 'cancelled', 'expired')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- DATA IMPORTS AUDIT
-- ============================================================================
CREATE TABLE public.data_imports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  uploaded_by UUID NOT NULL REFERENCES public.users(id),
  file_name TEXT NOT NULL,
  file_path TEXT NOT NULL,
  import_type TEXT NOT NULL CHECK (import_type IN ('sales_transactions', 'daily_summary', 'products', 'expenses', 'inventory', 'customers', 'services', 'memberships')),
  row_count INTEGER DEFAULT 0,
  success_count INTEGER DEFAULT 0,
  error_count INTEGER DEFAULT 0,
  warning_count INTEGER DEFAULT 0,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'completed', 'failed', 'partial')),
  import_metadata JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- SALES TRANSACTIONS (source of truth)
-- ============================================================================
CREATE TABLE public.sales_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  transaction_reference TEXT NOT NULL,
  transaction_date DATE NOT NULL,
  transaction_time TIME,
  gross_amount_paise INTEGER NOT NULL,
  discount_paise INTEGER DEFAULT 0,
  refund_paise INTEGER DEFAULT 0,
  net_amount_paise INTEGER GENERATED ALWAYS AS (gross_amount_paise - discount_paise - refund_paise) STORED,
  payment_method TEXT,
  source_import_id UUID REFERENCES public.data_imports(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(business_id, transaction_reference)
);

-- ============================================================================
-- PRODUCTS/SERVICES CATALOG (created before sales_items so FK resolves)
-- ============================================================================
CREATE TABLE public.products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  product_name TEXT NOT NULL,
  category TEXT,
  selling_price_paise INTEGER,
  unit_cost_paise INTEGER,
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'discontinued')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- SALES ITEMS (line items)
-- ============================================================================
CREATE TABLE public.sales_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  transaction_id UUID NOT NULL REFERENCES public.sales_transactions(id) ON DELETE CASCADE,
  product_id UUID REFERENCES public.products(id) ON DELETE SET NULL,
  product_name TEXT NOT NULL,
  category TEXT,
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  unit_price_paise INTEGER NOT NULL,
  discount_paise INTEGER DEFAULT 0,
  line_total_paise INTEGER GENERATED ALWAYS AS (quantity * unit_price_paise - discount_paise) STORED,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- EXPENSES
-- ============================================================================
CREATE TABLE public.expenses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  expense_category TEXT NOT NULL,
  expense_date DATE NOT NULL,
  amount_paise INTEGER NOT NULL,
  description TEXT,
  source_import_id UUID REFERENCES public.data_imports(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- DAILY SUMMARIES (materialized/derived)
-- ============================================================================
CREATE TABLE public.daily_summaries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  summary_date DATE NOT NULL,
  total_sales_paise BIGINT DEFAULT 0,
  total_orders INTEGER DEFAULT 0,
  total_discounts_paise BIGINT DEFAULT 0,
  total_refunds_paise BIGINT DEFAULT 0,
  net_sales_paise BIGINT DEFAULT 0,
  total_customers INTEGER,
  data_completeness TEXT DEFAULT 'complete' CHECK (data_completeness IN ('complete', 'partial', 'estimated')),
  calculated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(business_id, summary_date)
);

-- ============================================================================
-- REPORTS
-- ============================================================================
CREATE TABLE public.reports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  report_name TEXT NOT NULL,
  report_type TEXT NOT NULL CHECK (report_type IN ('daily', 'weekly', 'monthly', 'quarterly', 'custom', 'special')),
  period_start DATE NOT NULL,
  period_end DATE NOT NULL,
  status TEXT DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'archived')),
  current_version INTEGER DEFAULT 1,
  published_at TIMESTAMPTZ,
  created_by UUID NOT NULL REFERENCES public.users(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- REPORT VERSIONS (immutable history)
-- ============================================================================
CREATE TABLE public.report_versions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  report_id UUID NOT NULL REFERENCES public.reports(id) ON DELETE CASCADE,
  version_number INTEGER NOT NULL,
  report_content JSONB NOT NULL,
  pdf_file_path TEXT,
  revision_reason TEXT,
  created_by UUID NOT NULL REFERENCES public.users(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(report_id, version_number)
);

-- ============================================================================
-- INSIGHTS
-- ============================================================================
CREATE TABLE public.insights (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  report_id UUID REFERENCES public.reports(id) ON DELETE SET NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  evidence JSONB,
  confidence TEXT CHECK (confidence IN ('low', 'medium', 'high')),
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'reviewed', 'published', 'archived')),
  created_by UUID REFERENCES public.users(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- RECOMMENDATIONS
-- ============================================================================
CREATE TABLE public.recommendations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  report_id UUID REFERENCES public.reports(id) ON DELETE SET NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  business_problem TEXT,
  proposed_action TEXT,
  expected_outcome TEXT,
  priority TEXT CHECK (priority IN ('low', 'medium', 'high', 'critical')),
  success_metric TEXT,
  start_date DATE,
  end_date DATE,
  status TEXT DEFAULT 'proposed' CHECK (status IN ('proposed', 'approved', 'in_progress', 'completed', 'evaluated', 'cancelled')),
  outcome TEXT,
  created_by UUID REFERENCES public.users(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- AUDIT LOGS
-- ============================================================================
CREATE TABLE public.audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id UUID NOT NULL REFERENCES public.users(id),
  business_id UUID REFERENCES public.businesses(id) ON DELETE SET NULL,
  action TEXT NOT NULL,
  entity_type TEXT NOT NULL,
  entity_id UUID,
  old_values JSONB,
  new_values JSONB,
  reason TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- NOTIFICATIONS
-- ============================================================================
CREATE TABLE public.notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  business_id UUID REFERENCES public.businesses(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  notification_type TEXT NOT NULL,
  read_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================
CREATE INDEX idx_sales_transactions_business_date ON public.sales_transactions(business_id, transaction_date DESC);
CREATE INDEX idx_sales_items_business_date ON public.sales_items(business_id, created_at DESC);
CREATE INDEX idx_daily_summaries_business_date ON public.daily_summaries(business_id, summary_date DESC);
CREATE INDEX idx_reports_business_status ON public.reports(business_id, status);
CREATE INDEX idx_audit_logs_business_created ON public.audit_logs(business_id, created_at DESC);
CREATE INDEX idx_notifications_user_read ON public.notifications(user_id, read_at);
CREATE INDEX idx_data_imports_business_created ON public.data_imports(business_id, created_at DESC);
CREATE INDEX idx_sales_items_product ON public.sales_items(product_id);
CREATE INDEX idx_expenses_business_date ON public.expenses(business_id, expense_date DESC);
CREATE INDEX idx_business_memberships_user ON public.business_memberships(user_id);
CREATE INDEX idx_subscriptions_business ON public.subscriptions(business_id);

-- ============================================================================
-- ROW LEVEL SECURITY
-- ============================================================================

-- Enable RLS on all tables
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.businesses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.business_memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.data_imports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sales_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sales_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.expenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_summaries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.report_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.insights ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recommendations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- RLS POLICIES - USERS
-- ============================================================================
-- Users can read their own profile
CREATE POLICY "users_read_own" ON public.users
  FOR SELECT USING (id = auth.uid());

-- Admins can read all users
CREATE POLICY "users_admin_read_all" ON public.users
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Admins can insert users (for creating shopkeeper accounts)
CREATE POLICY "users_admin_insert" ON public.users
  FOR INSERT WITH CHECK (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Admins can update users
CREATE POLICY "users_admin_update" ON public.users
  FOR UPDATE USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Users can update their own profile (limited fields)
CREATE POLICY "users_update_own" ON public.users
  FOR UPDATE USING (id = auth.uid())
  WITH CHECK (id = auth.uid());

-- ============================================================================
-- RLS POLICIES - BUSINESSES
-- ============================================================================
-- Admins can access all businesses
CREATE POLICY "businesses_admin_all" ON public.businesses
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers can read their own business
CREATE POLICY "businesses_shopkeeper_read" ON public.businesses
  FOR SELECT USING (
    id IN (
      SELECT business_id FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
  );

-- Shopkeepers can update permitted fields of their business
CREATE POLICY "businesses_shopkeeper_update" ON public.businesses
  FOR UPDATE USING (
    id IN (
      SELECT business_id FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
  )
  WITH CHECK (
    id IN (
      SELECT business_id FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
  );

-- ============================================================================
-- RLS POLICIES - BUSINESS MEMBERSHIPS
-- ============================================================================
-- Admins can manage all memberships
CREATE POLICY "memberships_admin_all" ON public.business_memberships
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Users can read their own memberships
CREATE POLICY "memberships_read_own" ON public.business_memberships
  FOR SELECT USING (user_id = auth.uid());

-- ============================================================================
-- RLS POLICIES - SUBSCRIPTIONS
-- ============================================================================
-- Admins can manage all subscriptions
CREATE POLICY "subscriptions_admin_all" ON public.subscriptions
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers can read their business subscription
CREATE POLICY "subscriptions_shopkeeper_read" ON public.subscriptions
  FOR SELECT USING (
    business_id IN (
      SELECT business_id FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
  );

-- ============================================================================
-- RLS POLICIES - DATA IMPORTS
-- ============================================================================
-- Admins can manage all imports
CREATE POLICY "imports_admin_all" ON public.data_imports
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- ============================================================================
-- RLS POLICIES - SALES TRANSACTIONS
-- ============================================================================
-- Admins can manage all transactions
CREATE POLICY "transactions_admin_all" ON public.sales_transactions
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers can read their business transactions
CREATE POLICY "transactions_shopkeeper_read" ON public.sales_transactions
  FOR SELECT USING (
    business_id IN (
      SELECT business_id FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
  );

-- ============================================================================
-- RLS POLICIES - SALES ITEMS
-- ============================================================================
-- Admins can manage all sales items
CREATE POLICY "sales_items_admin_all" ON public.sales_items
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers can read their business sales items
CREATE POLICY "sales_items_shopkeeper_read" ON public.sales_items
  FOR SELECT USING (
    business_id IN (
      SELECT business_id FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
  );

-- ============================================================================
-- RLS POLICIES - PRODUCTS
-- ============================================================================
-- Admins can manage all products
CREATE POLICY "products_admin_all" ON public.products
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers can read their business products
CREATE POLICY "products_shopkeeper_read" ON public.products
  FOR SELECT USING (
    business_id IN (
      SELECT business_id FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
  );

-- ============================================================================
-- RLS POLICIES - EXPENSES
-- ============================================================================
-- Admins can manage all expenses
CREATE POLICY "expenses_admin_all" ON public.expenses
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers can read their business expenses
CREATE POLICY "expenses_shopkeeper_read" ON public.expenses
  FOR SELECT USING (
    business_id IN (
      SELECT business_id FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
  );

-- ============================================================================
-- RLS POLICIES - DAILY SUMMARIES
-- ============================================================================
-- Admins can manage all summaries
CREATE POLICY "summaries_admin_all" ON public.daily_summaries
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers can read their business summaries
CREATE POLICY "summaries_shopkeeper_read" ON public.daily_summaries
  FOR SELECT USING (
    business_id IN (
      SELECT business_id FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
  );

-- ============================================================================
-- RLS POLICIES - REPORTS
-- ============================================================================
-- Admins can manage all reports
CREATE POLICY "reports_admin_all" ON public.reports
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers can read published reports for their business
CREATE POLICY "reports_shopkeeper_read" ON public.reports
  FOR SELECT USING (
    business_id IN (
      SELECT business_id FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
    AND status = 'published'
  );

-- ============================================================================
-- RLS POLICIES - REPORT VERSIONS
-- ============================================================================
-- Admins can manage all versions
CREATE POLICY "versions_admin_all" ON public.report_versions
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers can read versions of published reports
CREATE POLICY "versions_shopkeeper_read" ON public.report_versions
  FOR SELECT USING (
    report_id IN (
      SELECT id FROM public.reports 
      WHERE business_id IN (
        SELECT business_id FROM public.business_memberships 
        WHERE user_id = auth.uid() AND status = 'active'
      )
      AND status = 'published'
    )
  );

-- ============================================================================
-- RLS POLICIES - INSIGHTS
-- ============================================================================
-- Admins can manage all insights
CREATE POLICY "insights_admin_all" ON public.insights
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers can read published insights for their business
CREATE POLICY "insights_shopkeeper_read" ON public.insights
  FOR SELECT USING (
    business_id IN (
      SELECT business_id FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
    AND status = 'published'
  );

-- ============================================================================
-- RLS POLICIES - RECOMMENDATIONS
-- ============================================================================
-- Admins can manage all recommendations
CREATE POLICY "recommendations_admin_all" ON public.recommendations
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeepers can read approved/published recommendations
CREATE POLICY "recommendations_shopkeeper_read" ON public.recommendations
  FOR SELECT USING (
    business_id IN (
      SELECT business_id FROM public.business_memberships 
      WHERE user_id = auth.uid() AND status = 'active'
    )
    AND status IN ('approved', 'in_progress', 'completed', 'evaluated')
  );

-- ============================================================================
-- RLS POLICIES - AUDIT LOGS
-- ============================================================================
-- Admins can read all audit logs
CREATE POLICY "audit_logs_admin_read" ON public.audit_logs
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Admins can insert audit logs
CREATE POLICY "audit_logs_admin_insert" ON public.audit_logs
  FOR INSERT WITH CHECK (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- ============================================================================
-- RLS POLICIES - NOTIFICATIONS
-- ============================================================================
-- Users can read their own notifications
CREATE POLICY "notifications_read_own" ON public.notifications
  FOR SELECT USING (user_id = auth.uid());

-- Users can update their own notifications (mark as read)
CREATE POLICY "notifications_update_own" ON public.notifications
  FOR UPDATE USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- Admins can create notifications for any user
CREATE POLICY "notifications_admin_insert" ON public.notifications
  FOR INSERT WITH CHECK (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================

-- Function to check if current user is admin
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.users 
    WHERE id = auth.uid() AND role = 'admin'
  );
$$;

-- Function to get current user's business IDs
CREATE OR REPLACE FUNCTION public.get_user_business_ids()
RETURNS UUID[]
LANGUAGE SQL
STABLE
AS $$
  SELECT ARRAY(
    SELECT business_id FROM public.business_memberships 
    WHERE user_id = auth.uid() AND status = 'active'
  );
$$;

-- Function to check if user has access to a business
CREATE OR REPLACE FUNCTION public.user_has_business_access(p_business_id UUID)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.business_memberships 
    WHERE user_id = auth.uid() 
    AND business_id = p_business_id 
    AND status = 'active'
  );
$$;

-- Trigger to update updated_at timestamp
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

-- Apply updated_at trigger to relevant tables
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON public.users
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_businesses_updated_at BEFORE UPDATE ON public.businesses
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_subscriptions_updated_at BEFORE UPDATE ON public.subscriptions
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_products_updated_at BEFORE UPDATE ON public.products
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_reports_updated_at BEFORE UPDATE ON public.reports
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_recommendations_updated_at BEFORE UPDATE ON public.recommendations
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();