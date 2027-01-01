import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../data/models/report_model.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/providers/shopkeeper_providers.dart';
import '../../../../presentation/shared/widgets/chart_widgets.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/kpi_card.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';
import '../../../../presentation/shared/widgets/vyapar_components.dart';

class BusinessJourneyScreen extends ConsumerStatefulWidget {
  const BusinessJourneyScreen({super.key});

  @override
  ConsumerState<BusinessJourneyScreen> createState() => _BusinessJourneyScreenState();
}

class _BusinessJourneyScreenState extends ConsumerState<BusinessJourneyScreen> {
  int _selectedMonths = 12;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) => _initData());
  }

  Future<void> _initData() async {
    var business = ref.read(selectedBusinessProvider);
    if (business == null) {
      final res = await ref.read(businessRepositoryProvider).getCurrentUserBusiness();
      res.fold((final _) {}, (final b) {
        business = b;
        ref.read(selectedBusinessProvider.notifier).state = b;
      });
    }
    if (business != null && mounted) {
      await ref.read(businessJourneyProvider.notifier).loadJourney(business!.id, months: _selectedMonths);
    }
  }

  static const List<String> _fullMonths = [
    'january', 'february', 'march', 'april', 'may', 'june',
    'july', 'august', 'september', 'october', 'november', 'december',
  ];
  static const List<String> _shortMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  DateTime _parseMonthKey(final String raw) {
    final clean = raw.trim().toLowerCase().replaceAll("'", '');
    // YYYY-MM or YYYY-MM-DD
    final iso = RegExp(r'^(\d{4})-(\d{1,2})').firstMatch(clean);
    if (iso != null) {
      return DateTime(int.parse(iso.group(1)!), int.parse(iso.group(2)!));
    }
    // "October 2026", "Oct 2026", "Oct 26"
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      final mIdx = _fullMonths.indexWhere((final m) => m.startsWith(parts[0].substring(0, parts[0].length >= 3 ? 3 : parts[0].length)));
      var yr = int.tryParse(parts[1]) ?? 0;
      if (yr > 0 && yr < 100) yr += 2000;
      if (mIdx >= 0 && yr >= 1900) {
        return DateTime(yr, mIdx + 1);
      }
    }
    return DateTime(1970);
  }

  String _shortMonthLabel(final String raw) {
    final dt = _parseMonthKey(raw);
    if (dt.year <= 1970) {
      return raw.length > 8 ? raw.substring(0, 8) : raw;
    }
    final yy = (dt.year % 100).toString().padLeft(2, '0');
    return "${_shortMonths[dt.month - 1]} '$yy";
  }

  List<String> _sortedMonthKeys(final Iterable<String> keys) {
    final list = keys.toSet().toList()
      ..sort((final a, final b) => _parseMonthKey(a).compareTo(_parseMonthKey(b)));
    return list;
  }

  Map<String, int> _sortedShortMonthMap(final Map<String, int> raw) {
    final keys = _sortedMonthKeys(raw.keys);
    return {
      for (final k in keys) _shortMonthLabel(k): raw[k] ?? 0,
    };
  }

  @override
  Widget build(final BuildContext context) {
    final business = ref.watch(selectedBusinessProvider);
    final journeyState = ref.watch(businessJourneyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Journey'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/shopkeeper/home'),
        ),
        actions: [
          PopupMenuButton<int>(
            onSelected: (final value) {
              setState(() => _selectedMonths = value);
              final business = ref.read(selectedBusinessProvider);
              if (business != null) {
                ref.read(businessJourneyProvider.notifier).loadJourney(business.id, months: value);
              }
            },
            itemBuilder: (final context) => [
              const PopupMenuItem(value: 3, child: Text('Last 3 Months')),
              const PopupMenuItem(value: 6, child: Text('Last 6 Months')),
              const PopupMenuItem(value: 12, child: Text('Last 12 Months')),
              const PopupMenuItem(value: 24, child: Text('Last 24 Months')),
            ],
            child: Chip(
              visualDensity: VisualDensity.compact,
              label: Text('${_selectedMonths}M', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              avatar: const Icon(Icons.calendar_month, size: 15),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (business != null) {
                ref.read(businessJourneyProvider.notifier).loadJourney(business.id, months: _selectedMonths);
              }
            },
          ),
        ],
      ),
      body: business == null
          ? const EmptyState(title: 'No Business Selected', message: 'Please select a business')
          : journeyState.when(
              data: (final state) => _buildJourney(context, state),
              loading: _buildLoadingState,
              error: (final error, final stack) => ErrorBanner(
                message: 'Failed to load journey: $error',
                onRetry: () {
                  ref.read(businessJourneyProvider.notifier).loadJourney(business.id, months: _selectedMonths);
                },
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
        SkeletonLoader(width: double.infinity, height: 250, borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
        const SizedBox(height: AppDimensions.spacingMd),
        SkeletonLoader(width: double.infinity, height: 250, borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
        const SizedBox(height: AppDimensions.spacingMd),
        SkeletonLoader(width: double.infinity, height: 150, borderRadius: BorderRadius.circular(AppDimensions.radiusMd)),
      ],
    );
  }

  Widget _buildJourney(final BuildContext context, final BusinessJourneyState state) {
    if (state.monthlyRevenue.isEmpty && state.monthlyOrders.isEmpty && state.reports.isEmpty) {
      return const EmptyState(
        title: 'No Journey Data',
        message: 'Your business journey will appear here as you accumulate monthly data',
        icon: Icons.timeline,
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final business = ref.read(selectedBusinessProvider);
        if (business != null) {
          await ref.read(businessJourneyProvider.notifier).loadJourney(business.id, months: _selectedMonths);
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Stats
            _buildSummaryStats(context, state),
            
            const SizedBox(height: AppDimensions.spacingLg),
            
            // Journey Milestones (Best Month, Active Months, Reports Published)
            _buildJourneyMilestones(context, state),
            
            const SizedBox(height: AppDimensions.spacingLg),
            
            // Daily Revenue Trend (moved from Home Dashboard)
            if (state.dailyRevenue.isNotEmpty) ...[
              _buildDailyRevenueTrend(context, state),
              const SizedBox(height: AppDimensions.spacingLg),
            ],

            // Month-over-Month Revenue Trend (only when >= 2 months exist)
            if (state.monthlyRevenue.length >= 2) ...[
              _buildRevenueTrend(context, state),
              const SizedBox(height: AppDimensions.spacingLg),
            ],
            
            // Month-over-Month Orders Trend (only when >= 2 months exist)
            if (state.monthlyOrders.length >= 2) ...[
              _buildOrdersTrend(context, state),
              const SizedBox(height: AppDimensions.spacingLg),
            ],
            
            // Average Order Value (AOV) Progression by Month (only when >= 2 months exist)
            if (state.monthlyRevenue.length >= 2 && state.monthlyOrders.length >= 2) ...[
              _buildAovTrend(context, state),
              const SizedBox(height: AppDimensions.spacingLg),
            ],
            
            // Monthly Breakdown Table
            _buildMonthlyBreakdown(context, state),
            
            const SizedBox(height: AppDimensions.spacingLg),
            
            // Reports Timeline
            if (state.reports.isNotEmpty)
              _buildReportsTimeline(context, state),
            
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStats(final BuildContext context, final BusinessJourneyState state) {
    final revenueValues = state.monthlyRevenue.values.toList();
    final ordersValues = state.monthlyOrders.values.toList();

    final totalRevenue = revenueValues.fold(0, (final a, final b) => a + b);
    final totalOrders = ordersValues.fold(0, (final a, final b) => a + b);
    final avgRevenue = revenueValues.isNotEmpty ? totalRevenue / revenueValues.length : 0;
    final avgOrderValue = totalOrders > 0 ? totalRevenue / totalOrders : 0;

    double? growthPercent;
    if (revenueValues.length >= 2) {
      final first = revenueValues.first;
      final last = revenueValues.last;
      if (first > 0) {
        growthPercent = (last - first) / first * 100;
      }
    }

    final kpis = [
      KPICardModel(
        key: 'journey_total_revenue',
        label: 'Total Revenue',
        value: CurrencyFormatter.formatPaise(totalRevenue),
        growthPercent: growthPercent,
        comparisonLabel: growthPercent != null ? 'period growth' : null,
        icon: Icons.currency_rupee_rounded,
        iconColor: AppColors.success,
      ),
      KPICardModel(
        key: 'journey_total_orders',
        label: 'Total Orders',
        value: totalOrders.toString(),
        icon: Icons.shopping_cart_rounded,
        iconColor: AppColors.primaryTeal,
      ),
      KPICardModel(
        key: 'journey_avg_monthly',
        label: 'Avg Monthly',
        value: CurrencyFormatter.formatPaise(avgRevenue.round()),
        icon: Icons.trending_up_rounded,
        iconColor: AppColors.warning,
      ),
      KPICardModel(
        key: 'journey_aov',
        label: 'Avg Order Value',
        value: CurrencyFormatter.formatPaise(avgOrderValue.round()),
        icon: Icons.analytics_rounded,
        iconColor: AppColors.info,
      ),
    ];

    return LayoutBuilder(
      builder: (final ctx, final constraints) {
        final cols = constraints.maxWidth >= AppDimensions.tabletBreakpoint ? 4 : 2;
        return KPICardGrid(kpis: kpis, crossAxisCount: cols);
      },
    );
  }

  Widget _buildJourneyMilestones(final BuildContext context, final BusinessJourneyState state) {
    final theme = Theme.of(context);
    final entries = state.monthlyRevenue.entries.toList()
      ..sort((final a, final b) => b.value.compareTo(a.value));
    final bestMonth = entries.isNotEmpty ? entries.first : null;
    final slowMonth = entries.length >= 2 ? entries.last : null;

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Journey Milestones',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            'Long-term performance across ${state.monthlyRevenue.length} active ${state.monthlyRevenue.length == 1 ? 'month' : 'months'} • ${state.reports.length} published ${state.reports.length == 1 ? 'report' : 'reports'}',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (bestMonth != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                VyaparStatusBadge(
                  label: 'Best Month: ${bestMonth.key} (${CurrencyFormatter.formatPaise(bestMonth.value, showDecimals: false)})',
                  color: AppColors.success,
                  icon: Icons.emoji_events_rounded,
                ),
                if (slowMonth != null)
                  VyaparStatusBadge(
                    label: 'Slowest Month: ${slowMonth.key} (${CurrencyFormatter.formatPaise(slowMonth.value, showDecimals: false)})',
                    color: AppColors.warning,
                  ),
              ],
            ),
          ],
          if (state.monthlyRevenue.length < 2) ...[
            const SizedBox(height: 10),
            Text(
              'Month-over-month comparison graphs will appear automatically once 2 or more months of data are recorded.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDailyRevenueTrend(final BuildContext context, final BusinessJourneyState state) {
    final theme = Theme.of(context);
    final sortedKeys = state.dailyRevenue.keys.toList()..sort();
    final recentKeys = sortedKeys.length > 30 ? sortedKeys.sublist(sortedKeys.length - 30) : sortedKeys;
    final trendData = <String, int>{
      for (final k in recentKeys)
        (k.length >= 10 ? '${k.substring(8, 10)}/${k.substring(5, 7)}' : k): state.dailyRevenue[k] ?? 0,
    };
    final totalPaise = trendData.values.fold<int>(0, (final s, final v) => s + v);

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Revenue Trend (Recent Days)',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              VyaparStatusBadge(
                label: CurrencyFormatter.formatPaiseCompact(totalPaise),
                color: AppColors.primaryTeal,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (trendData.length >= 2)
            LineChartWidget(
              data: trendData,
              title: '',
              height: 220,
              gradientStartColor: AppColors.primaryTeal,
              gradientEndColor: AppColors.primaryTeal.withValues(alpha: 0.0),
            )
          else
            BarChartWidget(
              data: trendData,
              title: '',
              height: 200,
              barColor: AppColors.primaryTeal,
            ),
        ],
      ),
    );
  }

  Widget _buildRevenueTrend(final BuildContext context, final BusinessJourneyState state) {
    final theme = Theme.of(context);
    final totalPaise = state.monthlyRevenue.values.fold(0, (final a, final b) => a + b);

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Monthly Revenue Growth',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                'Total: ${CurrencyFormatter.formatPaiseCompact(totalPaise)}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.primaryTealLight,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          LineChartWidget(
            data: _sortedShortMonthMap(state.monthlyRevenue),
            title: '',
            height: 220,
            gradientStartColor: AppColors.primaryTeal,
            gradientEndColor: AppColors.primaryTeal.withValues(alpha: 0.0),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersTrend(final BuildContext context, final BusinessJourneyState state) {
    final theme = Theme.of(context);
    final totalOrders = state.monthlyOrders.values.fold(0, (final a, final b) => a + b);

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Monthly Orders Volume',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                'Total: $totalOrders',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          BarChartWidget(
            data: _sortedShortMonthMap(state.monthlyOrders),
            title: '',
            height: 210,
            isCurrency: false,
            barColor: AppColors.accentIndigo,
          ),
        ],
      ),
    );
  }

  Widget _buildAovTrend(final BuildContext context, final BusinessJourneyState state) {
    final theme = Theme.of(context);
    final allMonths = _sortedMonthKeys({...state.monthlyRevenue.keys, ...state.monthlyOrders.keys});
    final aovData = <String, int>{};

    for (final month in allMonths) {
      final rev = state.monthlyRevenue[month] ?? 0;
      final ord = state.monthlyOrders[month] ?? 0;
      aovData[_shortMonthLabel(month)] = ord > 0 ? (rev / ord).round() : 0;
    }

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Average Order Value (AOV) Trend',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            'Track whether customer spend per order is growing month over month',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          BarChartWidget(
            data: aovData,
            title: '',
            height: 210,
            barColor: AppColors.warning,
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyBreakdown(final BuildContext context, final BusinessJourneyState state) {
    final theme = Theme.of(context);

    final allMonths = _sortedMonthKeys({...state.monthlyRevenue.keys, ...state.monthlyOrders.keys});

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Monthly Breakdown', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppDimensions.spacingMd),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 16,
                horizontalMargin: 10,
                headingRowColor: WidgetStateProperty.all(theme.colorScheme.surfaceContainerHighest),
                columns: const [
                  DataColumn(label: Text('Month')),
                  DataColumn(label: Text('Revenue'), numeric: true),
                  DataColumn(label: Text('Orders'), numeric: true),
                  DataColumn(label: Text('Avg'), numeric: true),
                  DataColumn(label: Text('MoM'), numeric: true),
                ],
                rows: allMonths.asMap().entries.map((final entry) {
                  final idx = entry.key;
                  final month = entry.value;
                  final revenue = state.monthlyRevenue[month] ?? 0;
                  final orders = state.monthlyOrders[month] ?? 0;
                  final avgOrder = orders > 0 ? revenue / orders : 0;
                  
                  // Calculate MoM growth against true preceding chronological month
                  String growth = '—';
                  if (idx > 0) {
                    final prevMonth = allMonths[idx - 1];
                    final prevRevenue = state.monthlyRevenue[prevMonth] ?? 0;
                    if (prevRevenue > 0) {
                      final g = (revenue - prevRevenue) / prevRevenue * 100;
                      growth = '${g >= 0 ? '+' : ''}${g.toStringAsFixed(1)}%';
                    }
                  }
                  
                  return DataRow(
                    cells: [
                      DataCell(Text(_shortMonthLabel(month), style: const TextStyle(fontWeight: FontWeight.w600))),
                      DataCell(Text(CurrencyFormatter.formatPaise(revenue, showDecimals: false), style: const TextStyle(fontWeight: FontWeight.w600))),
                      DataCell(Text(orders.toString())),
                      DataCell(Text(CurrencyFormatter.formatPaise(avgOrder.round(), showDecimals: false))),
                      DataCell(Text(
                        growth,
                        style: TextStyle(
                          color: growth.startsWith('+') ? AppColors.success : (growth.startsWith('-') ? AppColors.danger : theme.colorScheme.onSurfaceVariant),
                          fontWeight: FontWeight.w600,
                        ),
                      )),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportsTimeline(final BuildContext context, final BusinessJourneyState state) {
    final theme = Theme.of(context);
    final reports = state.reports;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Reports Timeline', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                Text('${reports.length} reports', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reports.length,
              separatorBuilder: (final _, final __) => const SizedBox(height: AppDimensions.spacingSm),
              itemBuilder: (final context, final index) {
                final report = reports[index];
                return _ReportTimelineTile(report: report);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _ReportTimelineTile({required final ReportModel report}) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: () => context.go('/shopkeeper/reports/${report.id}'),
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues( alpha: 0.5),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getStatusColor(report.status).withValues( alpha: 0.1),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              ),
              child: Center(
                child: Icon(
                  _getReportTypeIcon(report.reportType),
                  color: _getStatusColor(report.status),
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.reportName,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    report.periodLabel,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildStatusChip(report.status),
                if (report.publishedAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(report.publishedAt!),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(final String status) {
    Color color;
    switch (status) {
      case 'published': color = AppColors.success;
      case 'draft': color = AppColors.warning;
      case 'archived': color = AppColors.textTertiaryLight;
      default: color = AppColors.primaryTeal;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues( alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      ),
      child: Text(
        status.capitalize,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Color _getStatusColor(final String status) {
    switch (status) {
      case 'published': return AppColors.success;
      case 'draft': return AppColors.warning;
      case 'archived': return AppColors.textTertiaryLight;
      default: return AppColors.primaryTeal;
    }
  }

  IconData _getReportTypeIcon(final String type) {
    switch (type) {
      case 'daily': return Icons.calendar_view_day;
      case 'weekly': return Icons.calendar_view_week;
      case 'monthly': return Icons.calendar_month;
      case 'quarterly': return Icons.event;
      case 'custom': return Icons.description;
      case 'special': return Icons.star;
      default: return Icons.description;
    }
  }

  String _formatDate(final DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}