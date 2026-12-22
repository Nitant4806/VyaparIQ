import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/app_exceptions.dart';
import '../../core/errors/failure.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/extensions.dart';
import '../models/analytics_model.dart';
import '../models/insight_model.dart';
import '../models/report_model.dart';

abstract class AnalyticsRepository {
  Future<Result<SalesAnalyticsModel>> getSalesAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    final DateTime? previousStartDate,
    final DateTime? previousEndDate,
  });
  
  Future<Result<ProductAnalyticsModel>> getProductAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    final int? limit,
  });
  
  Future<Result<CustomerAnalyticsModel>> getCustomerAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  });
  
  Future<Result<ProfitabilityAnalyticsModel>> getProfitabilityAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  });
  
  Future<Result<List<TimeComparisonModel>>> getTimeComparisons({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  });
  
  Future<Result<BusinessHighlightsModel>> getBusinessHighlights({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  });
  
  Future<Result<DashboardDataModel>> getDashboardData(final String businessId);
  
  Future<Result<Map<String, int>>> getRevenueByPeriod({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    required final String period, // day, week, month
  });
  
  Future<Result<Map<String, int>>> getOrdersByPeriod({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    required final String period,
  });
  
  Future<Result<Map<String, int>>> getWeekdayComparison({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  });
  
  Future<Result<Map<String, int>>> getHourlySales({
    required final String businessId,
    required final DateTime date,
  });
  
  Future<Result<Map<String, int>>> getPaymentMethodBreakdown({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  });

  Future<Result<DailySummaryModel>> getDailySummary(final String businessId, final DateTime date);
  Future<Result<List<DailySummaryModel>>> getDailySummaries({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  });
  Future<Result<List<InsightModel>>> getInsights({
    required final String businessId,
    final String? status,
    final int? limit,
  });
  Future<Result<List<RecommendationModel>>> getRecommendations({
    required final String businessId,
    final String? status,
    final int? limit,
  });
  Future<Result<ReportModel?>> getLatestPublishedReport(final String businessId);
}

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  final SupabaseClient _client;
  
  AnalyticsRepositoryImpl(this._client);
  
  @override
  Future<Result<SalesAnalyticsModel>> getSalesAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    final DateTime? previousStartDate,
    final DateTime? previousEndDate,
  }) async {
    return runCatching(() async {
      final results = await Future.wait<dynamic>([
        _getAggregatedData(businessId, startDate, endDate),
        if (previousStartDate != null && previousEndDate != null)
          _getAggregatedData(businessId, previousStartDate, previousEndDate)
        else
          Future<Map<String, int>?>.value(null),
        getRevenueByPeriod(
          businessId: businessId,
          startDate: startDate,
          endDate: endDate,
          period: 'day',
        ).then((final r) => r.fold((final _) => <String, int>{}, (final d) => d)),
        getWeekdayComparison(
          businessId: businessId,
          startDate: startDate,
          endDate: endDate,
        ).then((final r) => r.fold((final _) => <String, int>{}, (final d) => d)),
        getPaymentMethodBreakdown(
          businessId: businessId,
          startDate: startDate,
          endDate: endDate,
        ).then((final r) => r.fold((final _) => <String, int>{}, (final d) => d)),
      ]);

      final currentData = results[0] as Map<String, int>;
      final previousData = results[1] as Map<String, int>?;
      final dailyTrend = results[2] as Map<String, int>;
      final weekdayComparison = results[3] as Map<String, int>;
      final paymentMethods = results[4] as Map<String, int>;
      
      final revenueGrowth = previousData != null && previousData['net_sales'] != null && (previousData['net_sales'] as int) > 0
          ? ((currentData['net_sales']! - previousData['net_sales']!) / previousData['net_sales']! * 100)
          : 0.0;
      
      return SalesAnalyticsModel(
        grossSalesPaise: currentData['gross_sales'] ?? 0,
        netSalesPaise: currentData['net_sales'] ?? 0,
        totalOrders: currentData['total_orders'] ?? 0,
        averageOrderValuePaise: currentData['total_orders'] != null && currentData['total_orders']! > 0
            ? (currentData['net_sales']! ~/ currentData['total_orders']!)
            : 0,
        dailySalesAveragePaise: _calculateDailyAverage(currentData, startDate, endDate),
        weeklyRevenuePaise: currentData['net_sales'] ?? 0,
        monthlyRevenuePaise: currentData['net_sales'] ?? 0,
        revenueGrowthPercent: revenueGrowth,
        totalDiscountsPaise: currentData['total_discounts'] ?? 0,
        totalRefundsPaise: currentData['total_refunds'] ?? 0,
        paymentMethodBreakdown: paymentMethods,
        dailyTrend: dailyTrend,
        weekdayComparison: weekdayComparison,
      );
    });
  }
  
  @override
  Future<Result<ProductAnalyticsModel>> getProductAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    final int? limit,
  }) async {
    return runCatching(() async {
      final startStr = startDate.toIso8601String().split('T').first;
      final endStr = endDate.toIso8601String().split('T').first;
      
      final response = await _client
          .from('sales_items')
          .select('''
            product_id,
            product_name,
            category,
            quantity,
            unit_price_paise,
            discount_paise,
            line_total_paise,
            products!product_id(unit_cost_paise),
            sales_transactions!inner(transaction_date)
          ''')
          .eq('business_id', businessId)
          .gte('sales_transactions.transaction_date', startStr)
          .lte('sales_transactions.transaction_date', endStr);
      
      // Aggregate by product
      final productMap = <String, ProductPerformanceModel>{};
      
      for (final row in response) {
        final productId = row['product_id'] as String? ?? 'unknown_${row['product_name']}';
        final productName = row['product_name'] as String;
        final category = row['category'] as String?;
        final quantity = row['quantity'] as int;
        final unitPrice = row['unit_price_paise'] as int;
        final discount = row['discount_paise'] as int? ?? 0;
        final lineTotal = row['line_total_paise'] as int;
        final unitCost = (row['products'] as Map<String, dynamic>?)?['unit_cost_paise'] as int?;
        
        if (productMap.containsKey(productId)) {
          final existing = productMap[productId]!;
          final newQty = existing.quantitySold + quantity;
          final newRev = existing.revenuePaise + lineTotal;
          final effectiveCost = unitCost ?? existing.unitCostPaise;
          final newMargin = effectiveCost != null ? (newRev - newQty * effectiveCost) : null;
          productMap[productId] = ProductPerformanceModel(
            productId: productId,
            productName: productName,
            category: category,
            quantitySold: newQty,
            revenuePaise: newRev,
            averagePricePaise: newQty > 0 ? newRev ~/ newQty : existing.averagePricePaise,
            discountPaise: (existing.discountPaise ?? 0) + discount,
            unitCostPaise: effectiveCost,
            contributionMarginPaise: newMargin,
            contributionMarginPercent: newMargin != null && newRev > 0
                ? (newMargin / newRev * 100)
                : null,
          );
        } else {
          productMap[productId] = ProductPerformanceModel(
            productId: productId,
            productName: productName,
            category: category,
            quantitySold: quantity,
            revenuePaise: lineTotal,
            averagePricePaise: unitPrice,
            discountPaise: discount,
            unitCostPaise: unitCost,
            contributionMarginPaise: unitCost != null ? (lineTotal - quantity * unitCost) : null,
            contributionMarginPercent: unitCost != null && lineTotal > 0 
                ? ((lineTotal - quantity * unitCost) / lineTotal * 100) 
                : null,
          );
        }
      }
      
      final products = productMap.values.toList()
        ..sort((final a, final b) => b.revenuePaise.compareTo(a.revenuePaise));
      
      final topProducts = products.take(limit ?? 10).toList();
      final bottomProducts = products.reversed.take(limit ?? 5).toList();
      
      final totalProductsSold = products.fold(0, (final sum, final p) => sum + p.quantitySold);
      final totalRevenue = products.fold(0, (final sum, final p) => sum + p.revenuePaise);
      final averageSellingPrice = totalProductsSold > 0 ? totalRevenue ~/ totalProductsSold : 0;
      
      final categoryBreakdown = products.groupBy((final p) => p.category ?? 'Uncategorized')
          .map((final k, final v) => MapEntry(k, v.fold(0, (final sum, final p) => sum + p.revenuePaise)));
      
      return ProductAnalyticsModel(
        topProducts: topProducts,
        bottomProducts: bottomProducts,
        totalProductsSold: totalProductsSold,
        totalRevenuePaise: totalRevenue,
        averageSellingPricePaise: averageSellingPrice.toDouble(),
        categoryBreakdown: categoryBreakdown,
      );
    });
  }
  
  @override
  Future<Result<CustomerAnalyticsModel>> getCustomerAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  }) async {
    return runCatching(() async {
      final startStr = startDate.toIso8601String().split('T').first;
      final endStr = endDate.toIso8601String().split('T').first;
      try {
        final raw = await _client.rpc(
          'get_customer_analytics_rpc',
          params: {
            'p_business_id': businessId,
            'p_start_date': startStr,
            'p_end_date': endStr,
          },
        );
        if (raw is Map<String, dynamic>) {
          final channelsRaw = raw['acquisition_channels'];
          final channels = <String, int>{};
          if (channelsRaw is Map) {
            for (final entry in channelsRaw.entries) {
              channels[entry.key.toString()] = (entry.value as num?)?.toInt() ?? 0;
            }
          }
          return CustomerAnalyticsModel(
            newCustomers: (raw['new_customers'] as num?)?.toInt() ?? 0,
            returningCustomers: (raw['returning_customers'] as num?)?.toInt() ?? 0,
            totalCustomers: (raw['total_customers'] as num?)?.toInt() ?? 0,
            repeatPurchaseRate: (raw['repeat_purchase_rate'] as num?)?.toDouble() ?? 0.0,
            averagePurchaseFrequency: (raw['average_purchase_frequency'] as num?)?.toDouble() ?? 0.0,
            retentionRate: (raw['retention_rate'] as num?)?.toDouble() ?? 0.0,
            averageRevenuePerCustomerPaise:
                (raw['average_revenue_per_customer_paise'] as num?)?.toInt() ?? 0,
            acquisitionChannels: channels,
          );
        }
      } on PostgrestException catch (_) {
        // Fallback if Phase 5 migration has not been applied yet
      }
      return const CustomerAnalyticsModel(
        newCustomers: 0,
        returningCustomers: 0,
        totalCustomers: 0,
        repeatPurchaseRate: 0.0,
        averagePurchaseFrequency: 0.0,
        retentionRate: 0.0,
        averageRevenuePerCustomerPaise: 0,
        acquisitionChannels: {},
      );
    });
  }
  
  @override
  Future<Result<ProfitabilityAnalyticsModel>> getProfitabilityAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  }) async {
    return runCatching(() async {
      final startStr = startDate.toIso8601String().split('T').first;
      final endStr = endDate.toIso8601String().split('T').first;
      
      // Get sales with costs filtered by transaction_date
      final salesItems = await _client
          .from('sales_items')
          .select('line_total_paise, quantity, products!product_id(unit_cost_paise), sales_transactions!inner(transaction_date)')
          .eq('business_id', businessId)
          .gte('sales_transactions.transaction_date', startStr)
          .lte('sales_transactions.transaction_date', endStr);

      int totalRevenue = 0;
      int totalCost = 0;
      int itemsWithCost = 0;

      for (final item in salesItems) {
        final lineTotal = item['line_total_paise'] as int;
        totalRevenue += lineTotal;

        final product = item['products'] as Map<String, dynamic>?;
        if (product != null && product['unit_cost_paise'] != null) {
          final unitCost = product['unit_cost_paise'] as int;
          final quantity = item['quantity'] as int? ?? 1;
          totalCost += unitCost * quantity;
          itemsWithCost++;
        }
      }
      
      // Get expenses
      final expenses = await _client
          .from('expenses')
          .select('amount_paise, expense_category')
          .eq('business_id', businessId)
          .gte('expense_date', startStr)
          .lte('expense_date', endStr);
      
      final operatingExpenses = <String, int>{};
      int totalOperatingExpenses = 0;
      
      for (final exp in expenses) {
        final category = exp['expense_category'] as String;
        final amount = exp['amount_paise'] as int;
        operatingExpenses[category] = (operatingExpenses[category] ?? 0) + amount;
        totalOperatingExpenses += amount;
      }
      
      final hasSufficientCostData = itemsWithCost > 0 && itemsWithCost == salesItems.length;
      final grossProfit = totalRevenue - totalCost;
      final grossMargin = totalRevenue > 0 ? (grossProfit / totalRevenue * 100) : 0.0;
      final contributionMargin = grossProfit; // Simplified
      final estimatedOperatingProfit = hasSufficientCostData ? grossProfit - totalOperatingExpenses : null;
      final operatingMargin = estimatedOperatingProfit != null && totalRevenue > 0
          ? (estimatedOperatingProfit / totalRevenue * 100)
          : null;
      
      double? foodCostPercent;
      if (hasSufficientCostData && totalRevenue > 0) {
        foodCostPercent = totalCost / totalRevenue * 100;
      }
      
      return ProfitabilityAnalyticsModel(
        grossProfitPaise: grossProfit,
        grossMarginPercent: grossMargin,
        contributionMarginPaise: contributionMargin,
        foodCostPercent: foodCostPercent,
        operatingExpenses: operatingExpenses,
        estimatedOperatingProfitPaise: estimatedOperatingProfit,
        operatingMarginPercent: operatingMargin,
        hasSufficientCostData: hasSufficientCostData,
      );
    });
  }
  
  @override
  Future<Result<List<TimeComparisonModel>>> getTimeComparisons({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  }) async {
    return runCatching(() async {
      // Compare with previous period
      final daysDiff = endDate.difference(startDate).inDays;
      final previousEnd = startDate.subtract(const Duration(days: 1));
      final previousStart = previousEnd.subtract(Duration(days: daysDiff));
      
      final current = await _getAggregatedData(businessId, startDate, endDate);
      final previous = await _getAggregatedData(businessId, previousStart, previousEnd);
      
      final currentAov = current['total_orders'] != null && current['total_orders']! > 0
          ? (current['net_sales']! ~/ current['total_orders']!)
          : 0;
      final previousAov = previous['total_orders'] != null && previous['total_orders']! > 0
          ? (previous['net_sales']! ~/ previous['total_orders']!)
          : 0;
      final aovChange = previousAov > 0 ? ((currentAov - previousAov) / previousAov * 100) : 0.0;

      return [
        TimeComparisonModel(
          period: 'Revenue',
          currentValue: current['net_sales'] ?? 0,
          previousValue: previous['net_sales'] ?? 0,
          changePercent: previous['net_sales'] != null && previous['net_sales']! > 0
              ? ((current['net_sales']! - previous['net_sales']!) / previous['net_sales']! * 100)
              : 0,
          trend: (current['net_sales'] ?? 0) > (previous['net_sales'] ?? 0)
              ? 'up'
              : ((current['net_sales'] ?? 0) < (previous['net_sales'] ?? 0) ? 'down' : 'neutral'),
        ),
        TimeComparisonModel(
          period: 'Orders',
          currentValue: current['total_orders'] ?? 0,
          previousValue: previous['total_orders'] ?? 0,
          changePercent: previous['total_orders'] != null && previous['total_orders']! > 0
              ? ((current['total_orders']! - previous['total_orders']!) / previous['total_orders']! * 100)
              : 0,
          trend: (current['total_orders'] ?? 0) > (previous['total_orders'] ?? 0)
              ? 'up'
              : ((current['total_orders'] ?? 0) < (previous['total_orders'] ?? 0) ? 'down' : 'neutral'),
        ),
        TimeComparisonModel(
          period: 'Average Order Value',
          currentValue: currentAov,
          previousValue: previousAov,
          changePercent: aovChange,
          trend: currentAov > previousAov ? 'up' : (currentAov < previousAov ? 'down' : 'neutral'),
        ),
      ];
    });
  }
  
  @override
  Future<Result<BusinessHighlightsModel>> getBusinessHighlights({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  }) async {
    return runCatching(() async {
      final dailySummaries = await _client
          .from('daily_summaries')
          .select('summary_date, net_sales_paise, total_orders')
          .eq('business_id', businessId)
          .gte('summary_date', startDate.toIso8601String().split('T').first)
          .lte('summary_date', endDate.toIso8601String().split('T').first)
          .order('summary_date', ascending: true);
      
      if (dailySummaries.isEmpty) {
        return const BusinessHighlightsModel(highlights: []);
      }
      
      final sortedByRevenue = dailySummaries.toList()
        ..sort((final a, final b) => (b['net_sales_paise'] as int).compareTo(a['net_sales_paise'] as int));
      
      final topDay = sortedByRevenue.first;
      final bottomDay = sortedByRevenue.last;
      
      final topDayDate = DateTime.parse(topDay['summary_date'] as String);
      final bottomDayDate = DateTime.parse(bottomDay['summary_date'] as String);
      
      final topDayRevenuePaise = topDay['net_sales_paise'] as int;
      final bottomDayRevenuePaise = bottomDay['net_sales_paise'] as int;
      final topDateStr =
          '${topDayDate.day.toString().padLeft(2, '0')}/${topDayDate.month.toString().padLeft(2, '0')}';
      final bottomDateStr =
          '${bottomDayDate.day.toString().padLeft(2, '0')}/${bottomDayDate.month.toString().padLeft(2, '0')}';
      final highlights = <String>[
        'Top performing day: ${topDayDate.weekdayName}, $topDateStr (${CurrencyFormatter.formatPaise(topDayRevenuePaise, showDecimals: false)})',
        'Lowest performing day: ${bottomDayDate.weekdayName}, $bottomDateStr (${CurrencyFormatter.formatPaise(bottomDayRevenuePaise, showDecimals: false)})',
      ];
      
      // Add growth highlight
      final firstWeek = dailySummaries.where((final d) {
        final date = DateTime.parse(d['summary_date'] as String);
        return date.difference(startDate).inDays < 7;
      }).toList();
      
      final lastWeek = dailySummaries.where((final d) {
        final date = DateTime.parse(d['summary_date'] as String);
        return endDate.difference(date).inDays < 7;
      }).toList();
      
      if (firstWeek.isNotEmpty && lastWeek.isNotEmpty) {
        final firstWeekAvg = firstWeek.fold(0, (final sum, final d) => sum + (d['net_sales_paise'] as int)) / firstWeek.length;
        final lastWeekAvg = lastWeek.fold(0, (final sum, final d) => sum + (d['net_sales_paise'] as int)) / lastWeek.length;
        
        if (firstWeekAvg > 0) {
          if (lastWeekAvg > firstWeekAvg) {
            final diff = lastWeekAvg - firstWeekAvg;
            final growth = (diff / firstWeekAvg * 100).toStringAsFixed(1);
            highlights.add('Revenue trending upward: +$growth% vs first week');
          } else if (lastWeekAvg < firstWeekAvg) {
            final diff = lastWeekAvg - firstWeekAvg;
            final growth = (diff / firstWeekAvg * 100).toStringAsFixed(1);
            highlights.add('Revenue trending downward: $growth% vs first week');
          }
        }
      }
      
      return BusinessHighlightsModel(
        highlights: highlights,
        topPerformingDay: topDayDate.weekdayName,
        worstPerformingDay: bottomDayDate.weekdayName,
      );
    });
  }
  
  @override
  Future<Result<DashboardDataModel>> getDashboardData(final String businessId) async {
    return runCatching(() async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      // Fetch up to last 90 days of summaries so historical imports show immediately
      final recent90Result = await getDailySummaries(
        businessId: businessId,
        startDate: today.subtract(const Duration(days: 90)),
        endDate: today,
      );
      final recent90 = recent90Result.fold((final _) => <DailySummaryModel>[], (final d) => d);

      final matchingToday = recent90.where((final d) =>
          d.summaryDate.year == today.year &&
          d.summaryDate.month == today.month &&
          d.summaryDate.day == today.day);
      var todaySummary = matchingToday.isNotEmpty
          ? matchingToday.first
          : DailySummaryModel(
              id: '',
              businessId: businessId,
              summaryDate: today,
              totalSalesPaise: 0,
              totalOrders: 0,
              netSalesPaise: 0,
              calculatedAt: now,
            );

      // If today has no data yet, use the latest day with recorded data
      final activeDate = (todaySummary.totalOrders == 0 && recent90.isNotEmpty)
          ? recent90.last.summaryDate
          : today;
      if (todaySummary.totalOrders == 0 && recent90.isNotEmpty) {
        todaySummary = recent90.last;
      }

      final monthStart = DateTime(activeDate.year, activeDate.month);
      final monthEnd = DateTime(activeDate.year, activeDate.month + 1, 0);
      final effectiveMonthEnd = monthEnd.isAfter(today) ? today : monthEnd;
      final lastMonthStart = DateTime(activeDate.year, activeDate.month - 1);
      final lastMonthEnd = DateTime(activeDate.year, activeDate.month, 0);

      final parallelResults = await Future.wait<dynamic>([
        getSalesAnalytics(
          businessId: businessId,
          startDate: monthStart,
          endDate: effectiveMonthEnd,
          previousStartDate: lastMonthStart,
          previousEndDate: lastMonthEnd,
        ),
        getSalesAnalytics(
          businessId: businessId,
          startDate: lastMonthStart,
          endDate: lastMonthEnd,
        ),
        getBusinessHighlights(
          businessId: businessId,
          startDate: monthStart,
          endDate: effectiveMonthEnd,
        ),
        getInsights(
          businessId: businessId,
          status: 'published',
        ),
        getRecommendations(
          businessId: businessId,
        ),
        getLatestPublishedReport(businessId),
      ]);

      final monthlyAnalyticsResult = parallelResults[0] as Result<SalesAnalyticsModel>;
      final previousMonthAnalyticsResult = parallelResults[1] as Result<SalesAnalyticsModel>;
      final highlightsResult = parallelResults[2] as Result<BusinessHighlightsModel>;
      final insightsResult = parallelResults[3] as Result<List<InsightModel>>;
      final recommendationsResult = parallelResults[4] as Result<List<RecommendationModel>>;
      final latestReportResult = parallelResults[5] as Result<ReportModel?>;

      final recentDays = recent90.length > 30
          ? recent90.sublist(recent90.length - 30)
          : recent90;

      // Create empty sales analytics if none exists
      const emptySalesAnalytics = SalesAnalyticsModel(
        grossSalesPaise: 0,
        netSalesPaise: 0,
        totalOrders: 0,
        averageOrderValuePaise: 0,
        dailySalesAveragePaise: 0,
        weeklyRevenuePaise: 0,
        monthlyRevenuePaise: 0,
        revenueGrowthPercent: 0.0,
        totalDiscountsPaise: 0,
        totalRefundsPaise: 0,
        paymentMethodBreakdown: {},
        dailyTrend: {},
        weekdayComparison: {},
      );

      return DashboardDataModel(
        todaySummary: todaySummary,
        monthlyAnalytics: monthlyAnalyticsResult.fold((final _) => emptySalesAnalytics, (final d) => d),
        previousMonthAnalytics: previousMonthAnalyticsResult.fold((final _) => emptySalesAnalytics, (final d) => d),
        recentDays: recentDays,
        highlights: highlightsResult.fold((final _) => const BusinessHighlightsModel(highlights: []), (final d) => d),
        insights: insightsResult.fold((final _) => [], (final d) => d),
        recommendations: recommendationsResult.fold((final _) => [], (final d) => d),
        latestReport: latestReportResult.fold((final _) => null, (final d) => d),
      );
    });
  }
  
  @override
  Future<Result<Map<String, int>>> getRevenueByPeriod({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    required final String period,
  }) async {
    return runCatching(() async {
      final startStr = startDate.toIso8601String().split('T').first;
      final endStr = endDate.toIso8601String().split('T').first;
      
      final summaries = await _client
          .from('daily_summaries')
          .select('summary_date, net_sales_paise')
          .eq('business_id', businessId)
          .gte('summary_date', startStr)
          .lte('summary_date', endStr)
          .order('summary_date', ascending: true);
      
      final result = <String, int>{};
      for (final s in summaries) {
        final date = DateTime.parse(s['summary_date'] as String);
        String key;
        switch (period) {
          case 'day':
            key = date.toIso8601String().split('T').first;
          case 'week':
            key = 'W${date.weekOfYear} ${date.year}';
          case 'month':
            key = '${date.monthName} ${date.year}';
          default:
            key = date.toIso8601String().split('T').first;
        }
        result[key] = (result[key] ?? 0) + (s['net_sales_paise'] as int);
      }
      
      return result;
    });
  }
  
  @override
  Future<Result<Map<String, int>>> getOrdersByPeriod({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    required final String period,
  }) async {
    return runCatching(() async {
      final startStr = startDate.toIso8601String().split('T').first;
      final endStr = endDate.toIso8601String().split('T').first;
      
      final summaries = await _client
          .from('daily_summaries')
          .select('summary_date, total_orders')
          .eq('business_id', businessId)
          .gte('summary_date', startStr)
          .lte('summary_date', endStr)
          .order('summary_date', ascending: true);
      
      final result = <String, int>{};
      for (final s in summaries) {
        final date = DateTime.parse(s['summary_date'] as String);
        String key;
        switch (period) {
          case 'day':
            key = date.toIso8601String().split('T').first;
          case 'week':
            key = 'W${date.weekOfYear} ${date.year}';
          case 'month':
            key = '${date.monthName} ${date.year}';
          default:
            key = date.toIso8601String().split('T').first;
        }
        result[key] = (result[key] ?? 0) + (s['total_orders'] as int);
      }
      
      return result;
    });
  }
  
  @override
  Future<Result<Map<String, int>>> getWeekdayComparison({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  }) async {
    return runCatching(() async {
      final startStr = startDate.toIso8601String().split('T').first;
      final endStr = endDate.toIso8601String().split('T').first;
      
      final summaries = await _client
          .from('daily_summaries')
          .select('summary_date, net_sales_paise, total_orders')
          .eq('business_id', businessId)
          .gte('summary_date', startStr)
          .lte('summary_date', endStr);
      
      const weekdayOrder = [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ];
      final result = <String, int>{
        for (final day in weekdayOrder) day: 0,
      };
      for (final s in summaries) {
        final date = DateTime.parse(s['summary_date'] as String);
        final weekday = date.weekdayName;
        result[weekday] = (result[weekday] ?? 0) + (s['net_sales_paise'] as int);
      }
      
      return result;
    });
  }
  
  @override
  Future<Result<Map<String, int>>> getHourlySales({
    required final String businessId,
    required final DateTime date,
  }) async {
    return runCatching(() async {
      final dateStr = date.toIso8601String().split('T').first;
      
      final transactions = await _client
          .from('sales_transactions')
          .select('transaction_time, net_amount_paise')
          .eq('business_id', businessId)
          .eq('transaction_date', dateStr);
      
      final result = <String, int>{};
      for (final t in transactions) {
        final timeStr = t['transaction_time'] as String?;
        if (timeStr != null && timeStr.isNotEmpty) {
          final hour = int.tryParse(timeStr.split(':').first);
          if (hour != null && hour >= 0 && hour < 24) {
            final hourKey = '${hour.toString().padLeft(2, '0')}:00';
            result[hourKey] = (result[hourKey] ?? 0) + (t['net_amount_paise'] as int);
          }
        }
      }
      
      return result;
    });
  }
  
  @override
  Future<Result<Map<String, int>>> getPaymentMethodBreakdown({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  }) async {
    return runCatching(() async {
      final startStr = startDate.toIso8601String().split('T').first;
      final endStr = endDate.toIso8601String().split('T').first;
      
      final transactions = await _client
          .from('sales_transactions')
          .select('payment_method, net_amount_paise')
          .eq('business_id', businessId)
          .gte('transaction_date', startStr)
          .lte('transaction_date', endStr);
      
      final result = <String, int>{};
      for (final t in transactions) {
        final method = t['payment_method'] as String? ?? 'Unknown';
        result[method] = (result[method] ?? 0) + (t['net_amount_paise'] as int);
      }
      
      return result;
    });
  }
  
  Future<Map<String, int>> _getAggregatedData(final String businessId, final DateTime startDate, final DateTime endDate) async {
    final startStr = startDate.toIso8601String().split('T').first;
    final endStr = endDate.toIso8601String().split('T').first;
    
    final summaries = await _client
        .from('daily_summaries')
        .select('total_sales_paise, total_orders, total_discounts_paise, total_refunds_paise, net_sales_paise')
        .eq('business_id', businessId)
        .gte('summary_date', startStr)
        .lte('summary_date', endStr);
    
    int grossSales = 0;
    int totalOrders = 0;
    int totalDiscounts = 0;
    int totalRefunds = 0;
    int netSales = 0;
    
    for (final s in summaries) {
      grossSales += s['total_sales_paise'] as int;
      totalOrders += s['total_orders'] as int;
      totalDiscounts += s['total_discounts_paise'] as int;
      totalRefunds += s['total_refunds_paise'] as int;
      netSales += s['net_sales_paise'] as int;
    }
    
    return {
      'gross_sales': grossSales,
      'total_orders': totalOrders,
      'total_discounts': totalDiscounts,
      'total_refunds': totalRefunds,
      'net_sales': netSales,
    };
  }
  
  int _calculateDailyAverage(final Map<String, int> data, final DateTime start, final DateTime end) {
    final days = end.difference(start).inDays + 1;
    final netSales = data['net_sales'] ?? 0;
    return days > 0 ? netSales ~/ days : 0;
  }

  @override
  Future<Result<DailySummaryModel>> getDailySummary(final String businessId, final DateTime date) async {
    return runCatching(() async {
      final dateStr = date.toIso8601String().split('T').first;
      final response = await _client
          .from('daily_summaries')
          .select()
          .eq('business_id', businessId)
          .eq('summary_date', dateStr)
          .maybeSingle();

      if (response == null) {
        throw const DataNotFoundException();
      }

      return _mapDailySummary(response);
    });
  }

  @override
  Future<Result<List<DailySummaryModel>>> getDailySummaries({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  }) async {
    return runCatching(() async {
      final startStr = startDate.toIso8601String().split('T').first;
      final endStr = endDate.toIso8601String().split('T').first;

      final response = await _client
          .from('daily_summaries')
          .select()
          .eq('business_id', businessId)
          .gte('summary_date', startStr)
          .lte('summary_date', endStr)
          .order('summary_date', ascending: true);

      return response.map(_mapDailySummary).toList();
    });
  }

  @override
  Future<Result<List<InsightModel>>> getInsights({
    required final String businessId,
    final String? status,
    final int? limit,
  }) async {
    return runCatching(() async {
      dynamic query = _client.from('insights').select().eq('business_id', businessId);
      if (status != null) {
        query = query.eq('status', status);
      }
      query = query.order('created_at', ascending: false);
      if (limit != null) {
        query = query.limit(limit);
      }
      final response = await query;
      return response.map<InsightModel>((final row) => InsightModel.fromJson(row as Map<String, dynamic>)).toList();
    });
  }

  @override
  Future<Result<List<RecommendationModel>>> getRecommendations({
    required final String businessId,
    final String? status,
    final int? limit,
  }) async {
    return runCatching(() async {
      dynamic query = _client.from('recommendations').select().eq('business_id', businessId);
      if (status != null) {
        query = query.eq('status', status);
      }
      query = query.order('created_at', ascending: false);
      if (limit != null) {
        query = query.limit(limit);
      }
      final response = await query;
      return response.map<RecommendationModel>((final row) => RecommendationModel.fromJson(row as Map<String, dynamic>)).toList();
    });
  }

  @override
  Future<Result<ReportModel?>> getLatestPublishedReport(final String businessId) async {
    return runCatching(() async {
      final response = await _client
          .from('reports')
          .select('*, versions:report_versions(*)')
          .eq('business_id', businessId)
          .eq('status', 'published')
          .order('published_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) return null;
      final mapped = Map<String, dynamic>.from(response);
      final rawVersions = mapped['versions'] as List<dynamic>?;
      if (rawVersions != null && rawVersions.isNotEmpty) {
        final sortedVersions = rawVersions
            .map((final v) {
              final vMap = Map<String, dynamic>.from(v as Map);
              final rc = vMap['report_content'];
              vMap['report_content'] = rc is Map
                  ? <String, dynamic>{
                      ...Map<String, dynamic>.from(rc),
                      'kpis': (rc['kpis'] as List<dynamic>?) ?? const <dynamic>[],
                      'charts': (rc['charts'] as List<dynamic>?) ?? const <dynamic>[],
                      'insights': (rc['insights'] as List<dynamic>?) ?? const <dynamic>[],
                      'recommendations': (rc['recommendations'] as List<dynamic>?) ?? const <dynamic>[],
                    }
                  : <String, dynamic>{
                      'kpis': const <dynamic>[],
                      'charts': const <dynamic>[],
                      'insights': const <dynamic>[],
                      'recommendations': const <dynamic>[],
                    };
              return vMap;
            })
            .toList()
          ..sort((final a, final b) =>
              ((b['version_number'] as num?)?.toInt() ?? 0)
                  .compareTo((a['version_number'] as num?)?.toInt() ?? 0));
        mapped['versions'] = sortedVersions;
        mapped['content'] = sortedVersions.first['report_content'];
      }
      return ReportModel.fromJson(mapped);
    });
  }

  DailySummaryModel _mapDailySummary(final Map<String, dynamic> row) {
    return DailySummaryModel(
      id: row['id'] as String,
      businessId: row['business_id'] as String,
      summaryDate: DateTime.parse(row['summary_date'] as String),
      totalSalesPaise: row['total_sales_paise'] as int? ?? 0,
      totalOrders: row['total_orders'] as int? ?? 0,
      totalDiscountsPaise: row['total_discounts_paise'] as int? ?? 0,
      totalRefundsPaise: row['total_refunds_paise'] as int? ?? 0,
      netSalesPaise: row['net_sales_paise'] as int? ?? 0,
      totalCustomers: row['total_customers'] as int?,
      dataCompleteness: row['data_completeness'] as String? ?? 'complete',
      calculatedAt: row['calculated_at'] != null
          ? DateTime.parse(row['calculated_at'] as String)
          : DateTime.now(),
    );
  }
}