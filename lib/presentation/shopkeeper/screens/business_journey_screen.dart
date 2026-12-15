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
import '../../../../presentation/shared/widgets/loading_states.dart';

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
              label: Text('$_selectedMonths Months'),
              avatar: const Icon(Icons.calendar_month, size: 16),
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
            
            // Revenue Trend
            if (state.monthlyRevenue.isNotEmpty)
              _buildRevenueTrend(context, state),
            
            const SizedBox(height: AppDimensions.spacingLg),
            
            // Orders Trend
            if (state.monthlyOrders.isNotEmpty)
              _buildOrdersTrend(context, state),
            
            const SizedBox(height: AppDimensions.spacingLg),
            
            // Revenue vs Orders Comparison
            if (state.monthlyRevenue.isNotEmpty && state.monthlyOrders.isNotEmpty)
              _buildRevenueVsOrders(context, state),
            
            const SizedBox(height: AppDimensions.spacingLg),
            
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

    // Calculate growth
    String? growthText;
    Color? growthColor;
    if (revenueValues.length >= 2) {
      final first = revenueValues.first;
      final last = revenueValues.last;
      if (first > 0) {
        final growth = (last - first) / first * 100;
        growthText = '${growth >= 0 ? '+' : ''}${growth.toStringAsFixed(1)}%';
        growthColor = growth >= 0 ? AppColors.success : AppColors.danger;
      }
    }

    return Row(
      children: [
        Expanded(
          child: _JourneyStatCard(
            label: 'Total Revenue',
            value: CurrencyFormatter.formatPaise(totalRevenue),
            icon: Icons.currency_rupee,
            color: AppColors.success,
            trend: growthText,
            trendColor: growthColor,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingMd),
        Expanded(
          child: _JourneyStatCard(
            label: 'Total Orders',
            value: totalOrders.toString(),
            icon: Icons.shopping_cart,
            color: AppColors.primaryTeal,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingMd),
        Expanded(
          child: _JourneyStatCard(
            label: 'Avg Monthly Revenue',
            value: CurrencyFormatter.formatPaise(avgRevenue.round()),
            icon: Icons.trending_up,
            color: AppColors.warning,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingMd),
        Expanded(
          child: _JourneyStatCard(
            label: 'Avg Order Value',
            value: CurrencyFormatter.formatPaise(avgOrderValue.round()),
            icon: Icons.analytics,
            color: AppColors.info,
          ),
        ),
      ],
    );
  }

  Widget _buildRevenueTrend(final BuildContext context, final BusinessJourneyState state) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Revenue Trend', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                Text(
                  'Total: ${CurrencyFormatter.formatPaise(state.monthlyRevenue.values.fold(0, (final a, final b) => a + b))}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            LineChartWidget(
              data: state.monthlyRevenue,
              title: '',
              height: 250,
              gradientStartColor: AppColors.primaryTeal,
              gradientEndColor: AppColors.primaryTeal.withValues( alpha: 0.0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersTrend(final BuildContext context, final BusinessJourneyState state) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Orders Trend', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                Text(
                  'Total: ${state.monthlyOrders.values.fold(0, (final a, final b) => a + b)}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            BarChartWidget(
              data: state.monthlyOrders,
              title: '',
              height: 200,
              horizontal: true,
              barColor: AppColors.primaryTeal,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueVsOrders(final BuildContext context, final BusinessJourneyState state) {
    final theme = Theme.of(context);

    // Align keys
    final allMonths = <String>{...state.monthlyRevenue.keys, ...state.monthlyOrders.keys}.toList();
    allMonths.sort();

    final revenueData = <String, int>{};
    final ordersData = <String, int>{};

    for (final month in allMonths) {
      revenueData[month] = state.monthlyRevenue[month] ?? 0;
      ordersData[month] = state.monthlyOrders[month] ?? 0;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Revenue vs Orders', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppDimensions.spacingMd),
            ComparisonBarChart(
              currentData: revenueData,
              previousData: ordersData,
              title: '',
              previousColor: AppColors.warning,
              height: 250,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyBreakdown(final BuildContext context, final BusinessJourneyState state) {
    final theme = Theme.of(context);

    final allMonths = <String>{...state.monthlyRevenue.keys, ...state.monthlyOrders.keys}.toList();
    allMonths.sort();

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
                columnSpacing: 24,
                headingRowColor: WidgetStateProperty.all(theme.colorScheme.surfaceContainerHighest),
                columns: const [
                  DataColumn(label: Text('Month')),
                  DataColumn(label: Text('Revenue'), numeric: true),
                  DataColumn(label: Text('Orders'), numeric: true),
                  DataColumn(label: Text('Avg Order'), numeric: true),
                  DataColumn(label: Text('MoM Growth'), numeric: true),
                ],
                rows: allMonths.reversed.map((final month) {
                  final revenue = state.monthlyRevenue[month] ?? 0;
                  final orders = state.monthlyOrders[month] ?? 0;
                  final avgOrder = orders > 0 ? revenue / orders : 0;
                  
                  // Calculate MoM growth
                  String growth = 'N/A';
                  if (allMonths.indexOf(month) > 0) {
                    final prevMonth = allMonths[allMonths.indexOf(month) - 1];
                    final prevRevenue = state.monthlyRevenue[prevMonth] ?? 0;
                    if (prevRevenue > 0) {
                      final g = (revenue - prevRevenue) / prevRevenue * 100;
                      growth = '${g >= 0 ? '+' : ''}${g.toStringAsFixed(1)}%';
                    }
                  }
                  
                  return DataRow(
                    cells: [
                      DataCell(Text(month)),
                      DataCell(Text(CurrencyFormatter.formatPaise(revenue), style: const TextStyle(fontWeight: FontWeight.w600))),
                      DataCell(Text(orders.toString())),
                      DataCell(Text(CurrencyFormatter.formatPaise(avgOrder.round()))),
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

class _JourneyStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? trend;
  final Color? trendColor;

  const _JourneyStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.trend,
    this.trendColor,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: color.withValues( alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: color.withValues( alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: color)),
          Text(label, style: theme.textTheme.labelSmall?.copyWith(color: color)),
          if (trend != null) ...[
            const SizedBox(height: 4),
            Text(trend!, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: trendColor ?? color)),
          ],
        ],
      ),
    );
  }
}