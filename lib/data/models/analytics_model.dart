import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/utils/currency_formatter.dart';
import 'insight_model.dart';
import 'report_model.dart';

part 'analytics_model.freezed.dart';
part 'analytics_model.g.dart';

@freezed
class DailySummaryModel with _$DailySummaryModel {
  const factory DailySummaryModel({
    required final String id,
    required final String businessId,
    required final DateTime summaryDate,
    required final int totalSalesPaise,
    required final int totalOrders,
    required final int netSalesPaise, required final DateTime calculatedAt, @Default(0) final int totalDiscountsPaise,
    @Default(0) final int totalRefundsPaise,
    final int? totalCustomers,
    @Default('complete') final String dataCompleteness,
  }) = _DailySummaryModel;
  
  factory DailySummaryModel.fromJson(final Map<String, dynamic> json) => _$DailySummaryModelFromJson(json);
}

@freezed
class SalesAnalyticsModel with _$SalesAnalyticsModel {
  const factory SalesAnalyticsModel({
    required final int grossSalesPaise,
    required final int netSalesPaise,
    required final int totalOrders,
    required final int averageOrderValuePaise,
    required final int dailySalesAveragePaise,
    required final int weeklyRevenuePaise,
    required final int monthlyRevenuePaise,
    required final double revenueGrowthPercent,
    required final int totalDiscountsPaise,
    required final int totalRefundsPaise,
    required final Map<String, int> paymentMethodBreakdown,
    required final Map<String, int> dailyTrend,
    required final Map<String, int> weekdayComparison,
  }) = _SalesAnalyticsModel;
  
  factory SalesAnalyticsModel.fromJson(final Map<String, dynamic> json) => _$SalesAnalyticsModelFromJson(json);
}

@freezed
class ProductAnalyticsModel with _$ProductAnalyticsModel {
  const factory ProductAnalyticsModel({
    required final List<ProductPerformanceModel> topProducts,
    required final List<ProductPerformanceModel> bottomProducts,
    required final int totalProductsSold,
    required final int totalRevenuePaise,
    required final double averageSellingPricePaise,
    required final Map<String, int> categoryBreakdown,
  }) = _ProductAnalyticsModel;
  
  factory ProductAnalyticsModel.fromJson(final Map<String, dynamic> json) => _$ProductAnalyticsModelFromJson(json);
}

@freezed
class ProductPerformanceModel with _$ProductPerformanceModel {
  const factory ProductPerformanceModel({
    required final String productId,
    required final String productName,
    required final int quantitySold, required final int revenuePaise, required final int averagePricePaise, final String? category,
    final int? discountPaise,
    final int? unitCostPaise,
    final int? contributionMarginPaise,
    final double? contributionMarginPercent,
  }) = _ProductPerformanceModel;
  
  factory ProductPerformanceModel.fromJson(final Map<String, dynamic> json) => _$ProductPerformanceModelFromJson(json);
}

@freezed
class CustomerAnalyticsModel with _$CustomerAnalyticsModel {
  const factory CustomerAnalyticsModel({
    required final int newCustomers,
    required final int returningCustomers,
    required final int totalCustomers,
    required final double repeatPurchaseRate,
    required final double averagePurchaseFrequency,
    required final double retentionRate,
    required final int averageRevenuePerCustomerPaise,
    required final Map<String, int> acquisitionChannels,
  }) = _CustomerAnalyticsModel;
  
  factory CustomerAnalyticsModel.fromJson(final Map<String, dynamic> json) => _$CustomerAnalyticsModelFromJson(json);
}

@freezed
class ProfitabilityAnalyticsModel with _$ProfitabilityAnalyticsModel {
  const factory ProfitabilityAnalyticsModel({
    required final int grossProfitPaise,
    required final double grossMarginPercent,
    required final int contributionMarginPaise,
    required final Map<String, int> operatingExpenses, final double? foodCostPercent,
    final int? estimatedOperatingProfitPaise,
    final double? operatingMarginPercent,
    @Default(false) final bool hasSufficientCostData,
  }) = _ProfitabilityAnalyticsModel;
  
  factory ProfitabilityAnalyticsModel.fromJson(final Map<String, dynamic> json) => _$ProfitabilityAnalyticsModelFromJson(json);
}

@freezed
class TimeComparisonModel with _$TimeComparisonModel {
  const factory TimeComparisonModel({
    required final String period,
    required final int currentValue,
    required final int previousValue,
    required final double changePercent,
    required final String trend, // up, down, neutral
  }) = _TimeComparisonModel;
  
  factory TimeComparisonModel.fromJson(final Map<String, dynamic> json) => _$TimeComparisonModelFromJson(json);
}

@freezed
class BusinessHighlightsModel with _$BusinessHighlightsModel {
  const factory BusinessHighlightsModel({
    required final List<String> highlights,
    final String? featuredInsight,
    final String? topPerformingDay,
    final String? worstPerformingDay,
    final String? bestSellingProduct,
    final String? growthArea,
    final String? concernArea,
  }) = _BusinessHighlightsModel;
  
  factory BusinessHighlightsModel.fromJson(final Map<String, dynamic> json) => _$BusinessHighlightsModelFromJson(json);
}

@freezed
class DashboardDataModel with _$DashboardDataModel {
  const factory DashboardDataModel({
    required final DailySummaryModel todaySummary,
    required final SalesAnalyticsModel monthlyAnalytics,
    required final SalesAnalyticsModel previousMonthAnalytics,
    required final List<DailySummaryModel> recentDays,
    required final BusinessHighlightsModel highlights,
    required final List<InsightModel> insights,
    required final List<RecommendationModel> recommendations,
    final ReportModel? latestReport,
  }) = _DashboardDataModel;
  
  factory DashboardDataModel.fromJson(final Map<String, dynamic> json) => _$DashboardDataModelFromJson(json);
}

extension DailySummaryModelX on DailySummaryModel {
  int get grossSalesPaise => totalSalesPaise;
  int get averageOrderValuePaise => totalOrders > 0 ? netSalesPaise ~/ totalOrders : 0;
  
  double get totalSalesRupees => totalSalesPaise / 100;
  double get netSalesRupees => netSalesPaise / 100;
  double get averageOrderValueRupees => averageOrderValuePaise / 100;
  
  String get formattedTotalSales => CurrencyFormatter.formatPaise(totalSalesPaise);
  String get formattedNetSales => CurrencyFormatter.formatPaise(netSalesPaise);
  String get formattedAverageOrder => CurrencyFormatter.formatPaise(averageOrderValuePaise);
  
  bool get isComplete => dataCompleteness == 'complete';
  bool get isPartial => dataCompleteness == 'partial';
  bool get isEstimated => dataCompleteness == 'estimated';
}

extension SalesAnalyticsModelX on SalesAnalyticsModel {
  double get grossSalesRupees => grossSalesPaise / 100;
  double get netSalesRupees => netSalesPaise / 100;
  double get averageOrderValueRupees => averageOrderValuePaise / 100;
  double get dailySalesAverageRupees => dailySalesAveragePaise / 100;
  double get weeklyRevenueRupees => weeklyRevenuePaise / 100;
  double get monthlyRevenueRupees => monthlyRevenuePaise / 100;
  
  String get formattedGrossSales => CurrencyFormatter.formatPaise(grossSalesPaise);
  String get formattedNetSales => CurrencyFormatter.formatPaise(netSalesPaise);
  String get formattedAverageOrder => CurrencyFormatter.formatPaise(averageOrderValuePaise);
  String get formattedMonthlyRevenue => CurrencyFormatter.formatPaise(monthlyRevenuePaise);
  
  String get growthDisplay {
    final sign = revenueGrowthPercent >= 0 ? '+' : '';
    return '$sign${revenueGrowthPercent.toStringAsFixed(1)}%';
  }
  
  String get growthTrend => revenueGrowthPercent > 0 ? 'up' : (revenueGrowthPercent < 0 ? 'down' : 'neutral');
}

extension ProductPerformanceModelX on ProductPerformanceModel {
  double get revenueRupees => revenuePaise / 100;
  double get averagePriceRupees => averagePricePaise / 100;
  double get contributionMarginRupees => (contributionMarginPaise ?? 0) / 100;
  
  String get formattedRevenue => CurrencyFormatter.formatPaise(revenuePaise);
  String get formattedAveragePrice => CurrencyFormatter.formatPaise(averagePricePaise);
  String get formattedContributionMargin => contributionMarginPaise != null
      ? CurrencyFormatter.formatPaise(contributionMarginPaise!)
      : 'N/A';
  String get formattedContributionMarginPercent => contributionMarginPercent != null
      ? '${contributionMarginPercent!.toStringAsFixed(1)}%'
      : 'N/A';
}