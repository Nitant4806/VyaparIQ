import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/industry_config.dart';
import '../../../../data/models/analytics_model.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/providers/shopkeeper_providers.dart';
import '../../../../presentation/shared/widgets/chart_widgets.dart';
import '../../../../presentation/shared/widgets/date_picker.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/kpi_card.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';
import '../../../../presentation/shared/widgets/vyapar_components.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  late DateTime _startDate;
  late DateTime _endDate;
  PeriodType _selectedPeriod = PeriodType.day;
  List<Map<String, dynamic>> _menuMatrix = [];
  Map<String, dynamic>? _salonSnapshot;
  int _lowStockCount = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _endDate = today;
    _startDate = today.subtract(const Duration(days: 30));
    WidgetsBinding.instance.addPostFrameCallback((final _) => _initAnalytics());
  }

  Future<void> _loadRange(final String businessId, final DateTime start, final DateTime end) async {
    final spanDays = end.difference(start).inDays + 1;
    final prevEnd = start.subtract(const Duration(days: 1));
    final prevStart = prevEnd.subtract(Duration(days: spanDays - 1));
    await ref.read(analyticsProvider.notifier).loadAnalytics(
      businessId: businessId,
      startDate: start,
      endDate: end,
      previousStartDate: prevStart,
      previousEndDate: prevEnd,
    );
    await _loadIndustryModuleData(businessId, start, end);
  }

  Future<void> _loadIndustryModuleData(
    final String businessId,
    final DateTime start,
    final DateTime end,
  ) async {
    final category = ref.read(selectedBusinessProvider)?.category.toLowerCase() ?? '';
    final startStr = start.toIso8601String().split('T').first;
    final endStr = end.toIso8601String().split('T').first;
    try {
      final client = Supabase.instance.client;
      if (category == 'salon') {
        final snap = await client.rpc(
          'get_kpi_snapshot_rpc',
          params: {
            'p_business_id': businessId,
            'p_start_date': startStr,
            'p_end_date': endStr,
          },
        );
        if (mounted && snap is Map<String, dynamic>) {
          setState(() => _salonSnapshot = snap);
        }
      } else {
        final matrix = await client.rpc(
          'get_menu_engineering_rpc',
          params: {
            'p_business_id': businessId,
            'p_start_date': startStr,
            'p_end_date': endStr,
          },
        );
        var lowStock = 0;
        try {
          final inv = await client
              .from('inventory_items')
              .select('current_quantity, reorder_level')
              .eq('business_id', businessId);
          lowStock = inv.where((final r) {
            final cur = (r['current_quantity'] as num?)?.toDouble() ?? 0;
            final reorder = (r['reorder_level'] as num?)?.toDouble() ?? 0;
            return cur <= reorder;
          }).length;
        } on Exception catch (_) {}
        if (mounted) {
          setState(() {
            _menuMatrix = matrix is List
                ? matrix.whereType<Map>().map((final m) => Map<String, dynamic>.from(m)).toList()
                : [];
            _lowStockCount = lowStock;
          });
        }
      }
    } catch (_) {
      // Gracefully skip when uninitialized (tests) or pre-migration
    }
  }

  Future<void> _initAnalytics() async {
    var business = ref.read(selectedBusinessProvider);
    if (business == null) {
      final res = await ref.read(businessRepositoryProvider).getCurrentUserBusiness();
      res.fold((final _) {}, (final b) {
        business = b;
        ref.read(selectedBusinessProvider.notifier).state = b;
      });
    }
    if (business != null && mounted) {
      await _loadRange(business!.id, _startDate, _endDate);
    }
  }

  @override
  Widget build(final BuildContext context) {
    final business = ref.watch(selectedBusinessProvider);
    final analyticsState = ref.watch(analyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/shopkeeper/home'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.track_changes_rounded),
            tooltip: 'Target Graph',
            onPressed: () => context.go('/shopkeeper/targets'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (business != null) {
                _loadRange(business.id, _startDate, _endDate);
              }
            },
          ),
        ],
      ),
      body: business == null
          ? const EmptyState(title: 'No Business Selected', message: 'Please select a business')
          : analyticsState.when(
              data: (final state) => _buildAnalytics(context, state),
              loading: _buildLoadingState,
              error: (final error, final stack) => ErrorBanner(
                message: 'Failed to load analytics: $error',
                onRetry: () => _loadRange(business.id, _startDate, _endDate),
              ),
            ),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      children: [
        SkeletonLoader(width: double.infinity, height: 100, borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
        const SizedBox(height: AppDimensions.spacingMd),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: MediaQuery.sizeOf(context).width < 450 ? 1.25 : 1.6,
          crossAxisSpacing: AppDimensions.spacingMd,
          mainAxisSpacing: AppDimensions.spacingMd,
          children: List.generate(6, (final _) => const SkeletonLoader(width: double.infinity, height: 120)),
        ),
        const SizedBox(height: AppDimensions.spacingLg),
        SkeletonLoader(width: double.infinity, height: 300, borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
        const SizedBox(height: AppDimensions.spacingLg),
        SkeletonLoader(width: double.infinity, height: 200, borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
      ],
    );
  }

  Widget _buildAnalytics(final BuildContext context, final AnalyticsState state) {
    if (state.salesAnalytics == null && state.isLoading) {
      return _buildLoadingState();
    }

    final sales = state.salesAnalytics;
    final product = state.productAnalytics;
    final profitability = state.profitabilityAnalytics;
    final comparisons = state.timeComparisons;

    return RefreshIndicator(
      onRefresh: () async {
        final business = ref.read(selectedBusinessProvider);
        if (business != null) {
          await _loadRange(business.id, _startDate, _endDate);
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppDimensions.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.isLoading) ...[
                  const LinearProgressIndicator(minHeight: 3),
                  const SizedBox(height: AppDimensions.spacingSm),
                ],
                // Date Range Selector
                DateRangePicker(
                  selectedRange: DateTimeRange(start: _startDate, end: _endDate),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  onChanged: (final range) {
                    setState(() {
                      _startDate = range.start;
                      _endDate = range.end;
                    });
                    final business = ref.read(selectedBusinessProvider);
                    if (business != null) {
                      _loadRange(business.id, range.start, range.end);
                    }
                  },
                  presets: DateRangePreset.defaultPresets(),
                  label: 'Analysis Period',
                ),

                const SizedBox(height: AppDimensions.spacingMd),

                // Period Selector
                VyaparSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const VyaparSectionHeader(
                        kicker: 'Granularity',
                        title: 'View By',
                      ),
                      const SizedBox(height: 12),
                      PeriodSelector(
                        selectedPeriod: _selectedPeriod,
                        onChanged: (final period) => setState(() => _selectedPeriod = period),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppDimensions.spacingMd),

                // Sales Analytics KPIs
                if (sales != null) ...[
                  _buildSalesKPIs(context, sales, comparisons),
                  const SizedBox(height: AppDimensions.spacingMd),
                  _buildRevenueTrendChart(context, sales),
                  const SizedBox(height: AppDimensions.spacingMd),
                  if (sales.weekdayComparison.isNotEmpty) ...[
                    _buildWeekdayChart(context, sales.weekdayComparison),
                    const SizedBox(height: AppDimensions.spacingMd),
                  ],
                  if (sales.paymentMethodBreakdown.isNotEmpty) ...[
                    _buildPaymentMixBar(context, sales.paymentMethodBreakdown),
                    const SizedBox(height: AppDimensions.spacingMd),
                  ],
                ],

                // Period-over-Period Comparison (Current vs Previous)
                if (comparisons.isNotEmpty) ...[
                  _buildTimeComparisons(context, comparisons),
                  const SizedBox(height: AppDimensions.spacingMd),
                ],

                // Product Analytics
                if (product != null) ...[
                  _buildProductAnalytics(context, product),
                  const SizedBox(height: AppDimensions.spacingMd),
                ],

                // Profitability (only when cost/expense data is available)
                if (profitability != null &&
                    (profitability.hasSufficientCostData ||
                        profitability.operatingExpenses.isNotEmpty)) ...[
                  _buildProfitability(
                    context,
                    profitability,
                    netSalesPaise: sales?.netSalesPaise ?? 0,
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                ],

                // Industry-specific snapshot (Menu Matrix / Salon Utilization)
                if (_menuMatrix.isNotEmpty || _lowStockCount > 0 || _salonSnapshot != null)
                  _buildIndustryModuleCard(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIndustryModuleCard(final BuildContext context) {
    final theme = Theme.of(context);
    final category = ref.watch(selectedBusinessProvider)?.category.toLowerCase() ?? '';

    if (category == 'salon' && _salonSnapshot != null) {
      final sm = (_salonSnapshot!['salon_metrics'] as Map?) ?? {};
      final util = (sm['utilization_pct'] as num?)?.toDouble();
      final noShow = (sm['no_show_rate_pct'] as num?)?.toDouble();
      final employees = (_salonSnapshot!['employees'] is List)
          ? (_salonSnapshot!['employees'] as List).whereType<Map>().take(5).toList()
          : <Map>[];
      return VyaparSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const VyaparSectionHeader(kicker: 'Salon Module', title: 'Stylist & Appointment Performance'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (util != null) VyaparStatusBadge(label: 'Utilization ${util.toStringAsFixed(0)}%', color: AppColors.primaryTeal),
                if (noShow != null) VyaparStatusBadge(label: 'No-Show ${noShow.toStringAsFixed(1)}%', color: noShow >= 15 ? AppColors.danger : AppColors.success),
              ],
            ),
            if (employees.isNotEmpty) ...[
              const SizedBox(height: 12),
              ...employees.map(
                (final e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(e['name']?.toString() ?? 'Stylist', style: theme.textTheme.bodyMedium),
                      Text(
                        CurrencyFormatter.formatPaise((e['revenue_paise'] as num?)?.toInt() ?? 0, showDecimals: false),
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    final counts = <String, int>{'star': 0, 'plowhorse': 0, 'puzzle': 0, 'dog': 0};
    for (final item in _menuMatrix) {
      final q = item['quadrant']?.toString() ?? 'dog';
      counts[q] = (counts[q] ?? 0) + 1;
    }

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VyaparSectionHeader(
            kicker: category == 'cafe' ? 'Café Module' : 'Restaurant Module',
            title: 'Menu Engineering & Stock Alerts',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              VyaparStatusBadge(label: 'Stars · ${counts['star']}', color: AppColors.success),
              VyaparStatusBadge(label: 'Plowhorses · ${counts['plowhorse']}', color: AppColors.primaryTeal),
              VyaparStatusBadge(label: 'Puzzles · ${counts['puzzle']}', color: AppColors.warning),
              VyaparStatusBadge(label: 'Dogs · ${counts['dog']}', color: AppColors.danger),
              if (_lowStockCount > 0)
                VyaparStatusBadge(label: '$_lowStockCount Low Stock', color: AppColors.danger),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSalesKPIs(
    final BuildContext context,
    final SalesAnalyticsModel sales,
    final List<TimeComparisonModel> comparisons,
  ) {
    final ordersComp = comparisons
        .where((final c) =>
            c.period.toLowerCase().contains('order') &&
            !c.period.toLowerCase().contains('value'))
        .firstOrNull;
    final aovComp = comparisons
        .where((final c) =>
            c.period.toLowerCase().contains('aov') ||
            c.period.toLowerCase().contains('order value'))
        .firstOrNull;

    final kpis = [
      KPICardModel(
        key: 'total_revenue',
        label: 'Total Revenue',
        value: sales.formattedNetSales,
        growthPercent: sales.revenueGrowthPercent,
        trend: sales.growthTrend,
        comparisonLabel: 'vs previous period',
        icon: Icons.currency_rupee,
        iconColor: AppColors.success,
      ),
      KPICardModel(
        key: 'total_orders',
        label: 'Total Orders',
        value: sales.totalOrders.toString(),
        growthPercent: ordersComp?.changePercent,
        trend: ordersComp?.trend,
        comparisonLabel: ordersComp != null ? 'vs previous period' : null,
        icon: Icons.shopping_cart,
        iconColor: AppColors.primaryTeal,
      ),
      KPICardModel(
        key: 'avg_order_value',
        label: 'Avg Order Value',
        value: sales.formattedAverageOrder,
        growthPercent: aovComp?.changePercent,
        trend: aovComp?.trend,
        comparisonLabel: aovComp != null ? 'vs previous period' : null,
        icon: Icons.analytics,
        iconColor: AppColors.warning,
      ),
      KPICardModel(
        key: 'daily_avg',
        label: 'Daily Average',
        value: CurrencyFormatter.formatPaise(sales.dailySalesAveragePaise),
        icon: Icons.calendar_today,
        iconColor: AppColors.info,
      ),
      KPICardModel(
        key: 'discounts',
        label: 'Total Discounts',
        value: CurrencyFormatter.formatPaise(sales.totalDiscountsPaise),
        icon: Icons.local_offer,
        iconColor: AppColors.warning,
      ),
      KPICardModel(
        key: 'refunds',
        label: 'Total Refunds',
        value: CurrencyFormatter.formatPaise(sales.totalRefundsPaise),
        icon: Icons.money_off,
        iconColor: AppColors.danger,
      ),
    ];

    return KPICardGrid(kpis: kpis);
  }

  Map<String, int> _aggregateTrend(final Map<String, int> dailyTrend) {
    if (dailyTrend.isEmpty) return dailyTrend;

    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final grouped = <String, int>{};
    final sortedKeys = dailyTrend.keys.toList()..sort();
    for (final key in sortedKeys) {
      final dt = DateTime.tryParse(key);
      if (dt == null) {
        grouped[key] = (grouped[key] ?? 0) + (dailyTrend[key] ?? 0);
        continue;
      }
      final String bucket;
      if (_selectedPeriod == PeriodType.day) {
        bucket = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';
      } else if (_selectedPeriod == PeriodType.week) {
        final weekStart = dt.subtract(Duration(days: dt.weekday - 1));
        bucket = '${weekStart.day.toString().padLeft(2, '0')}/${weekStart.month.toString().padLeft(2, '0')}';
      } else if (_selectedPeriod == PeriodType.quarter) {
        final q = ((dt.month - 1) ~/ 3) + 1;
        bucket = 'Q$q ${dt.year}';
      } else if (_selectedPeriod == PeriodType.year) {
        bucket = '${dt.year}';
      } else {
        bucket = '${months[dt.month - 1]} ${dt.year}';
      }
      grouped[bucket] = (grouped[bucket] ?? 0) + (dailyTrend[key] ?? 0);
    }
    return grouped;
  }

  Widget _buildRevenueTrendChart(final BuildContext context, final SalesAnalyticsModel sales) {
    final theme = Theme.of(context);
    final trendData = _aggregateTrend(sales.dailyTrend);

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Revenue Trend (${_selectedPeriod.label})',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              VyaparStatusBadge(
                label: CurrencyFormatter.formatPaiseCompact(sales.netSalesPaise),
                color: AppColors.primaryTeal,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          if (trendData.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingMd),
              child: Text(
                'No sales data in the selected date range.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            )
          else if (_selectedPeriod == PeriodType.day && trendData.length >= 2)
            LineChartWidget(
              data: trendData,
              title: '',
              height: 230,
              gradientStartColor: AppColors.primaryTeal,
              gradientEndColor: AppColors.primaryTeal.withValues(alpha: 0.0),
            )
          else
            BarChartWidget(
              data: trendData,
              title: '',
              height: 220,
              barColor: AppColors.primaryTeal,
            ),
        ],
      ),
    );
  }

  Widget _buildTimeComparisons(final BuildContext context, final List<TimeComparisonModel> comparisons) {
    final theme = Theme.of(context);

    String formatMetric(final String period, final int value) {
      if (period.toLowerCase().contains('order') && !period.toLowerCase().contains('value')) {
        return value.toString();
      }
      return CurrencyFormatter.formatPaise(value, showDecimals: false);
    }

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Period-over-Period Comparison',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            'Selected range vs preceding equal period',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          for (int i = 0; i < comparisons.length; i++) ...[
            if (i > 0) const Divider(height: 18),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comparisons[i].period,
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Prev: ${formatMetric(comparisons[i].period, comparisons[i].previousValue)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatMetric(comparisons[i].period, comparisons[i].currentValue),
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    VyaparDeltaChip(percent: comparisons[i].changePercent),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProductAnalytics(final BuildContext context, final ProductAnalyticsModel product) {
    final theme = Theme.of(context);
    final business = ref.watch(selectedBusinessProvider);
    final industry = IndustryConfig.forCategory(business?.category);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    industry.topItemsTitle,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Total: ${product.totalProductsSold} ${industry.unitLabel} • ${CurrencyFormatter.formatPaise(product.totalRevenuePaise, showDecimals: false)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            if (product.topProducts.isEmpty && product.bottomProducts.isEmpty)
              Text(
                'Data not available — ${industry.emptyGuidance}',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            
            if (product.topProducts.isNotEmpty) ...[
              Builder(builder: (final ctx) {
                final topFive = product.topProducts.take(5).toList();
                final maxRev = topFive
                    .map((final p) => p.revenuePaise)
                    .fold<int>(1, (final a, final b) => b > a ? b : a);
                final topTwoRev = topFive
                    .take(2)
                    .fold<int>(0, (final s, final p) => s + p.revenuePaise);
                final topTwoShare = product.totalRevenuePaise > 0
                    ? (topTwoRev / product.totalRevenuePaise) * 100
                    : 0.0;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Best Selling (Revenue Share)',
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (product.totalRevenuePaise > 0 && topFive.length >= 2)
                          VyaparStatusBadge(
                            label: 'Top 2 = ${topTwoShare.toStringAsFixed(0)}%',
                            color: AppColors.primaryTeal,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    ...topFive.asMap().entries.map((final entry) {
                      final p = entry.value;
                      final ratio = (p.revenuePaise / maxRev).clamp(0.0, 1.0);
                      final sharePct = product.totalRevenuePaise > 0
                          ? (p.revenuePaise / product.totalRevenuePaise) * 100
                          : 0.0;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ProductTile(product: p, rank: entry.key + 1),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: ratio,
                                      minHeight: 6,
                                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                      color: AppColors.primaryTeal,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${sharePct.toStringAsFixed(1)}%',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                );
              }),
              const SizedBox(height: AppDimensions.spacingMd),
            ],
            
            if (product.bottomProducts.isNotEmpty) ...[
              Text('Lowest Selling', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: AppDimensions.spacingSm),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: product.bottomProducts.length > 3 ? 3 : product.bottomProducts.length,
                separatorBuilder: (final _, final __) => const SizedBox(height: 8),
                itemBuilder: (final context, final index) {
                  final p = product.bottomProducts[index];
                  return _ProductTile(product: p, rank: product.topProducts.length + index + 1, isLow: true);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWeekdayChart(
    final BuildContext context,
    final Map<String, int> weekdayData,
  ) {
    final theme = Theme.of(context);
    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sales by Day of Week (₹)',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            'Spot slow weekdays vs weekend peaks',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          BarChartWidget(
            data: weekdayData,
            title: '',
            height: 200,
            barColor: AppColors.accentViolet,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMixBar(
    final BuildContext context,
    final Map<String, int> paymentMix,
  ) {
    final theme = Theme.of(context);
    final total = paymentMix.values.fold<int>(0, (final s, final v) => s + v);
    if (total <= 0) return const SizedBox.shrink();

    const palette = [
      AppColors.primaryTeal,
      AppColors.accentViolet,
      AppColors.success,
      AppColors.warning,
      AppColors.info,
    ];
    final entries = paymentMix.entries.toList()
      ..sort((final a, final b) => b.value.compareTo(a.value));

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Method Mix',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 14,
              child: Row(
                children: entries.asMap().entries.map((final item) {
                  final flex = ((item.value.value / total) * 1000).round().clamp(1, 1000);
                  return Expanded(
                    flex: flex,
                    child: Container(color: palette[item.key % palette.length]),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: entries.asMap().entries.map((final item) {
              final pct = (item.value.value / total) * 100;
              final color = palette[item.key % palette.length];
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${item.value.key.toUpperCase()} ${pct.toStringAsFixed(0)}% (${CurrencyFormatter.formatPaiseCompact(item.value.value)})',
                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildProfitability(
    final BuildContext context,
    final ProfitabilityAnalyticsModel profitability, {
    final int netSalesPaise = 0,
  }) {
    final theme = Theme.of(context);
    final category = ref.watch(selectedBusinessProvider)?.category.toLowerCase() ?? '';
    final isFoodBiz = category == 'restaurant' || category == 'cafe';
    final totalExpenses = profitability.operatingExpenses.values
        .fold<int>(0, (final s, final v) => s + v);
    final expenseRatio = netSalesPaise > 0 ? (totalExpenses / netSalesPaise) * 100 : null;
    final sortedExpenses = profitability.operatingExpenses.entries.toList()
      ..sort((final a, final b) => b.value.compareTo(a.value));
    final maxExp = sortedExpenses.isNotEmpty
        ? (sortedExpenses.first.value > 0 ? sortedExpenses.first.value : 1)
        : 1;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Profitability & Expenses', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                if (!profitability.hasSufficientCostData)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues( alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    ),
                    child: const Text(
                      'Limited cost data (est.)',
                      style: TextStyle(fontSize: 10, color: AppColors.warning, fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),

            if (!profitability.hasSufficientCostData)
              Text(
                'Data not available — Profitability metrics require verified product unit costs and expense records.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              )
            else ...[
              Row(
                children: [
                  Expanded(child: _ProfitMetric(label: 'Gross Profit', value: CurrencyFormatter.formatPaise(profitability.grossProfitPaise), color: AppColors.success)),
                  Expanded(child: _ProfitMetric(label: 'Gross Margin', value: '${profitability.grossMarginPercent.toStringAsFixed(1)}%', color: AppColors.primaryTeal)),
                ],
              ),
              if (profitability.foodCostPercent != null) ...[
                const SizedBox(height: AppDimensions.spacingMd),
                Row(
                  children: [
                    Expanded(child: _ProfitMetric(label: isFoodBiz ? 'Food Cost %' : 'COGS %', value: '${profitability.foodCostPercent!.toStringAsFixed(1)}%', color: AppColors.warning)),
                    if (profitability.operatingMarginPercent != null)
                      Expanded(child: _ProfitMetric(label: 'Operating Margin', value: '${profitability.operatingMarginPercent!.toStringAsFixed(1)}%', color: AppColors.info)),
                  ],
                ),
                if (isFoodBiz) ...[
                  const SizedBox(height: 6),
                  Text(
                    profitability.foodCostPercent! > 35
                        ? 'Above typical 28–35% benchmark — review portion sizes, wastage, or supplier costs.'
                        : 'Within or below the typical 28–35% restaurant food-cost benchmark.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: profitability.foodCostPercent! > 35
                          ? AppColors.warning
                          : AppColors.success,
                    ),
                  ),
                ],
              ],
            ],
            
            if (profitability.estimatedOperatingProfitPaise != null) ...[
              const SizedBox(height: AppDimensions.spacingMd),
              _ProfitMetric(label: 'Est. Operating Profit', value: CurrencyFormatter.formatPaise(profitability.estimatedOperatingProfitPaise!), color: profitability.estimatedOperatingProfitPaise! >= 0 ? AppColors.success : AppColors.danger),
            ],
            
            if (sortedExpenses.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.spacingMd),
              Row(
                children: [
                  Expanded(
                    child: Text('Operating Expenses', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  ),
                  if (expenseRatio != null)
                    VyaparStatusBadge(
                      label: '${expenseRatio.toStringAsFixed(1)}% of rev',
                      color: expenseRatio >= 45 ? AppColors.warning : AppColors.info,
                    ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              ...sortedExpenses.map((final e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(e.key, style: theme.textTheme.bodyMedium),
                        Text(
                          CurrencyFormatter.formatPaise(e.value),
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (e.value / maxExp).clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                        color: AppColors.danger.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _ProductTile({required final ProductPerformanceModel product, required final int rank, final bool isLow = false}) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingSm),
      decoration: BoxDecoration(
        color: isLow ? AppColors.danger.withValues( alpha: 0.05) : theme.colorScheme.surfaceContainerHighest.withValues( alpha: 0.5),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isLow ? AppColors.danger : AppColors.primaryTeal,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.productName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                Text(
                  '${product.quantitySold} units • ${product.formattedRevenue}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(product.formattedRevenue, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: isLow ? AppColors.danger : AppColors.success)),
              if (product.contributionMarginPercent != null)
                Text(
                  '${product.contributionMarginPercent!.toStringAsFixed(1)}% margin',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ProfitMetric({required final String label, required final String value, required final Color color}) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: color.withValues( alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: color.withValues( alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}