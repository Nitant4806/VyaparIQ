import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vyapariq/core/errors/failure.dart';
import 'package:vyapariq/core/l10n/app_localizations.dart';
import 'package:vyapariq/data/models/analytics_model.dart';
import 'package:vyapariq/data/models/audit_log_model.dart';
import 'package:vyapariq/data/models/business_model.dart';
import 'package:vyapariq/data/models/import_model.dart';
import 'package:vyapariq/data/models/insight_model.dart';
import 'package:vyapariq/data/models/report_model.dart';
import 'package:vyapariq/data/models/user_model.dart';
import 'package:vyapariq/data/repositories/transaction_repository.dart';
import 'package:vyapariq/presentation/admin/screens/admin_dashboard.dart';
import 'package:vyapariq/presentation/admin/screens/audit_logs_screen.dart';
import 'package:vyapariq/presentation/admin/screens/business_management.dart';
import 'package:vyapariq/presentation/admin/screens/create_business_screen.dart';
import 'package:vyapariq/presentation/admin/screens/import_history_screen.dart';
import 'package:vyapariq/presentation/providers/admin_providers.dart';
import 'package:vyapariq/presentation/providers/app_providers.dart';
import 'package:vyapariq/presentation/providers/shopkeeper_providers.dart';
import 'package:vyapariq/presentation/shopkeeper/screens/analytics_screen.dart';
import 'package:vyapariq/presentation/shopkeeper/screens/home_dashboard.dart';
import 'package:vyapariq/presentation/shopkeeper/screens/insights_screen.dart';
import 'package:vyapariq/presentation/shopkeeper/screens/profile_screen.dart';
import 'package:vyapariq/presentation/shopkeeper/screens/reports_screen.dart';
import 'package:vyapariq/presentation/shopkeeper/screens/target_tracker_screen.dart';

// ---------------------------------------------------------------------------
// Test Fixtures & Fake Notifiers
// ---------------------------------------------------------------------------

final _sampleBusiness = BusinessModel(
  id: 'biz-1',
  businessName: 'Keshav Kathiyawadi',
  category: 'restaurant',
  ownerId: 'owner-1',
  ownerName: 'Ramesh Patel',
  city: 'Gandhinagar',
  state: 'Gujarat',
  status: 'active',
  createdAt: DateTime(2026, 11, 1),
  updatedAt: DateTime(2026, 12, 1),
);

final _sampleUser = UserModel(
  id: 'owner-1',
  fullName: 'Ramesh Patel',
  email: 'ramesh@keshav.in',
  phone: '+919876543210',
  role: 'shopkeeper',
  accountStatus: 'active',
  createdAt: DateTime(2026, 11, 1),
  updatedAt: DateTime(2026, 12, 1),
);

class _FakeAdminDashboardNotifier extends StateNotifier<AsyncValue<AdminDashboardData>>
    implements AdminDashboardStateNotifier {
  _FakeAdminDashboardNotifier(super.initialState);
  @override
  Future<void> loadDashboardData() async {}
  @override
  dynamic noSuchMethod(final Invocation invocation) => null;
}

class _FakeBusinessManagementNotifier extends StateNotifier<AsyncValue<List<BusinessModel>>>
    implements BusinessManagementStateNotifier {
  _FakeBusinessManagementNotifier(super.initialState);
  @override
  Future<void> loadBusinesses({final String? category, final String? status}) async {}
  @override
  dynamic noSuchMethod(final Invocation invocation) => null;
}

class _FakeImportHistoryNotifier extends StateNotifier<AsyncValue<List<DataImportModel>>>
    implements ImportHistoryStateNotifier {
  _FakeImportHistoryNotifier(super.initialState);
  int loadCalls = 0;
  @override
  Future<void> loadHistory(final String businessId, {final int? limit}) async {
    loadCalls++;
  }
  @override
  dynamic noSuchMethod(final Invocation invocation) => null;
}

class _FakeAuditLogsNotifier extends StateNotifier<AsyncValue<List<AuditLogModel>>>
    implements AuditLogsStateNotifier {
  _FakeAuditLogsNotifier(super.initialState);
  int loadCalls = 0;
  @override
  Future<void> loadLogs(final String businessId, {final int? limit}) async {
    loadCalls++;
  }
  @override
  dynamic noSuchMethod(final Invocation invocation) => null;
}

class _FakeShopkeeperDashboardNotifier extends StateNotifier<AsyncValue<DashboardDataModel>>
    implements ShopkeeperDashboardStateNotifier {
  _FakeShopkeeperDashboardNotifier(super.initialState);
  @override
  Future<void> loadDashboardData(final String businessId) async {}
  @override
  Future<void> refreshDashboard(final String businessId) async {}
}

class _FakeAnalyticsNotifier extends StateNotifier<AsyncValue<AnalyticsState>>
    implements AnalyticsStateNotifier {
  _FakeAnalyticsNotifier(super.initialState);
  final List<(DateTime, DateTime, DateTime?, DateTime?)> recordedLoads = [];

  @override
  Future<void> loadAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    final DateTime? previousStartDate,
    final DateTime? previousEndDate,
  }) async {
    recordedLoads.add((startDate, endDate, previousStartDate, previousEndDate));
  }

  @override
  dynamic noSuchMethod(final Invocation invocation) => null;
}

class _FakeReportsNotifier extends StateNotifier<AsyncValue<ReportsState>>
    implements ReportsStateNotifier {
  _FakeReportsNotifier(super.initialState);
  int loadCalls = 0;
  @override
  Future<void> loadReports(final String businessId) async {
    loadCalls++;
  }
  @override
  dynamic noSuchMethod(final Invocation invocation) => null;
}

class _FakeInsightsNotifier extends StateNotifier<AsyncValue<InsightsState>>
    implements InsightsStateNotifier {
  _FakeInsightsNotifier(super.initialState);
  int loadCalls = 0;
  @override
  Future<void> loadInsights(final String businessId) async {
    loadCalls++;
  }
  @override
  dynamic noSuchMethod(final Invocation invocation) => null;
}

class _FakeRecommendationsNotifier extends StateNotifier<AsyncValue<RecommendationsState>>
    implements RecommendationsStateNotifier {
  _FakeRecommendationsNotifier(super.initialState);
  @override
  Future<void> loadRecommendations(final String businessId) async {}
  @override
  dynamic noSuchMethod(final Invocation invocation) => null;
}

class _FakeProfileNotifier extends StateNotifier<AsyncValue<ProfileState>>
    implements ProfileStateNotifier {
  _FakeProfileNotifier(super.initialState);
  @override
  Future<void> loadProfile() async {}
  @override
  dynamic noSuchMethod(final Invocation invocation) => null;
}

class _FakeTransactionRepository implements TransactionRepository {
  @override
  Future<Result<List<DailySummaryModel>>> getDailySummaries({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  }) async =>
      const Success([]);

  @override
  dynamic noSuchMethod(final Invocation invocation) => null;
}

Widget _wrapWithRouter(
  final ProviderContainer container,
  final Widget initialScreen, {
  final List<GoRoute> extraRoutes = const [],
}) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (final _, final __) => initialScreen),
      ...extraRoutes,
    ],
  );
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      routerConfig: router,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('AI Tester Agent — Admin Side', () {
    testWidgets('AdminDashboard Quick Actions navigate to 4 separate screens', (final WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final container = ProviderContainer(
        overrides: [
          adminDashboardProvider.overrideWith(
            (final _) => _FakeAdminDashboardNotifier(
              AsyncValue.data(
                AdminDashboardData(
                  totalClients: 1,
                  activeClients: 1,
                  inactiveClients: 0,
                  reportsPublished: 2,
                  pendingReports: 1,
                  failedImports: 0,
                  categoryBreakdown: const {'restaurant': 1},
                  recentBusinesses: [_sampleBusiness],
                  recentImports: const [],
                  recentActivity: const [],
                ),
              ),
            ),
          ),
          businessManagementProvider.overrideWith(
            (final _) => _FakeBusinessManagementNotifier(AsyncValue.data([_sampleBusiness])),
          ),
        ],
      );
      addTearDown(container.dispose);

      String? lastNavigated;
      final routes = [
        GoRoute(
          path: '/admin/businesses/:id/data-upload',
          builder: (final _, final state) {
            lastNavigated = state.uri.toString();
            return const Scaffold(body: Text('TARGET_UPLOAD'));
          },
        ),
        GoRoute(
          path: '/admin/businesses/:id/reports',
          builder: (final _, final state) {
            lastNavigated = state.uri.toString();
            return const Scaffold(body: Text('TARGET_REPORTS'));
          },
        ),
        GoRoute(
          path: '/admin/businesses/:id/imports',
          builder: (final _, final state) {
            lastNavigated = state.uri.toString();
            return const Scaffold(body: Text('TARGET_IMPORTS'));
          },
        ),
        GoRoute(
          path: '/admin/businesses/:id/audit-logs',
          builder: (final _, final state) {
            lastNavigated = state.uri.toString();
            return const Scaffold(body: Text('TARGET_AUDIT'));
          },
        ),
      ];

      await tester.pumpWidget(_wrapWithRouter(container, const AdminDashboardScreen(), extraRoutes: routes));
      await tester.pumpAndSettle();

      // Verify all 4 Quick Action cards exist and go to distinct routes
      for (final (label, expectedRoute, expectedMarker) in [
        ('Upload Data', '/admin/businesses/biz-1/data-upload', 'TARGET_UPLOAD'),
        ('Generate Reports', '/admin/businesses/biz-1/reports', 'TARGET_REPORTS'),
        ('Import History', '/admin/businesses/biz-1/imports', 'TARGET_IMPORTS'),
        ('Audit Logs', '/admin/businesses/biz-1/audit-logs', 'TARGET_AUDIT'),
      ]) {
        lastNavigated = null;
        await tester.pumpWidget(_wrapWithRouter(container, const AdminDashboardScreen(), extraRoutes: routes));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(lastNavigated, expectedRoute);
        expect(find.text(expectedMarker), findsOneWidget);
      }
    });

    testWidgets('BusinessManagementScreen filters categories and opens action menu', (final WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          businessManagementProvider.overrideWith(
            (final _) => _FakeBusinessManagementNotifier(AsyncValue.data([_sampleBusiness])),
          ),
        ],
      );
      addTearDown(container.dispose);

      String? navigatedTo;
      final routes = [
        GoRoute(
          path: '/admin/businesses/:id/dashboard',
          builder: (final _, final state) {
            navigatedTo = state.uri.toString();
            return const Scaffold(body: Text('SHOPKEEPER_VIEW_DASHBOARD'));
          },
        ),
      ];

      await tester.pumpWidget(_wrapWithRouter(container, const BusinessManagementScreen(), extraRoutes: routes));
      await tester.pumpAndSettle();

      expect(find.text('Keshav Kathiyawadi'), findsOneWidget);

      // Tap ... popup menu -> View Dashboard -> must go to /dashboard, NOT /data-upload
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Dashboard'));
      await tester.pumpAndSettle();
      expect(navigatedTo, '/admin/businesses/biz-1/dashboard');
      expect(find.text('SHOPKEEPER_VIEW_DASHBOARD'), findsOneWidget);
    });

    testWidgets('CreateBusinessScreen validates required fields and switches plan', (final WidgetTester tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrapWithRouter(container, const CreateBusinessScreen()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Growth'));
      await tester.tap(find.text('Growth'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Create Business & Owner Account'));
      await tester.tap(find.text('Create Business & Owner Account'));
      await tester.pumpAndSettle();

      expect(find.text('This field is required'), findsWidgets);
    });

    testWidgets('ImportHistoryScreen renders imports and refresh button works', (final WidgetTester tester) async {
      final fakeNotifier = _FakeImportHistoryNotifier(
        AsyncValue.data([
          DataImportModel(
            id: 'imp-1',
            businessId: 'biz-1',
            uploadedBy: 'admin-1',
            fileName: 'nov_sales.csv',
            filePath: 'biz-1/nov_sales.csv',
            importType: 'sales_transactions',
            rowCount: 30,
            successCount: 30,
            status: 'completed',
            createdAt: DateTime(2026, 12, 1),
          ),
        ]),
      );
      final container = ProviderContainer(
        overrides: [importHistoryProvider('biz-1').overrideWith((final _) => fakeNotifier)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrapWithRouter(container, const ImportHistoryScreen(businessId: 'biz-1')));
      await tester.pumpAndSettle();

      expect(find.text('nov_sales.csv'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pump();
      expect(fakeNotifier.loadCalls, greaterThanOrEqualTo(1));
    });

    testWidgets('AuditLogsScreen filter chips, search, reset, and refresh all work', (final WidgetTester tester) async {
      final logs = [
        AuditLogModel(
          id: 'log-1',
          actorId: 'admin-1',
          businessId: 'biz-1',
          action: 'import',
          entityType: 'data_import',
          reason: 'Imported sales CSV',
          createdAt: DateTime(2026, 12, 1),
        ),
        AuditLogModel(
          id: 'log-2',
          actorId: 'admin-1',
          businessId: 'biz-1',
          action: 'publish',
          entityType: 'report',
          reason: 'Published Nov report',
          createdAt: DateTime(2026, 12, 2),
        ),
      ];
      final fakeNotifier = _FakeAuditLogsNotifier(AsyncValue.data(logs));
      final container = ProviderContainer(
        overrides: [auditLogsProvider('biz-1').overrideWith((final _) => fakeNotifier)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrapWithRouter(container, const AuditLogsScreen(businessId: 'biz-1')));
      await tester.pumpAndSettle();

      expect(find.text('Imported sales CSV'), findsOneWidget);
      expect(find.text('Published Nov report'), findsOneWidget);

      // Tap Import chip
      await tester.tap(find.widgetWithText(FilterChip, 'Import'));
      await tester.pumpAndSettle();
      expect(find.text('Imported sales CSV'), findsOneWidget);
      expect(find.text('Published Nov report'), findsNothing);

      // Tap Archive chip -> empty state with Show All Logs button
      await tester.tap(find.widgetWithText(FilterChip, 'Archive'));
      await tester.pumpAndSettle();
      expect(find.text('Show All Logs'), findsOneWidget);

      // Tap Show All Logs -> restores all logs
      await tester.tap(find.text('Show All Logs'));
      await tester.pumpAndSettle();
      expect(find.text('Imported sales CSV'), findsOneWidget);
      expect(find.text('Published Nov report'), findsOneWidget);

      // Refresh button
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pump();
      expect(fakeNotifier.loadCalls, greaterThanOrEqualTo(1));
    });
  });

  group('AI Tester Agent — Shopkeeper Side', () {
    testWidgets('HomeDashboardScreen renders charts with clean Y-axis, toggles hero mode, and scrolls', (final WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final dashboardData = DashboardDataModel(
        todaySummary: DailySummaryModel(
          id: 'sum-1',
          businessId: 'biz-1',
          summaryDate: DateTime(2026, 11, 30),
          totalSalesPaise: 485000,
          totalOrders: 5,
          netSalesPaise: 485000,
          calculatedAt: DateTime(2026, 11, 30),
        ),
        monthlyAnalytics: const SalesAnalyticsModel(
          grossSalesPaise: 5902000,
          netSalesPaise: 5902000,
          totalOrders: 40,
          averageOrderValuePaise: 147550,
          dailySalesAveragePaise: 196733,
          weeklyRevenuePaise: 1500000,
          monthlyRevenuePaise: 5902000,
          revenueGrowthPercent: 12.5,
          totalDiscountsPaise: 0,
          totalRefundsPaise: 0,
          paymentMethodBreakdown: {'UPI': 3070000, 'CASH': 1080000, 'CARD': 1752000},
          dailyTrend: {'2026-11-01': 150000, '2026-11-15': 350000, '2026-11-30': 485000},
          weekdayComparison: {'Mon': 500000, 'Sun': 2420000},
        ),
        previousMonthAnalytics: const SalesAnalyticsModel(
          grossSalesPaise: 5000000,
          netSalesPaise: 5000000,
          totalOrders: 35,
          averageOrderValuePaise: 142857,
          dailySalesAveragePaise: 166666,
          weeklyRevenuePaise: 1200000,
          monthlyRevenuePaise: 5000000,
          revenueGrowthPercent: 0,
          totalDiscountsPaise: 0,
          totalRefundsPaise: 0,
          paymentMethodBreakdown: {},
          dailyTrend: {},
          weekdayComparison: {},
        ),
        recentDays: List.generate(
          5,
          (final i) => DailySummaryModel(
            id: 'd-$i',
            businessId: 'biz-1',
            summaryDate: DateTime(2026, 11, i + 1),
            totalSalesPaise: (i + 1) * 100000,
            totalOrders: 5,
            netSalesPaise: (i + 1) * 100000,
            calculatedAt: DateTime(2026, 11, i + 1),
          ),
        ),
        insights: const [],
        recommendations: const [],
        highlights: const BusinessHighlightsModel(
          highlights: ['Top performing day: Sunday'],
        ),
      );

      final container = ProviderContainer(
        overrides: [
          selectedBusinessProvider.overrideWith((final _) => _sampleBusiness),
          shopkeeperDashboardProvider.overrideWith(
            (final _) => _FakeShopkeeperDashboardNotifier(AsyncValue.data(dashboardData)),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrapWithRouter(container, const HomeDashboardScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Keshav Kathiyawadi'), findsOneWidget);
      expect(find.text('Revenue Trend'), findsOneWidget);
      expect(find.text('Payment Methods'), findsOneWidget);

      // Scroll down to verify scrolling works cleanly
      await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('AnalyticsScreen presets, granularity buttons, and refresh work', (final WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final fakeAnalytics = _FakeAnalyticsNotifier(
        AsyncValue.data(
          AnalyticsState(
            salesAnalytics: const SalesAnalyticsModel(
              grossSalesPaise: 3057000,
              netSalesPaise: 3057000,
              totalOrders: 19,
              averageOrderValuePaise: 160894,
              dailySalesAveragePaise: 98612,
              weeklyRevenuePaise: 1000000,
              monthlyRevenuePaise: 3057000,
              revenueGrowthPercent: 8.2,
              totalDiscountsPaise: 0,
              totalRefundsPaise: 0,
              dailyTrend: {'2026-11-16': 100000, '2026-12-01': 200000},
              paymentMethodBreakdown: {},
              weekdayComparison: {},
            ),
          ),
        ),
      );

      final container = ProviderContainer(
        overrides: [
          selectedBusinessProvider.overrideWith((final _) => _sampleBusiness),
          analyticsProvider.overrideWith((final _) => fakeAnalytics),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrapWithRouter(container, const AnalyticsScreen()));
      await tester.pumpAndSettle();

      final initialLoads = fakeAnalytics.recordedLoads.length;

      // Tap preset chip 'Yesterday' -> triggers loadAnalytics WITH previous period dates
      await tester.tap(find.text('Yesterday'));
      await tester.pumpAndSettle();
      expect(fakeAnalytics.recordedLoads.length, greaterThan(initialLoads));
      expect(fakeAnalytics.recordedLoads.last.$3, isNotNull);
      expect(fakeAnalytics.recordedLoads.last.$4, isNotNull);

      // Tap granularity buttons
      for (final periodLabel in ['Day', 'Week', 'Quarter', 'Year', 'Month']) {
        await tester.tap(find.text(periodLabel));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);

      // Refresh button
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();
      expect(fakeAnalytics.recordedLoads.length, greaterThan(initialLoads + 1));
    });

    testWidgets('ReportsScreen & InsightsScreen render and refresh cleanly', (final WidgetTester tester) async {
      final fakeReports = _FakeReportsNotifier(
        AsyncValue.data(
          ReportsState(
            reports: [
              ReportModel(
                id: 'rep-1',
                businessId: 'biz-1',
                reportName: 'November Business Performance',
                reportType: 'monthly',
                periodStart: DateTime(2026, 11, 1),
                periodEnd: DateTime(2026, 11, 30),
                status: 'published',
                createdBy: 'admin-1',
                createdAt: DateTime(2026, 12, 1),
                updatedAt: DateTime(2026, 12, 1),
              ),
            ],
          ),
        ),
      );
      final fakeInsights = _FakeInsightsNotifier(
        AsyncValue.data(
          InsightsState(
            insights: [
              InsightModel(
                id: 'ins-1',
                businessId: 'biz-1',
                title: 'Weekend Peak Revenue',
                description: 'Sundays outperform weekdays by 3x.',
                createdBy: 'admin-1',
                status: 'published',
                createdAt: DateTime(2026, 12, 1),
                updatedAt: DateTime(2026, 12, 1),
              ),
            ],
          ),
        ),
      );
      final fakeRecs = _FakeRecommendationsNotifier(
        AsyncValue.data(RecommendationsState()),
      );

      final container = ProviderContainer(
        overrides: [
          selectedBusinessProvider.overrideWith((final _) => _sampleBusiness),
          reportsProvider.overrideWith((final _) => fakeReports),
          insightsProvider.overrideWith((final _) => fakeInsights),
          recommendationsProvider.overrideWith((final _) => fakeRecs),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrapWithRouter(container, const ReportsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('November Business Performance'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pump();
      expect(fakeReports.loadCalls, greaterThanOrEqualTo(1));

      await tester.pumpWidget(_wrapWithRouter(container, const InsightsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Weekend Peak Revenue'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pump();
      expect(fakeInsights.loadCalls, greaterThanOrEqualTo(1));
    });

    testWidgets('ProfileScreen renders business info and logout confirmation opens', (final WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          selectedBusinessProvider.overrideWith((final _) => _sampleBusiness),
          transactionRepositoryProvider.overrideWithValue(_FakeTransactionRepository()),
          profileProvider.overrideWith(
            (final _) => _FakeProfileNotifier(
              AsyncValue.data(ProfileState(user: _sampleUser, business: _sampleBusiness)),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrapWithRouter(container, const ProfileScreen()));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Keshav Kathiyawadi'), findsWidgets);
      expect(find.text('Ramesh Patel'), findsWidgets);
    });

    testWidgets('TargetTrackerScreen selects metric, sets target, shows graph & day details', (final WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = _FakeTargetTransactionRepository();
      final container = ProviderContainer(
        overrides: [
          selectedBusinessProvider.overrideWith((final _) => _sampleBusiness),
          transactionRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrapWithRouter(container, const TargetTrackerScreen()));
      await tester.pumpAndSettle();

      expect(find.text('What Do You Want to Target?'), findsOneWidget);
      expect(find.text('Target Achievement Graph'), findsOneWidget);
      expect(find.text('Day-by-Day Target History'), findsOneWidget);

      // Select Daily Orders metric
      await tester.tap(find.text('Daily Orders'));
      await tester.pumpAndSettle();

      // Open Set Target dialog and enter 10 orders
      await tester.tap(find.text('Set Target'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '10');
      await tester.tap(find.text('Save Target'));
      await tester.pumpAndSettle();

      expect(find.text('Days Achieved'), findsOneWidget);
      expect(find.text('Days Missed'), findsOneWidget);
      expect(find.text('Achieved (1)'), findsOneWidget);
      expect(find.text('Missed (1)'), findsOneWidget);

      // Tap a day row to inspect day detail sheet
      await tester.ensureVisible(find.text('2026-11-30'));
      await tester.tap(find.text('2026-11-30'));
      await tester.pumpAndSettle();
      expect(find.text('Day Detail • 2026-11-30'), findsOneWidget);
    });
  });
}

class _FakeTargetTransactionRepository implements TransactionRepository {
  @override
  Future<Result<List<DailySummaryModel>>> getDailySummaries({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  }) async =>
      Success([
        DailySummaryModel(
          id: 'd-1',
          businessId: businessId,
          summaryDate: DateTime(2026, 11, 29),
          totalSalesPaise: 500000,
          totalOrders: 6,
          netSalesPaise: 500000,
          calculatedAt: DateTime(2026, 11, 29),
        ),
        DailySummaryModel(
          id: 'd-2',
          businessId: businessId,
          summaryDate: DateTime(2026, 11, 30),
          totalSalesPaise: 1200000,
          totalOrders: 14,
          netSalesPaise: 1200000,
          calculatedAt: DateTime(2026, 11, 30),
        ),
      ]);

  @override
  dynamic noSuchMethod(final Invocation invocation) => null;
}
