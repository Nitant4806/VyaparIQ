class AppConstants {
  static const String appName = 'VyaparIQ';
  static const String tagline = 'Intelligence for Every Business';
  static const String supportEmail = 'support@vyapariq.com';
  static const String privacyPolicyUrl = 'https://vyapariq.com/privacy';
  static const String termsOfServiceUrl = 'https://vyapariq.com/terms';
  
  // Supabase (injected via --dart-define)
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://your-project.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBsYWNlaG9sZGVyIiwicm9sZSI6ImFub24iLCJpYXQiOjE2MDAwMDAwMDAsImV4cCI6MTkwMDAwMDAwMH0.placeholder',
  );
  
  // Default values
  static const String defaultCurrency = 'INR';
  static const String defaultTimezone = 'Asia/Kolkata';
  static const String defaultLocale = 'en_IN';
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // File Upload
  static const int maxFileSizeBytes = 10 * 1024 * 1024; // 10MB
  static const List<String> allowedFileExtensions = ['csv', 'xlsx', 'xls'];
  static const List<String> allowedMimeTypes = [
    'text/csv',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  ];
  
  // Date Formats
  static const String displayDateFormat = 'dd MMM yyyy';
  static const String displayDateTimeFormat = 'dd MMM yyyy, hh:mm a';
  static const String apiDateFormat = 'yyyy-MM-dd';
  static const String apiDateTimeFormat = 'yyyy-MM-ddTHH:mm:ss';
  static const String monthYearFormat = 'MMMM yyyy';
  static const String weekFormat = 'w, MMM yyyy';
  
  // Currency
  static const int paisePerRupee = 100;
  static const String currencySymbol = '₹';
  
  // Roles
  static const String roleAdmin = 'admin';
  static const String roleShopkeeper = 'shopkeeper';
  static const String roleAnalyst = 'analyst';
  static const String roleManager = 'manager';
  
  // Active Business Categories (new onboarding & UI selectors)
  static const List<String> businessCategories = [
    'restaurant',
    'cafe',
    'salon',
  ];

  // All supported Business Categories (includes archived legacy rows for read-only display)
  static const List<String> allBusinessCategories = [
    'restaurant',
    'cafe',
    'salon',
    'spa',
    'gym',
    'retail',
    'other',
  ];
  
  // Subscription Plans
  static const List<String> subscriptionPlans = [
    'starter',
    'growth',
    'premium',
  ];
  
  // Import Types
  static const List<String> importTypes = [
    'sales_transactions',
    'daily_summary',
    'products',
    'expenses',
    'inventory',
    'customers',
    'services',
    'memberships',
  ];
  
  // Report Types
  static const List<String> reportTypes = [
    'daily',
    'weekly',
    'monthly',
    'quarterly',
    'custom',
    'special',
  ];
  
  // Report Status
  static const List<String> reportStatuses = [
    'draft',
    'reviewed',
    'published',
    'archived',
  ];
  
  // Notification Types
  static const List<String> notificationTypes = [
    'report_published',
    'recommendation_added',
    'insight_available',
    'subscription_update',
    'data_upload_failed',
    'import_completed',
  ];
  
  // Recommendation Status
  static const List<String> recommendationStatuses = [
    'proposed',
    'approved',
    'in_progress',
    'completed',
    'evaluated',
    'cancelled',
  ];
  
  // Recommendation Priority
  static const List<String> recommendationPriorities = [
    'low',
    'medium',
    'high',
    'critical',
  ];
  
  // Insight Confidence
  static const List<String> insightConfidenceLevels = [
    'low',
    'medium',
    'high',
  ];
  
  // Data Completeness
  static const List<String> dataCompletenessStatuses = [
    'complete',
    'partial',
    'estimated',
  ];
}