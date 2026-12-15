import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyapariq/data/models/analytics_model.dart';
import 'package:vyapariq/presentation/providers/shopkeeper_providers.dart';
import 'package:vyapariq/presentation/shared/widgets/loading_states.dart';
import 'package:vyapariq/presentation/shopkeeper/screens/home_dashboard.dart';

class FakeShopkeeperDashboardNotifier
    extends StateNotifier<AsyncValue<DashboardDataModel>>
    implements ShopkeeperDashboardStateNotifier {
  FakeShopkeeperDashboardNotifier(super.initialState);

  @override
  Future<void> loadDashboardData(final String businessId) async {}

  @override
  Future<void> refreshDashboard(final String businessId) async {}
}

void main() {
  group('HomeDashboardScreen', () {
    testWidgets('shows loading state initially', (final WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          shopkeeperDashboardProvider.overrideWith(
            (final ref) => FakeShopkeeperDashboardNotifier(const AsyncValue.loading()),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeDashboardScreen(),
          ),
        ),
      );

      expect(find.byType(SkeletonLoader), findsWidgets);
    });

    testWidgets('shows error state when dashboard fails', (final WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          shopkeeperDashboardProvider.overrideWith(
            (final ref) => FakeShopkeeperDashboardNotifier(
              AsyncValue.error(Exception('Failed to load'), StackTrace.current),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeDashboardScreen(),
          ),
        ),
      );

      expect(find.textContaining('Failed to load dashboard'), findsOneWidget);
    });

    testWidgets('shows dashboard with KPI cards when data loaded', (final WidgetTester tester) async {
      final dashboardData = DashboardDataModel(
        todaySummary: DailySummaryModel(
          id: '1',
          businessId: 'biz-1',
          summaryDate: DateTime.now(),
          totalSalesPaise: 100000,
          totalOrders: 25,
          totalDiscountsPaise: 5000,
          netSalesPaise: 95000,
          totalCustomers: 20,
          calculatedAt: DateTime.now(),
        ),
        monthlyAnalytics: const SalesAnalyticsModel(
          grossSalesPaise: 3000000,
          netSalesPaise: 2850000,
          totalOrders: 750,
          averageOrderValuePaise: 3800,
          dailySalesAveragePaise: 95000,
          weeklyRevenuePaise: 665000,
          monthlyRevenuePaise: 2850000,
          revenueGrowthPercent: 5.0,
          totalDiscountsPaise: 150000,
          totalRefundsPaise: 0,
          paymentMethodBreakdown: {'cash': 1000000, 'card': 1200000, 'upi': 650000},
          dailyTrend: {},
          weekdayComparison: {},
        ),
        previousMonthAnalytics: const SalesAnalyticsModel(
          grossSalesPaise: 2800000,
          netSalesPaise: 2660000,
          totalOrders: 700,
          averageOrderValuePaise: 3800,
          dailySalesAveragePaise: 88666,
          weeklyRevenuePaise: 620000,
          monthlyRevenuePaise: 2660000,
          revenueGrowthPercent: 0.0,
          totalDiscountsPaise: 140000,
          totalRefundsPaise: 0,
          paymentMethodBreakdown: {},
          dailyTrend: {},
          weekdayComparison: {},
        ),
        recentDays: [],
        highlights: const BusinessHighlightsModel(highlights: []),
        insights: [],
        recommendations: [],
      );

      final container = ProviderContainer(
        overrides: [
          shopkeeperDashboardProvider.overrideWith(
            (final ref) => FakeShopkeeperDashboardNotifier(AsyncValue.data(dashboardData)),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeDashboardScreen(),
          ),
        ),
      );

      expect(find.text("Today's Revenue"), findsOneWidget);
      expect(find.text("Today's Orders"), findsOneWidget);
      expect(find.text('Avg Order Value'), findsOneWidget);
      expect(find.text('Monthly Revenue'), findsOneWidget);
      expect(find.text('Monthly Orders'), findsOneWidget);
      expect(find.text('Monthly Avg Order'), findsOneWidget);
    });
  });
}
