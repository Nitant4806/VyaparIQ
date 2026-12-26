import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/failure.dart';
import '../../data/models/analytics_model.dart';
import '../../data/models/business_model.dart';
import '../../data/models/insight_model.dart';
import '../../data/models/notification_model.dart';
import '../../data/models/recommendation_model.dart';
import '../../data/models/report_model.dart';
import '../../data/models/subscription_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/analytics_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/business_repository.dart';
import '../../data/repositories/report_repository.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/pdf_service.dart';
import '../providers/app_providers.dart';

class ShopkeeperDashboardStateNotifier extends StateNotifier<AsyncValue<DashboardDataModel>> {
  final AnalyticsRepository _analyticsRepository;
  String? _loadedBusinessId;
  
  ShopkeeperDashboardStateNotifier(this._analyticsRepository)
      : super(const AsyncValue.loading());
  
  Future<void> loadDashboardData(final String businessId) async {
    if (_loadedBusinessId == businessId && state.hasValue) {
      return;
    }
    if (!state.hasValue || _loadedBusinessId != businessId) {
      state = const AsyncValue.loading();
    }
    try {
      final result = await _analyticsRepository.getDashboardData(businessId);
      state = result.fold(
        (final failure) => AsyncValue.error(failure, StackTrace.current),
        (final data) {
          _loadedBusinessId = businessId;
          return AsyncValue.data(data);
        },
      );
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
  
  Future<void> refreshDashboard(final String businessId) async {
    _loadedBusinessId = null;
    await loadDashboardData(businessId);
  }
}

final shopkeeperDashboardProvider = StateNotifierProvider<ShopkeeperDashboardStateNotifier, AsyncValue<DashboardDataModel>>((final ref) {
  return ShopkeeperDashboardStateNotifier(
    ref.watch(analyticsRepositoryProvider),
  );
});

class DailyAnalyticsStateNotifier extends StateNotifier<AsyncValue<DailyAnalyticsState>> {
  final AnalyticsRepository _analyticsRepository;
  final TransactionRepository _transactionRepository;
  
  DailyAnalyticsStateNotifier(this._analyticsRepository, this._transactionRepository)
      : super(AsyncValue.data(DailyAnalyticsState()));
  
  Future<void> loadDailyAnalytics({
    required final String businessId,
    required final DateTime date,
  }) async {
    final current = state.valueOrNull ?? DailyAnalyticsState();
    state = AsyncValue.data(current.copyWith(isLoading: true));
    try {
      final results = await Future.wait<dynamic>([
        _transactionRepository.getDailySummary(businessId, date),
        _transactionRepository.getTransactionsByDate(businessId, date),
        _analyticsRepository.getHourlySales(businessId: businessId, date: date),
        _analyticsRepository.getPaymentMethodBreakdown(
          businessId: businessId,
          startDate: date,
          endDate: date,
        ),
      ]);
      final summaryResult = results[0] as Result<DailySummaryModel>;
      final transactionsResult = results[1] as Result<List<TransactionModel>>;
      final hourlyResult = results[2] as Result<Map<String, int>>;
      final paymentResult = results[3] as Result<Map<String, int>>;
      
      final summary = summaryResult.fold(
        (final failure) => throw failure,
        (final data) => data,
      );
      
      final transactions = transactionsResult.fold(
        (final failure) => <TransactionModel>[],
        (final data) => data,
      );
      
      final hourlySales = hourlyResult.fold(
        (final failure) => <String, int>{},
        (final data) => data,
      );
      
      final paymentMethods = paymentResult.fold(
        (final failure) => <String, int>{},
        (final data) => data,
      );
      
      state = AsyncValue.data(DailyAnalyticsState(
        selectedDate: date,
        dailySummary: summary,
        transactions: transactions,
        hourlySales: hourlySales,
        paymentMethods: paymentMethods,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
  
  Future<void> loadComparison({
    required final String businessId,
    required final DateTime currentDate,
    required final DateTime comparisonDate,
  }) async {
    final baseState = state.valueOrNull ?? DailyAnalyticsState();
    state = AsyncValue.data(baseState.copyWith(isLoadingComparison: true));
    try {
      final currentResult = await _analyticsRepository.getSalesAnalytics(
        businessId: businessId,
        startDate: currentDate,
        endDate: currentDate,
      );
      final comparisonResult = await _analyticsRepository.getSalesAnalytics(
        businessId: businessId,
        startDate: comparisonDate,
        endDate: comparisonDate,
      );
      
      final current = currentResult.fold((final failure) => throw failure, (final data) => data);
      final comparison = comparisonResult.fold((final failure) => throw failure, (final data) => data);
      
      state = AsyncValue.data((state.valueOrNull ?? baseState).copyWith(
        currentAnalytics: current,
        comparisonAnalytics: comparison,
        isLoadingComparison: false,
      ));
    } catch (e) {
      state = AsyncValue.data((state.valueOrNull ?? baseState).copyWith(isLoadingComparison: false));
    }
  }
  
  void setSelectedDate(final DateTime date) {
    final current = state.valueOrNull ?? DailyAnalyticsState();
    state = AsyncValue.data(current.copyWith(selectedDate: date));
  }
  
  void clearComparison() {
    final current = state.valueOrNull ?? DailyAnalyticsState();
    state = AsyncValue.data(current.copyWith(
      currentAnalytics: null,
      comparisonAnalytics: null,
    ));
  }
}

class DailyAnalyticsState {
  final DateTime selectedDate;
  final DailySummaryModel? dailySummary;
  final List<TransactionModel> transactions;
  final Map<String, int> hourlySales;
  final Map<String, int> paymentMethods;
  final SalesAnalyticsModel? currentAnalytics;
  final SalesAnalyticsModel? comparisonAnalytics;
  final bool isLoading;
  final bool isLoadingComparison;
  
  DailyAnalyticsState({
    final DateTime? selectedDate,
    this.dailySummary,
    this.transactions = const [],
    this.hourlySales = const {},
    this.paymentMethods = const {},
    this.currentAnalytics,
    this.comparisonAnalytics,
    this.isLoading = false,
    this.isLoadingComparison = false,
  }) : selectedDate = selectedDate ?? DateTime.now();
  
  DailyAnalyticsState copyWith({
    final DateTime? selectedDate,
    final DailySummaryModel? dailySummary,
    final List<TransactionModel>? transactions,
    final Map<String, int>? hourlySales,
    final Map<String, int>? paymentMethods,
    final SalesAnalyticsModel? currentAnalytics,
    final SalesAnalyticsModel? comparisonAnalytics,
    final bool? isLoading,
    final bool? isLoadingComparison,
  }) {
    return DailyAnalyticsState(
      selectedDate: selectedDate ?? this.selectedDate,
      dailySummary: dailySummary ?? this.dailySummary,
      transactions: transactions ?? this.transactions,
      hourlySales: hourlySales ?? this.hourlySales,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      currentAnalytics: currentAnalytics ?? this.currentAnalytics,
      comparisonAnalytics: comparisonAnalytics ?? this.comparisonAnalytics,
      isLoading: isLoading ?? this.isLoading,
      isLoadingComparison: isLoadingComparison ?? this.isLoadingComparison,
    );
  }
}

final dailyAnalyticsProvider = StateNotifierProvider<DailyAnalyticsStateNotifier, AsyncValue<DailyAnalyticsState>>((final ref) {
  return DailyAnalyticsStateNotifier(
    ref.watch(analyticsRepositoryProvider),
    ref.watch(transactionRepositoryProvider),
  );
});

class AnalyticsStateNotifier extends StateNotifier<AsyncValue<AnalyticsState>> {
  final AnalyticsRepository _analyticsRepository;
  
  AnalyticsStateNotifier(this._analyticsRepository) : super(AsyncValue.data(AnalyticsState()));
  
  Future<void> loadAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    final DateTime? previousStartDate,
    final DateTime? previousEndDate,
  }) async {
    final current = state.valueOrNull ?? AnalyticsState();
    state = AsyncValue.data(current.copyWith(isLoading: true));
    try {
      final results = await Future.wait<dynamic>([
        _analyticsRepository.getSalesAnalytics(
          businessId: businessId,
          startDate: startDate,
          endDate: endDate,
          previousStartDate: previousStartDate,
          previousEndDate: previousEndDate,
        ),
        _analyticsRepository.getProductAnalytics(
          businessId: businessId,
          startDate: startDate,
          endDate: endDate,
        ),
        _analyticsRepository.getProfitabilityAnalytics(
          businessId: businessId,
          startDate: startDate,
          endDate: endDate,
        ),
        _analyticsRepository.getBusinessHighlights(
          businessId: businessId,
          startDate: startDate,
          endDate: endDate,
        ),
        _analyticsRepository.getTimeComparisons(
          businessId: businessId,
          startDate: startDate,
          endDate: endDate,
        ),
      ]);

      final salesResult = results[0] as Result<SalesAnalyticsModel>;
      final productResult = results[1] as Result<ProductAnalyticsModel>;
      final profitabilityResult = results[2] as Result<ProfitabilityAnalyticsModel>;
      final highlightsResult = results[3] as Result<BusinessHighlightsModel>;
      final comparisonsResult = results[4] as Result<List<TimeComparisonModel>>;
      
      final sales = salesResult.fold((final failure) => throw failure, (final data) => data);
      final product = productResult.fold((final failure) => throw failure, (final data) => data);
      final profitability = profitabilityResult.fold((final failure) => throw failure, (final data) => data);
      final highlights = highlightsResult.fold((final failure) => throw failure, (final data) => data);
      final comparisons = comparisonsResult.fold((final failure) => throw failure, (final data) => data);
      
      state = AsyncValue.data(AnalyticsState(
        salesAnalytics: sales,
        productAnalytics: product,
        profitabilityAnalytics: profitability,
        highlights: highlights,
        timeComparisons: comparisons,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
  
  void setDateRange(final DateTime startDate, final DateTime endDate) {
    final current = state.valueOrNull ?? AnalyticsState();
    state = AsyncValue.data(current.copyWith(
      startDate: startDate,
      endDate: endDate,
    ));
  }
  
  void setPreviousPeriod(final DateTime? startDate, final DateTime? endDate) {
    final current = state.valueOrNull ?? AnalyticsState();
    state = AsyncValue.data(current.copyWith(
      previousStartDate: startDate,
      previousEndDate: endDate,
    ));
  }
}

class AnalyticsState {
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? previousStartDate;
  final DateTime? previousEndDate;
  final SalesAnalyticsModel? salesAnalytics;
  final ProductAnalyticsModel? productAnalytics;
  final ProfitabilityAnalyticsModel? profitabilityAnalytics;
  final BusinessHighlightsModel? highlights;
  final List<TimeComparisonModel> timeComparisons;
  final bool isLoading;
  
  AnalyticsState({
    final DateTime? startDate,
    final DateTime? endDate,
    this.previousStartDate,
    this.previousEndDate,
    this.salesAnalytics,
    this.productAnalytics,
    this.profitabilityAnalytics,
    this.highlights,
    this.timeComparisons = const [],
    this.isLoading = false,
  }) : startDate = startDate ?? DateTime.now().subtract(const Duration(days: 30)),
       endDate = endDate ?? DateTime.now();
  
  AnalyticsState copyWith({
    final DateTime? startDate,
    final DateTime? endDate,
    final DateTime? previousStartDate,
    final DateTime? previousEndDate,
    final SalesAnalyticsModel? salesAnalytics,
    final ProductAnalyticsModel? productAnalytics,
    final ProfitabilityAnalyticsModel? profitabilityAnalytics,
    final BusinessHighlightsModel? highlights,
    final List<TimeComparisonModel>? timeComparisons,
    final bool? isLoading,
  }) {
    return AnalyticsState(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      previousStartDate: previousStartDate ?? this.previousStartDate,
      previousEndDate: previousEndDate ?? this.previousEndDate,
      salesAnalytics: salesAnalytics ?? this.salesAnalytics,
      productAnalytics: productAnalytics ?? this.productAnalytics,
      profitabilityAnalytics: profitabilityAnalytics ?? this.profitabilityAnalytics,
      highlights: highlights ?? this.highlights,
      timeComparisons: timeComparisons ?? this.timeComparisons,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final analyticsProvider = StateNotifierProvider<AnalyticsStateNotifier, AsyncValue<AnalyticsState>>((final ref) {
  return AnalyticsStateNotifier(ref.watch(analyticsRepositoryProvider));
});

class ReportsStateNotifier extends StateNotifier<AsyncValue<ReportsState>> {
  final ReportRepository _reportRepository;
  final PdfService _pdfService;
  
  ReportsStateNotifier(this._reportRepository, this._pdfService) : super(AsyncValue.data(ReportsState()));
  
  Future<void> loadReports(final String businessId) async {
    final current = state.valueOrNull ?? ReportsState();
    state = AsyncValue.data(current.copyWith(isLoading: true));
    try {
      final reportsResult = await _reportRepository.getReports(businessId: businessId, status: 'published');
      final reports = reportsResult.fold((final failure) => throw failure, (final data) => data);
      
      state = AsyncValue.data(ReportsState(
        reports: reports,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
  
  Future<Result<ReportModel>> getReportDetail(final String reportId) async {
    return _reportRepository.getReportById(reportId);
  }
  
  Future<Result<String>> downloadPdf({
    required final String reportId,
    required final String businessId,
    required final String businessName,
    required final String reportName,
    required final String periodStart,
    required final String periodEnd,
    required final Map<String, dynamic> reportContent,
    final String? logoPath,
  }) async {
    return _pdfService.generateReportPdf(
      reportId: reportId,
      businessId: businessId,
      businessName: businessName,
      reportName: reportName,
      periodStart: periodStart,
      periodEnd: periodEnd,
      reportContent: reportContent,
      logoPath: logoPath,
    );
  }
  
  void setSelectedReport(final ReportModel? report) {
    final current = state.valueOrNull ?? ReportsState();
    state = AsyncValue.data(current.copyWith(selectedReport: report));
  }
}

class ReportsState {
  final List<ReportModel> reports;
  final ReportModel? selectedReport;
  final bool isLoading;
  
  ReportsState({
    this.reports = const [],
    this.selectedReport,
    this.isLoading = false,
  });
  
  ReportsState copyWith({
    final List<ReportModel>? reports,
    final ReportModel? selectedReport,
    final bool? isLoading,
  }) {
    return ReportsState(
      reports: reports ?? this.reports,
      selectedReport: selectedReport ?? this.selectedReport,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final reportsProvider = StateNotifierProvider<ReportsStateNotifier, AsyncValue<ReportsState>>((final ref) {
  return ReportsStateNotifier(
    ref.watch(reportRepositoryProvider),
    ref.watch(pdfServiceProvider),
  );
});

class InsightsStateNotifier extends StateNotifier<AsyncValue<InsightsState>> {
  final ReportRepository _reportRepository;
  
  InsightsStateNotifier(this._reportRepository) : super(AsyncValue.data(InsightsState()));
  
  Future<void> loadInsights(final String businessId) async {
    final current = state.valueOrNull ?? InsightsState();
    state = AsyncValue.data(current.copyWith(isLoading: true));
    try {
      final insightsResult = await _reportRepository.getInsights(businessId: businessId, status: 'published');
      final insights = insightsResult.fold((final failure) => throw failure, (final data) => data);
      
      state = AsyncValue.data(InsightsState(
        insights: insights,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
  
  Future<void> loadInsightsForReport(final String reportId) async {
    final current = state.valueOrNull ?? InsightsState();
    state = AsyncValue.data(current.copyWith(isLoading: true));
    try {
      final insightsResult = await _reportRepository.getInsights(reportId: reportId, status: 'published');
      final insights = insightsResult.fold((final failure) => throw failure, (final data) => data);
      
      state = AsyncValue.data(InsightsState(
        insights: insights,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

class InsightsState {
  final List<InsightModel> insights;
  final bool isLoading;
  
  InsightsState({
    this.insights = const [],
    this.isLoading = false,
  });
  
  InsightsState copyWith({
    final List<InsightModel>? insights,
    final bool? isLoading,
  }) {
    return InsightsState(
      insights: insights ?? this.insights,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final insightsProvider = StateNotifierProvider<InsightsStateNotifier, AsyncValue<InsightsState>>((final ref) {
  return InsightsStateNotifier(ref.watch(reportRepositoryProvider));
});

class RecommendationsStateNotifier extends StateNotifier<AsyncValue<RecommendationsState>> {
  final ReportRepository _reportRepository;
  
  RecommendationsStateNotifier(this._reportRepository) : super(AsyncValue.data(RecommendationsState()));
  
  Future<void> loadRecommendations(final String businessId) async {
    final current = state.valueOrNull ?? RecommendationsState();
    state = AsyncValue.data(current.copyWith(isLoading: true));
    try {
      // RLS filters shopkeeper access to approved/in_progress/completed/evaluated statuses.
      final recsResult = await _reportRepository.getRecommendations(
        businessId: businessId,
      );
      final recommendations = recsResult.fold((final failure) => throw failure, (final data) => data);
      
      state = AsyncValue.data(RecommendationsState(
        recommendations: recommendations,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
  
  Future<void> loadRecommendationsForReport(final String reportId) async {
    final current = state.valueOrNull ?? RecommendationsState();
    state = AsyncValue.data(current.copyWith(isLoading: true));
    try {
      final recsResult = await _reportRepository.getRecommendations(
        reportId: reportId,
      );
      final recommendations = recsResult.fold((final failure) => throw failure, (final data) => data);
      
      state = AsyncValue.data(RecommendationsState(
        recommendations: recommendations,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<Result<RecommendationModel>> updateRecommendationStatus({
    required final String recommendationId,
    required final String newStatus,
    final String? note,
  }) async {
    final result = await _reportRepository.updateRecommendationAction(
      id: recommendationId,
      status: newStatus,
      note: note,
    );

    result.fold(
      (final _) {},
      (final updated) {
        final current = state.valueOrNull;
        if (current != null) {
          final nextList = current.recommendations
              .map((final r) => r.id == recommendationId ? updated : r)
              .toList();
          state = AsyncValue.data(current.copyWith(recommendations: nextList));
        }
      },
    );
    return result;
  }
}

class RecommendationsState {
  final List<RecommendationModel> recommendations;
  final bool isLoading;
  
  RecommendationsState({
    this.recommendations = const [],
    this.isLoading = false,
  });
  
  RecommendationsState copyWith({
    final List<RecommendationModel>? recommendations,
    final bool? isLoading,
  }) {
    return RecommendationsState(
      recommendations: recommendations ?? this.recommendations,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final recommendationsProvider = StateNotifierProvider<RecommendationsStateNotifier, AsyncValue<RecommendationsState>>((final ref) {
  return RecommendationsStateNotifier(ref.watch(reportRepositoryProvider));
});

class NotificationsStateNotifier extends StateNotifier<AsyncValue<NotificationsState>> {
  final NotificationService _notificationService;
  
  NotificationsStateNotifier(this._notificationService) : super(AsyncValue.data(NotificationsState()));
  
  Future<void> loadNotifications({final bool unreadOnly = false, final int limit = 50}) async {
    final current = state.valueOrNull ?? NotificationsState();
    state = AsyncValue.data(current.copyWith(isLoading: true));
    try {
      final result = await _notificationService.getNotifications(
        unreadOnly: unreadOnly,
        limit: limit,
      );
      final notifications = result.fold((final failure) => throw failure, (final data) => data);
      
      state = AsyncValue.data(NotificationsState(
        notifications: notifications,
        unreadCount: notifications.where((final n) => n.isUnread).length,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
  
  Future<void> markAsRead(final String notificationId) async {
    await _notificationService.markAsRead(notificationId);
    final current = state.valueOrNull ?? NotificationsState();
    state = AsyncValue.data(current.copyWith(
      notifications: current.notifications.map((final n) {
        if (n.id == notificationId) {
          return NotificationModel(
            id: n.id,
            userId: n.userId,
            businessId: n.businessId,
            title: n.title,
            message: n.message,
            notificationType: n.notificationType,
            readAt: DateTime.now(),
            createdAt: n.createdAt,
            metadata: n.metadata,
          );
        }
        return n;
      }).toList(),
      unreadCount: current.notifications.where((final n) => n.isUnread && n.id != notificationId).length,
    ));
  }
  
  Future<void> markAllAsRead(final WidgetRef ref) async {
    final userId = ref.read(authStateProvider).valueOrNull?.id;
    if (userId != null) {
      await _notificationService.markAllAsRead(userId);
      final current = state.valueOrNull ?? NotificationsState();
      state = AsyncValue.data(current.copyWith(
        notifications: current.notifications.map((final n) => NotificationModel(
          id: n.id,
          userId: n.userId,
          businessId: n.businessId,
          title: n.title,
          message: n.message,
          notificationType: n.notificationType,
          readAt: DateTime.now(),
          createdAt: n.createdAt,
          metadata: n.metadata,
        )).toList(),
        unreadCount: 0,
      ));
    }
  }
}

class NotificationsState {
  final List<NotificationModel> notifications;
  final int unreadCount;
  final bool isLoading;
  
  NotificationsState({
    this.notifications = const [],
    this.unreadCount = 0,
    this.isLoading = false,
  });
  
  NotificationsState copyWith({
    final List<NotificationModel>? notifications,
    final int? unreadCount,
    final bool? isLoading,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final notificationsProvider = StateNotifierProvider<NotificationsStateNotifier, AsyncValue<NotificationsState>>((final ref) {
  return NotificationsStateNotifier(ref.watch(notificationServiceProvider));
});

class BusinessJourneyStateNotifier extends StateNotifier<AsyncValue<BusinessJourneyState>> {
  final AnalyticsRepository _analyticsRepository;
  final ReportRepository _reportRepository;
  
  BusinessJourneyStateNotifier(this._analyticsRepository, this._reportRepository)
      : super(AsyncValue.data(BusinessJourneyState()));
  
  Future<void> loadJourney(final String businessId, {final int months = 12}) async {
    final current = state.valueOrNull ?? BusinessJourneyState();
    state = AsyncValue.data(current.copyWith(isLoading: true));
    try {
      final endDate = DateTime.now();
      final startDate = DateTime(endDate.year, endDate.month - months);
      
      final monthlyResult = await _analyticsRepository.getRevenueByPeriod(
        businessId: businessId,
        startDate: startDate,
        endDate: endDate,
        period: 'month',
      );
      final ordersResult = await _analyticsRepository.getOrdersByPeriod(
        businessId: businessId,
        startDate: startDate,
        endDate: endDate,
        period: 'month',
      );
      final dailyRevenueResult = await _analyticsRepository.getRevenueByPeriod(
        businessId: businessId,
        startDate: startDate,
        endDate: endDate,
        period: 'day',
      );
      final dailyOrdersResult = await _analyticsRepository.getOrdersByPeriod(
        businessId: businessId,
        startDate: startDate,
        endDate: endDate,
        period: 'day',
      );
      final salesAnalyticsResult = await _analyticsRepository.getSalesAnalytics(
        businessId: businessId,
        startDate: startDate,
        endDate: endDate,
      );
      final reportsResult = await _reportRepository.getReports(
        businessId: businessId,
        status: 'published',
      );
      
      final monthlyRevenue = monthlyResult.fold((final failure) => <String, int>{}, (final data) => data);
      final monthlyOrders = ordersResult.fold((final failure) => <String, int>{}, (final data) => data);
      final dailyRevenue = dailyRevenueResult.fold((final failure) => <String, int>{}, (final data) => data);
      final dailyOrders = dailyOrdersResult.fold((final failure) => <String, int>{}, (final data) => data);
      final weekdayRevenue = salesAnalyticsResult.fold(
        (final failure) => <String, int>{},
        (final data) => data.weekdayComparison,
      );
      final reports = reportsResult.fold((final failure) => <ReportModel>[], (final data) => data);
      
      state = AsyncValue.data(BusinessJourneyState(
        monthlyRevenue: monthlyRevenue,
        monthlyOrders: monthlyOrders,
        dailyRevenue: dailyRevenue,
        dailyOrders: dailyOrders,
        weekdayRevenue: weekdayRevenue,
        reports: reports,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

class BusinessJourneyState {
  final Map<String, int> monthlyRevenue;
  final Map<String, int> monthlyOrders;
  final Map<String, int> dailyRevenue;
  final Map<String, int> dailyOrders;
  final Map<String, int> weekdayRevenue;
  final List<ReportModel> reports;
  final bool isLoading;
  
  BusinessJourneyState({
    this.monthlyRevenue = const {},
    this.monthlyOrders = const {},
    this.dailyRevenue = const {},
    this.dailyOrders = const {},
    this.weekdayRevenue = const {},
    this.reports = const [],
    this.isLoading = false,
  });
  
  BusinessJourneyState copyWith({
    final Map<String, int>? monthlyRevenue,
    final Map<String, int>? monthlyOrders,
    final Map<String, int>? dailyRevenue,
    final Map<String, int>? dailyOrders,
    final Map<String, int>? weekdayRevenue,
    final List<ReportModel>? reports,
    final bool? isLoading,
  }) {
    return BusinessJourneyState(
      monthlyRevenue: monthlyRevenue ?? this.monthlyRevenue,
      monthlyOrders: monthlyOrders ?? this.monthlyOrders,
      dailyRevenue: dailyRevenue ?? this.dailyRevenue,
      dailyOrders: dailyOrders ?? this.dailyOrders,
      weekdayRevenue: weekdayRevenue ?? this.weekdayRevenue,
      reports: reports ?? this.reports,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final businessJourneyProvider = StateNotifierProvider<BusinessJourneyStateNotifier, AsyncValue<BusinessJourneyState>>((final ref) {
  return BusinessJourneyStateNotifier(
    ref.watch(analyticsRepositoryProvider),
    ref.watch(reportRepositoryProvider),
  );
});

class ProfileStateNotifier extends StateNotifier<AsyncValue<ProfileState>> {
  final BusinessRepository _businessRepository;
  final AuthRepository _authRepository;
  
  ProfileStateNotifier(this._businessRepository, this._authRepository)
      : super(const AsyncValue.loading());
  
  Future<void> loadProfile() async {
    state = const AsyncValue.loading();
    try {
      final userResult = await _authRepository.getCurrentUser();
      final user = userResult.fold((final failure) => throw failure, (final data) => data);
      
      final businessResult = await _businessRepository.getCurrentUserBusiness();
      final business = businessResult.fold((final failure) => throw failure, (final data) => data);
      
      final subscriptionResult = await _businessRepository.getSubscription(business.id);
      final subscription = subscriptionResult.fold((final failure) => null, (final data) => data);
      
      state = AsyncValue.data(ProfileState(
        user: user,
        business: business,
        subscription: subscription,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
  
  Future<Result<UserModel>> updateProfile({final String? fullName, final String? phone}) async {
    return _authRepository.updateProfile(fullName: fullName, phone: phone);
  }
}

class ProfileState {
  final UserModel user;
  final BusinessModel business;
  final SubscriptionModel? subscription;
  
  ProfileState({
    required this.user,
    required this.business,
    this.subscription,
  });
}

final profileProvider = StateNotifierProvider<ProfileStateNotifier, AsyncValue<ProfileState>>((final ref) {
  return ProfileStateNotifier(
    ref.watch(businessRepositoryProvider),
    ref.watch(authRepositoryProvider),
  );
});