# VyaparIQ Technical Architecture & Implementation Plan

## 1. Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                        FLUTTER MOBILE APP                             │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────────┐  │
│  │  Admin Module   │  │ Shopkeeper Mod. │  │  Shared Components  │  │
│  │  - Dashboard    │  │  - Home         │  │  - Auth             │  │
│  │  - Business Mgmt│  │  - Analytics    │  │  - Charts           │  │
│  │  - Data Upload  │  │  - Reports      │  │  - KPI Cards        │  │
│  │  - Reports Edit │  │  - Insights     │  │  - Date Pickers     │  │
│  │  - Audit Logs   │  │  - Profile      │  │  - PDF Viewer       │  │
│  └────────┬────────┘  └────────┬────────┘  └──────────┬──────────┘  │
└───────────┼────────────────────┼───────────────────────┼─────────────┘
            │                    │                       │
            │         Supabase Client (Dart)             │
            └──────────────────┬─────────────────────────┘
                               │ HTTPS/GraphQL/Realtime
                               ▼
┌─────────────────────────────────────────────────────────────────────┐
│                        SUPABASE BACKEND                               │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌────────────┐  │
│  │   Auth       │ │  PostgreSQL  │ │  Storage     │ │  Edge Fns  │  │
│  │  - Email/OTP │ │  - Tables    │ │  - Private   │ │  - Python  │  │
│  │  - Roles     │ │  - RLS       │ │  - Signed    │ │  - Reports │  │
│  │  - Sessions  │ │  - Indexes   │ │    URLs      │ │  - Imports │  │
│  └──────────────┘ └──────────────┘ └──────────────┘ └────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    PYTHON DATA PROCESSING                            │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌────────────┐  │
│  │  Pandas ETL  │ │  Validation  │ │  Analytics   │ │  PDF Gen   │  │
│  │  - CSV/XLSX  │ │  - Schema    │ │  - Daily     │ │  - Report  │  │
│  │  - Mapping   │ │  - Business  │ │  - Weekly    │ │  - Charts  │  │
│  │  - Transform │ │    Rules     │ │  - Monthly   │ │  - Branding│  │
│  └──────────────┘ └──────────────┘ └──────────────┘ └────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
```

## 2. Tech Stack Decisions

| Layer | Technology | Rationale |
|-------|------------|-----------|
| Mobile | Flutter 3.x + Dart | Single codebase, excellent performance, great charting |
| Backend | Supabase (PostgreSQL) | Auth, DB, Storage, RLS, Edge Functions in one platform |
| Auth | Supabase Auth | Email/password + OTP, row-level security integration |
| Charts | fl_chart | Mature, customizable, good performance |
| PDF | pdf (Dart) + backend generation | Professional reports, consistent rendering |
| File Processing | Python (Pandas) in Edge Functions | Powerful data manipulation, familiar ecosystem |
| State Management | Riverpod | Type-safe, testable, works well with Flutter |
| Routing | go_router | Declarative, supports deep linking, auth guards |
| DI/Service Locator | get_it | Clean dependency injection |
| Localization | flutter_localizations + intl | Gujarati, Hindi, English support |

## 3. Database Schema (PostgreSQL)

### Core Tables

```sql
-- Users table (extends Supabase auth.users)
CREATE TABLE public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL,
  phone TEXT,
  role TEXT NOT NULL CHECK (role IN ('admin', 'shopkeeper')),
  account_status TEXT DEFAULT 'active' CHECK (account_status IN ('active', 'inactive', 'suspended')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Businesses table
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

-- Business memberships (for future multi-user support)
CREATE TABLE public.business_memberships (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('owner', 'manager', 'staff', 'analyst')),
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, business_id)
);

-- Subscriptions
CREATE TABLE public.subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  plan_name TEXT NOT NULL CHECK (plan_name IN ('starter', 'growth', 'premium')),
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  price_paise INTEGER NOT NULL, -- stored in paise
  payment_status TEXT DEFAULT 'pending' CHECK (payment_status IN ('pending', 'paid', 'failed', 'refunded')),
  subscription_status TEXT DEFAULT 'active' CHECK (subscription_status IN ('active', 'paused', 'cancelled', 'expired')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Data imports audit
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

-- Sales transactions (source of truth)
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

-- Sales items (line items)
CREATE TABLE public.sales_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
  transaction_id UUID NOT NULL REFERENCES public.sales_transactions(id) ON DELETE CASCADE,
  product_id UUID REFERENCES public.products(id),
  product_name TEXT NOT NULL,
  category TEXT,
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  unit_price_paise INTEGER NOT NULL,
  discount_paise INTEGER DEFAULT 0,
  line_total_paise INTEGER GENERATED ALWAYS AS (quantity * unit_price_paise - discount_paise) STORED,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Products/Services catalog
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

-- Expenses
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

-- Daily summaries (materialized/derived)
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

-- Reports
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

-- Report versions (immutable history)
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

-- Insights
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

-- Recommendations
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

-- Audit logs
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

-- Notifications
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

-- Indexes for performance
CREATE INDEX idx_sales_transactions_business_date ON public.sales_transactions(business_id, transaction_date DESC);
CREATE INDEX idx_sales_items_business_date ON public.sales_items(business_id, created_at DESC);
CREATE INDEX idx_daily_summaries_business_date ON public.daily_summaries(business_id, summary_date DESC);
CREATE INDEX idx_reports_business_status ON public.reports(business_id, status);
CREATE INDEX idx_audit_logs_business_created ON public.audit_logs(business_id, created_at DESC);
CREATE INDEX idx_notifications_user_read ON public.notifications(user_id, read_at);
```

## 4. Row-Level Security Policies

```sql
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

-- Admin can access everything
CREATE POLICY "admin_all_access" ON public.businesses
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
  );

-- Shopkeeper can only access their business
CREATE POLICY "shopkeeper_business_access" ON public.businesses
  FOR SELECT USING (
    id IN (SELECT business_id FROM public.business_memberships WHERE user_id = auth.uid() AND status = 'active')
  );

-- Similar policies for all data tables...
-- (Full policies in migration files)
```

## 5. Flutter Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_constants.dart
│   │   ├── colors.dart
│   │   ├── dimensions.dart
│   │   └── routes.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── text_styles.dart
│   ├── utils/
│   │   ├── currency_formatter.dart
│   │   ├── date_utils.dart
│   │   ├── validators.dart
│   │   └── extensions.dart
│   ├── errors/
│   │   ├── app_exceptions.dart
│   │   └── failure.dart
│   └── network/
│       └── supabase_client.dart
├── data/
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── business_model.dart
│   │   ├── transaction_model.dart
│   │   ├── report_model.dart
│   │   ├── insight_model.dart
│   │   └── recommendation_model.dart
│   ├── repositories/
│   │   ├── auth_repository.dart
│   │   ├── business_repository.dart
│   │   ├── transaction_repository.dart
│   │   ├── report_repository.dart
│   │   └── analytics_repository.dart
│   ├── datasources/
│   │   ├── local_data_source.dart
│   │   └── remote_data_source.dart
│   └── services/
│       ├── analytics_service.dart
│       ├── pdf_service.dart
│       ├── import_service.dart
│       └── notification_service.dart
├── presentation/
│   ├── shared/
│   │   ├── widgets/
│   │   │   ├── kpi_card.dart
│   │   │   ├── chart_widgets.dart
│   │   │   ├── date_picker.dart
│   │   │   ├── loading_states.dart
│   │   │   └── error_states.dart
│   │   └── components/
│   │       ├── app_bar.dart
│   │       ├── bottom_nav.dart
│   │       └── drawer.dart
│   ├── admin/
│   │   ├── screens/
│   │   │   ├── admin_dashboard.dart
│   │   │   ├── business_management.dart
│   │   │   ├── create_business.dart
│   │   │   ├── data_upload.dart
│   │   │   ├── data_editor.dart
│   │   │   ├── report_editor.dart
│   │   │   ├── import_history.dart
│   │   │   └── audit_logs.dart
│   │   ├── widgets/
│   │   │   ├── business_card.dart
│   │   │   ├── import_preview.dart
│   │   │   ├── column_mapper.dart
│   │   │   └── validation_results.dart
│   │   └── providers/
│   │       └── admin_providers.dart
│   ├── shopkeeper/
│   │   ├── screens/
│   │   │   ├── home_dashboard.dart
│   │   │   ├── daily_analytics.dart
│   │   │   ├── analytics_screen.dart
│   │   │   ├── reports_screen.dart
│   │   │   ├── report_detail.dart
│   │   │   ├── insights_screen.dart
│   │   │   ├── recommendations_screen.dart
│   │   │   ├── profile_screen.dart
│   │   │   └── business_journey.dart
│   │   ├── widgets/
│   │   │   ├── dashboard_header.dart
│   │   │   ├── revenue_chart.dart
│   │   │   ├── comparison_card.dart
│   │   │   ├── business_highlight.dart
│   │   │   └── report_card.dart
│   │   └── providers/
│   │       └── shopkeeper_providers.dart
│   ├── auth/
│   │   ├── screens/
│   │   │   ├── splash_screen.dart
│   │   │   ├── login_screen.dart
│   │   │   └── forgot_password.dart
│   │   └── providers/
│   │       └── auth_provider.dart
│   └── common/
│       ├── screens/
│       │   └── error_screen.dart
│       └── providers/
│           └── app_providers.dart
├── di/
│   └── injection.dart
└── main.dart
```

## 6. Implementation Phases

### Phase 1: Foundation (Week 1-2)
- [ ] Flutter project setup with dependencies
- [ ] Supabase project configuration
- [ ] Database migrations (schema + RLS)
- [ ] Authentication flow (login, session, role detection)
- [ ] Basic routing with auth guards
- [ ] Theme system (colors, typography, dark mode ready)
- [ ] Core utilities (currency, date formatting)

### Phase 2: Admin Management (Week 2-3)
- [ ] Admin dashboard with metrics
- [ ] Business CRUD operations
- [ ] Owner account creation & invitation
- [ ] Business detail screen
- [ ] Subscription management

### Phase 3: Data Pipeline (Week 3-4)
- [ ] File upload to Supabase Storage
- [ ] CSV/XLSX parsing (Python Edge Function)
- [ ] Column mapping UI
- [ ] Data validation & preview
- [ ] Import execution & history
- [ ] Admin data editor with audit logging

### Phase 4: Analytics Engine (Week 4-5)
- [ ] Daily summary calculation (Edge Function)
- [ ] Sales analytics (revenue, orders, AOV)
- [ ] Product/menu analytics
- [ ] Category-specific KPIs
- [ ] Time-based comparisons
- [ ] Profitability calculations (when cost data exists)

### Phase 5: Shopkeeper App (Week 5-6)
- [ ] Home dashboard with KPIs
- [ ] Daily analytics screen
- [ ] Monthly/weekly analytics
- [ ] Interactive charts (fl_chart)
- [ ] Date filtering & comparisons
- [ ] Business profile

### Phase 6: Reports System (Week 6-7)
- [ ] Report generation from analytics
- [ ] Admin report editor (rich content)
- [ ] Version control & publishing
- [ ] PDF generation (backend)
- [ ] Shopkeeper report history
- [ ] Historical comparisons (Business Journey)

### Phase 7: Insights & Notifications (Week 7-8)
- [ ] Insights management
- [ ] Recommendations with tracking
- [ ] Push notifications (FCM)
- [ ] In-app notification center

### Phase 8: Production Ready (Week 8-9)
- [ ] Security testing & penetration testing
- [ ] Performance optimization
- [ ] Error monitoring (Sentry)
- [ ] Backup strategy
- [ ] Privacy compliance review
- [ ] Android/iOS release builds

## 7. Key Technical Decisions

### Currency Handling
- All monetary values stored as INTEGER (paise) in database
- Display formatting: `₹1,23,456.78` (Indian numbering system)
- Calculations done in paise, converted only for display

### Date/Time Handling
- All dates stored as DATE (no timezone)
- All timestamps stored as TIMESTAMPTZ (UTC)
- Business timezone stored per business (default Asia/Kolkata)
- Date filtering respects business timezone

### Analytics Calculation Strategy
- Daily summaries computed via Edge Function on data import
- Aggregations use materialized views or scheduled refresh
- Real-time calculations only for current day (unfinalized data)
- Historical data immutable once daily summary is "complete"

### File Upload Security
- Private Supabase Storage buckets
- Signed URLs for download (1-hour expiry)
- File type validation (MIME + extension)
- Max file size: 10MB
- Virus scanning (future)

### PDF Generation
- Backend Edge Function generates PDF
- Uses same data as mobile report view
- Professional layout with VyaparIQ branding
- Stored in private storage, accessed via signed URL

## 8. Environment Configuration

### Required Environment Variables
```env
# Flutter (--dart-define)
SUPABASE_URL=https://xxx.supabase.co
SUPABASE_ANON_KEY=eyJ...
FCM_SENDER_ID=xxx

# Supabase Edge Functions (secrets)
SUPABASE_SERVICE_ROLE_KEY=eyJ...
OPENAI_API_KEY=xxx (for future AI features)
FCM_SERVER_KEY=xxx
```

### Development Setup
1. Create Supabase project
2. Run migrations
3. Configure Auth providers (Email, Phone)
4. Create storage buckets
5. Deploy Edge Functions
6. Configure FCM
7. Add environment variables to Flutter

## 9. Testing Strategy

### Unit Tests
- Analytics calculations (revenue, growth %, margins)
- Currency formatting
- Date utilities
- Validation logic

### Widget Tests
- KPI cards with various data states
- Chart rendering
- Form validation
- Navigation flows

### Integration Tests
- Auth flow (login, logout, session restore)
- Data import pipeline
- Report generation & publishing
- Role-based access control

### Security Tests
- RLS policy verification
- Cross-tenant data isolation
- Admin privilege escalation attempts
- File upload validation

## 10. Monitoring & Observability

- Sentry for error tracking
- Supabase logs for database performance
- Custom analytics events for user behavior
- Health check endpoints for Edge Functions