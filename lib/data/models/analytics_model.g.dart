// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DailySummaryModelImpl _$$DailySummaryModelImplFromJson(
        Map<String, dynamic> json) =>
    _$DailySummaryModelImpl(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      summaryDate: DateTime.parse(json['summary_date'] as String),
      totalSalesPaise: (json['total_sales_paise'] as num).toInt(),
      totalOrders: (json['total_orders'] as num).toInt(),
      netSalesPaise: (json['net_sales_paise'] as num).toInt(),
      calculatedAt: DateTime.parse(json['calculated_at'] as String),
      totalDiscountsPaise:
          (json['total_discounts_paise'] as num?)?.toInt() ?? 0,
      totalRefundsPaise: (json['total_refunds_paise'] as num?)?.toInt() ?? 0,
      totalCustomers: (json['total_customers'] as num?)?.toInt(),
      dataCompleteness: json['data_completeness'] as String? ?? 'complete',
    );

Map<String, dynamic> _$$DailySummaryModelImplToJson(
        _$DailySummaryModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'business_id': instance.businessId,
      'summary_date': instance.summaryDate.toIso8601String(),
      'total_sales_paise': instance.totalSalesPaise,
      'total_orders': instance.totalOrders,
      'net_sales_paise': instance.netSalesPaise,
      'calculated_at': instance.calculatedAt.toIso8601String(),
      'total_discounts_paise': instance.totalDiscountsPaise,
      'total_refunds_paise': instance.totalRefundsPaise,
      'total_customers': instance.totalCustomers,
      'data_completeness': instance.dataCompleteness,
    };

_$SalesAnalyticsModelImpl _$$SalesAnalyticsModelImplFromJson(
        Map<String, dynamic> json) =>
    _$SalesAnalyticsModelImpl(
      grossSalesPaise: (json['gross_sales_paise'] as num).toInt(),
      netSalesPaise: (json['net_sales_paise'] as num).toInt(),
      totalOrders: (json['total_orders'] as num).toInt(),
      averageOrderValuePaise:
          (json['average_order_value_paise'] as num).toInt(),
      dailySalesAveragePaise:
          (json['daily_sales_average_paise'] as num).toInt(),
      weeklyRevenuePaise: (json['weekly_revenue_paise'] as num).toInt(),
      monthlyRevenuePaise: (json['monthly_revenue_paise'] as num).toInt(),
      revenueGrowthPercent: (json['revenue_growth_percent'] as num).toDouble(),
      totalDiscountsPaise: (json['total_discounts_paise'] as num).toInt(),
      totalRefundsPaise: (json['total_refunds_paise'] as num).toInt(),
      paymentMethodBreakdown:
          Map<String, int>.from(json['payment_method_breakdown'] as Map),
      dailyTrend: Map<String, int>.from(json['daily_trend'] as Map),
      weekdayComparison:
          Map<String, int>.from(json['weekday_comparison'] as Map),
    );

Map<String, dynamic> _$$SalesAnalyticsModelImplToJson(
        _$SalesAnalyticsModelImpl instance) =>
    <String, dynamic>{
      'gross_sales_paise': instance.grossSalesPaise,
      'net_sales_paise': instance.netSalesPaise,
      'total_orders': instance.totalOrders,
      'average_order_value_paise': instance.averageOrderValuePaise,
      'daily_sales_average_paise': instance.dailySalesAveragePaise,
      'weekly_revenue_paise': instance.weeklyRevenuePaise,
      'monthly_revenue_paise': instance.monthlyRevenuePaise,
      'revenue_growth_percent': instance.revenueGrowthPercent,
      'total_discounts_paise': instance.totalDiscountsPaise,
      'total_refunds_paise': instance.totalRefundsPaise,
      'payment_method_breakdown': instance.paymentMethodBreakdown,
      'daily_trend': instance.dailyTrend,
      'weekday_comparison': instance.weekdayComparison,
    };

_$ProductAnalyticsModelImpl _$$ProductAnalyticsModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ProductAnalyticsModelImpl(
      topProducts: (json['top_products'] as List<dynamic>)
          .map((e) =>
              ProductPerformanceModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      bottomProducts: (json['bottom_products'] as List<dynamic>)
          .map((e) =>
              ProductPerformanceModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalProductsSold: (json['total_products_sold'] as num).toInt(),
      totalRevenuePaise: (json['total_revenue_paise'] as num).toInt(),
      averageSellingPricePaise:
          (json['average_selling_price_paise'] as num).toDouble(),
      categoryBreakdown:
          Map<String, int>.from(json['category_breakdown'] as Map),
    );

Map<String, dynamic> _$$ProductAnalyticsModelImplToJson(
        _$ProductAnalyticsModelImpl instance) =>
    <String, dynamic>{
      'top_products': instance.topProducts,
      'bottom_products': instance.bottomProducts,
      'total_products_sold': instance.totalProductsSold,
      'total_revenue_paise': instance.totalRevenuePaise,
      'average_selling_price_paise': instance.averageSellingPricePaise,
      'category_breakdown': instance.categoryBreakdown,
    };

_$ProductPerformanceModelImpl _$$ProductPerformanceModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ProductPerformanceModelImpl(
      productId: json['product_id'] as String,
      productName: json['product_name'] as String,
      quantitySold: (json['quantity_sold'] as num).toInt(),
      revenuePaise: (json['revenue_paise'] as num).toInt(),
      averagePricePaise: (json['average_price_paise'] as num).toInt(),
      category: json['category'] as String?,
      discountPaise: (json['discount_paise'] as num?)?.toInt(),
      unitCostPaise: (json['unit_cost_paise'] as num?)?.toInt(),
      contributionMarginPaise:
          (json['contribution_margin_paise'] as num?)?.toInt(),
      contributionMarginPercent:
          (json['contribution_margin_percent'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$$ProductPerformanceModelImplToJson(
        _$ProductPerformanceModelImpl instance) =>
    <String, dynamic>{
      'product_id': instance.productId,
      'product_name': instance.productName,
      'quantity_sold': instance.quantitySold,
      'revenue_paise': instance.revenuePaise,
      'average_price_paise': instance.averagePricePaise,
      'category': instance.category,
      'discount_paise': instance.discountPaise,
      'unit_cost_paise': instance.unitCostPaise,
      'contribution_margin_paise': instance.contributionMarginPaise,
      'contribution_margin_percent': instance.contributionMarginPercent,
    };

_$CustomerAnalyticsModelImpl _$$CustomerAnalyticsModelImplFromJson(
        Map<String, dynamic> json) =>
    _$CustomerAnalyticsModelImpl(
      newCustomers: (json['new_customers'] as num).toInt(),
      returningCustomers: (json['returning_customers'] as num).toInt(),
      totalCustomers: (json['total_customers'] as num).toInt(),
      repeatPurchaseRate: (json['repeat_purchase_rate'] as num).toDouble(),
      averagePurchaseFrequency:
          (json['average_purchase_frequency'] as num).toDouble(),
      retentionRate: (json['retention_rate'] as num).toDouble(),
      averageRevenuePerCustomerPaise:
          (json['average_revenue_per_customer_paise'] as num).toInt(),
      acquisitionChannels:
          Map<String, int>.from(json['acquisition_channels'] as Map),
    );

Map<String, dynamic> _$$CustomerAnalyticsModelImplToJson(
        _$CustomerAnalyticsModelImpl instance) =>
    <String, dynamic>{
      'new_customers': instance.newCustomers,
      'returning_customers': instance.returningCustomers,
      'total_customers': instance.totalCustomers,
      'repeat_purchase_rate': instance.repeatPurchaseRate,
      'average_purchase_frequency': instance.averagePurchaseFrequency,
      'retention_rate': instance.retentionRate,
      'average_revenue_per_customer_paise':
          instance.averageRevenuePerCustomerPaise,
      'acquisition_channels': instance.acquisitionChannels,
    };

_$ProfitabilityAnalyticsModelImpl _$$ProfitabilityAnalyticsModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ProfitabilityAnalyticsModelImpl(
      grossProfitPaise: (json['gross_profit_paise'] as num).toInt(),
      grossMarginPercent: (json['gross_margin_percent'] as num).toDouble(),
      contributionMarginPaise:
          (json['contribution_margin_paise'] as num).toInt(),
      operatingExpenses:
          Map<String, int>.from(json['operating_expenses'] as Map),
      foodCostPercent: (json['food_cost_percent'] as num?)?.toDouble(),
      estimatedOperatingProfitPaise:
          (json['estimated_operating_profit_paise'] as num?)?.toInt(),
      operatingMarginPercent:
          (json['operating_margin_percent'] as num?)?.toDouble(),
      hasSufficientCostData: json['has_sufficient_cost_data'] as bool? ?? false,
    );

Map<String, dynamic> _$$ProfitabilityAnalyticsModelImplToJson(
        _$ProfitabilityAnalyticsModelImpl instance) =>
    <String, dynamic>{
      'gross_profit_paise': instance.grossProfitPaise,
      'gross_margin_percent': instance.grossMarginPercent,
      'contribution_margin_paise': instance.contributionMarginPaise,
      'operating_expenses': instance.operatingExpenses,
      'food_cost_percent': instance.foodCostPercent,
      'estimated_operating_profit_paise':
          instance.estimatedOperatingProfitPaise,
      'operating_margin_percent': instance.operatingMarginPercent,
      'has_sufficient_cost_data': instance.hasSufficientCostData,
    };

_$TimeComparisonModelImpl _$$TimeComparisonModelImplFromJson(
        Map<String, dynamic> json) =>
    _$TimeComparisonModelImpl(
      period: json['period'] as String,
      currentValue: (json['current_value'] as num).toInt(),
      previousValue: (json['previous_value'] as num).toInt(),
      changePercent: (json['change_percent'] as num).toDouble(),
      trend: json['trend'] as String,
    );

Map<String, dynamic> _$$TimeComparisonModelImplToJson(
        _$TimeComparisonModelImpl instance) =>
    <String, dynamic>{
      'period': instance.period,
      'current_value': instance.currentValue,
      'previous_value': instance.previousValue,
      'change_percent': instance.changePercent,
      'trend': instance.trend,
    };

_$BusinessHighlightsModelImpl _$$BusinessHighlightsModelImplFromJson(
        Map<String, dynamic> json) =>
    _$BusinessHighlightsModelImpl(
      highlights: (json['highlights'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      featuredInsight: json['featured_insight'] as String?,
      topPerformingDay: json['top_performing_day'] as String?,
      worstPerformingDay: json['worst_performing_day'] as String?,
      bestSellingProduct: json['best_selling_product'] as String?,
      growthArea: json['growth_area'] as String?,
      concernArea: json['concern_area'] as String?,
    );

Map<String, dynamic> _$$BusinessHighlightsModelImplToJson(
        _$BusinessHighlightsModelImpl instance) =>
    <String, dynamic>{
      'highlights': instance.highlights,
      'featured_insight': instance.featuredInsight,
      'top_performing_day': instance.topPerformingDay,
      'worst_performing_day': instance.worstPerformingDay,
      'best_selling_product': instance.bestSellingProduct,
      'growth_area': instance.growthArea,
      'concern_area': instance.concernArea,
    };

_$DashboardDataModelImpl _$$DashboardDataModelImplFromJson(
        Map<String, dynamic> json) =>
    _$DashboardDataModelImpl(
      todaySummary: DailySummaryModel.fromJson(
          json['today_summary'] as Map<String, dynamic>),
      monthlyAnalytics: SalesAnalyticsModel.fromJson(
          json['monthly_analytics'] as Map<String, dynamic>),
      previousMonthAnalytics: SalesAnalyticsModel.fromJson(
          json['previous_month_analytics'] as Map<String, dynamic>),
      recentDays: (json['recent_days'] as List<dynamic>)
          .map((e) => DailySummaryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      highlights: BusinessHighlightsModel.fromJson(
          json['highlights'] as Map<String, dynamic>),
      insights: (json['insights'] as List<dynamic>)
          .map((e) => InsightModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      recommendations: (json['recommendations'] as List<dynamic>)
          .map((e) => RecommendationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      latestReport: json['latest_report'] == null
          ? null
          : ReportModel.fromJson(json['latest_report'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$DashboardDataModelImplToJson(
        _$DashboardDataModelImpl instance) =>
    <String, dynamic>{
      'today_summary': instance.todaySummary,
      'monthly_analytics': instance.monthlyAnalytics,
      'previous_month_analytics': instance.previousMonthAnalytics,
      'recent_days': instance.recentDays,
      'highlights': instance.highlights,
      'insights': instance.insights,
      'recommendations': instance.recommendations,
      'latest_report': instance.latestReport,
    };
