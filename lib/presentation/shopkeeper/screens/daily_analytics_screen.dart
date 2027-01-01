import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/analytics_model.dart';
import '../../../../data/models/transaction_model.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/providers/shopkeeper_providers.dart';
import '../../../../presentation/shared/widgets/chart_widgets.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/kpi_card.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';
import '../../../../presentation/shared/widgets/vyapar_components.dart';

class DailyAnalyticsScreen extends ConsumerStatefulWidget {
  final DateTime? initialDate;

  const DailyAnalyticsScreen({super.key, this.initialDate});

  @override
  ConsumerState<DailyAnalyticsScreen> createState() => _DailyAnalyticsScreenState();
}

class _DailyAnalyticsScreenState extends ConsumerState<DailyAnalyticsScreen> {
  late DateTime _selectedDate;
  bool _showComparison = false;
  DateTime? _comparisonDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((final _) => _initDailyAnalytics());
  }

  @override
  void didUpdateWidget(covariant final DailyAnalyticsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDate != null && widget.initialDate != oldWidget.initialDate) {
      _selectedDate = widget.initialDate!;
      _initDailyAnalytics();
    }
  }

  Future<void> _initDailyAnalytics() async {
    var business = ref.read(selectedBusinessProvider);
    if (business == null) {
      final res = await ref.read(businessRepositoryProvider).getCurrentUserBusiness();
      res.fold((final _) {}, (final b) {
        business = b;
        ref.read(selectedBusinessProvider.notifier).state = b;
      });
    }
    if (business != null && mounted) {
      await ref.read(dailyAnalyticsProvider.notifier).loadDailyAnalytics(
        businessId: business!.id,
        date: _selectedDate,
      );
    }
  }

  @override
  Widget build(final BuildContext context) {
    final business = ref.watch(selectedBusinessProvider);
    final analyticsState = ref.watch(dailyAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Analytics'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/shopkeeper/home'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.table_chart_outlined),
            onPressed: () => context.go('/shopkeeper/data-sheet'),
            tooltip: 'Open Business Data Sheet',
          ),
          IconButton(
            icon: const Icon(Icons.compare_arrows),
            onPressed: _showComparisonDialog,
            tooltip: 'Compare with another day',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (business != null) {
                ref.read(dailyAnalyticsProvider.notifier).loadDailyAnalytics(
                  businessId: business.id,
                  date: _selectedDate,
                );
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
                onRetry: () => ref.read(dailyAnalyticsProvider.notifier).loadDailyAnalytics(
                  businessId: business.id,
                  date: _selectedDate,
                ),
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
        SkeletonLoader(width: double.infinity, height: 200, borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
        const SizedBox(height: AppDimensions.spacingMd),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: MediaQuery.sizeOf(context).width < 450 ? 1.25 : 1.6,
          crossAxisSpacing: AppDimensions.spacingMd,
          mainAxisSpacing: AppDimensions.spacingMd,
          children: List.generate(4, (final _) => const SkeletonLoader(width: double.infinity, height: 120)),
        ),
      ],
    );
  }

  Widget _buildAnalytics(final BuildContext context, final DailyAnalyticsState state) {
    if (state.dailySummary == null && state.isLoading) {
      return _buildLoadingState();
    }

    final summary = state.dailySummary;

    return RefreshIndicator(
      onRefresh: () async {
        final business = ref.read(selectedBusinessProvider);
        if (business != null) {
          await ref.read(dailyAnalyticsProvider.notifier).loadDailyAnalytics(
            businessId: business.id,
            date: _selectedDate,
          );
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
                // Date Selector
                _buildDateSelector(context),

                const SizedBox(height: AppDimensions.spacingMd),

                // Summary Cards
                if (summary != null) _buildSummaryCards(context, summary),

                const SizedBox(height: AppDimensions.spacingMd),

                // Comparison Banner
                if (_showComparison && _comparisonDate != null) ...[
                  _buildComparisonBanner(state),
                  const SizedBox(height: AppDimensions.spacingMd),
                ],

                // Day-End Bill Reconciliation + Payment Split (unique to Daily Analysis)
                if (summary != null &&
                    (summary.totalSalesPaise > 0 || state.paymentMethods.isNotEmpty)) ...[
                  _buildDayReconciliationCard(context, summary, state.paymentMethods),
                  const SizedBox(height: AppDimensions.spacingMd),
                ],

                // Top Items / Services Sold Today
                if (state.transactions.isNotEmpty) ...[
                  _buildTopItemsToday(context, state.transactions),
                  const SizedBox(height: AppDimensions.spacingMd),
                ],

                // Hourly Rush Analysis (only when hourly data has non-zero activity)
                if (state.hourlySales.values.any((final v) => v > 0)) ...[
                  _buildHourlyChart(context, state.hourlySales),
                  const SizedBox(height: AppDimensions.spacingMd),
                ],

                // Transactions List
                if (state.transactions.isNotEmpty)
                  _buildTransactionsList(context, state.transactions)
                else if (summary == null || summary.totalOrders == 0)
                  const EmptyState(
                    icon: Icons.event_busy_rounded,
                    title: 'No Sales Recorded for This Day',
                    message: 'Try picking another date or Yesterday above to inspect that day’s bills, peak hours, and top items.',
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector(final BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final selectedDay = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);

    void selectDay(final DateTime day) {
      setState(() => _selectedDate = day);
      final business = ref.read(selectedBusinessProvider);
      if (business != null) {
        ref.read(dailyAnalyticsProvider.notifier).loadDailyAnalytics(
              businessId: business.id,
              date: day,
            );
      }
    }

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selected Date',
                      style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    Text(
                      '${_selectedDate.day} ${_monthName(_selectedDate.month)} ${_selectedDate.year}',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.edit_calendar_rounded, size: 16),
                label: const Text('Pick Date'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                label: const Text('Today'),
                selected: selectedDay == today,
                onSelected: (_) => selectDay(today),
              ),
              ChoiceChip(
                label: const Text('Yesterday'),
                selected: selectedDay == yesterday,
                onSelected: (_) => selectDay(yesterday),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(final BuildContext context, final DailySummaryModel summary) {
    final cards = [
      KPICardModel(
        key: 'daily_revenue',
        label: 'Net Revenue',
        value: summary.formattedNetSales,
        comparisonValue: summary.averageOrderValuePaise > 0 ? summary.formattedAverageOrder : null,
        comparisonLabel: 'avg order value',
        icon: Icons.currency_rupee,
        iconColor: AppColors.success,
      ),
      KPICardModel(
        key: 'daily_orders',
        label: 'Orders',
        value: summary.totalOrders.toString(),
        icon: Icons.shopping_cart,
        iconColor: AppColors.primaryTeal,
      ),
      KPICardModel(
        key: 'avg_order',
        label: 'Avg Order',
        value: summary.formattedAverageOrder,
        icon: Icons.analytics,
        iconColor: AppColors.warning,
      ),
      KPICardModel(
        key: 'daily_customers',
        label: 'Customers',
        value: summary.totalCustomers?.toString() ?? 'N/A',
        icon: Icons.people,
        iconColor: AppColors.info,
      ),
    ];

    return KPICardGrid(kpis: cards);
  }

  Widget _buildComparisonBanner(final DailyAnalyticsState dailyState) {
    final theme = Theme.of(context);
    final comparison = dailyState.comparisonAnalytics;
    final currentPaise =
        dailyState.currentAnalytics?.netSalesPaise ?? dailyState.dailySummary?.netSalesPaise ?? 0;
    final currentOrders =
        dailyState.currentAnalytics?.totalOrders ?? dailyState.dailySummary?.totalOrders ?? 0;

    String? deltaText;
    if (comparison != null) {
      final diffPaise = currentPaise - comparison.netSalesPaise;
      final diffOrders = currentOrders - comparison.totalOrders;
      final revSign = diffPaise >= 0 ? '+' : '-';
      final ordSign = diffOrders >= 0 ? '+' : '';
      final pctText = comparison.netSalesPaise > 0
          ? ' (${diffPaise >= 0 ? '+' : ''}${((diffPaise / comparison.netSalesPaise) * 100).toStringAsFixed(1)}%)'
          : '';
      deltaText =
          'Diff: $revSign${CurrencyFormatter.formatPaise(diffPaise.abs())}$pctText • Orders: $ordSign$diffOrders';
    }

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Row(
        children: [
          Icon(Icons.compare, color: theme.colorScheme.onPrimaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Comparing ${_formatDate(_selectedDate)} vs ${_formatDate(_comparisonDate!)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                if (dailyState.isLoadingComparison)
                  Row(
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Loading comparison...',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  )
                else if (comparison != null) ...[
                  Text(
                    '${_formatDate(_comparisonDate!)}: ${CurrencyFormatter.formatPaise(comparison.netSalesPaise)} • ${comparison.totalOrders} orders',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  if (deltaText != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      deltaText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ] else
                  Text(
                    'No comparison data available for this date.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _showComparison = false;
                _comparisonDate = null;
              });
              ref.read(dailyAnalyticsProvider.notifier).clearComparison();
            },
            child: Text('Clear', style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
          ),
        ],
      ),
    );
  }

  Widget _buildDayReconciliationCard(
    final BuildContext context,
    final DailySummaryModel summary,
    final Map<String, int> paymentMethods,
  ) {
    final theme = Theme.of(context);
    final paymentEntries = paymentMethods.entries.where((final e) => e.value > 0).toList()
      ..sort((final a, final b) => b.value.compareTo(a.value));

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Day-End Bill Reconciliation',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _reconcileTile(context, 'Gross Sales', CurrencyFormatter.formatPaise(summary.totalSalesPaise, showDecimals: false)),
              _reconcileTile(context, 'Discounts', '-${CurrencyFormatter.formatPaise(summary.totalDiscountsPaise, showDecimals: false)}', color: AppColors.warning),
              _reconcileTile(context, 'Refunds', '-${CurrencyFormatter.formatPaise(summary.totalRefundsPaise, showDecimals: false)}', color: AppColors.danger),
              _reconcileTile(context, 'Net Sales', CurrencyFormatter.formatPaise(summary.netSalesPaise, showDecimals: false), color: AppColors.success),
            ],
          ),
          if (paymentEntries.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: paymentEntries
                  .map(
                    (final e) => VyaparStatusBadge(
                      label: '${e.key.toUpperCase()}: ${CurrencyFormatter.formatPaise(e.value, showDecimals: false)}',
                      color: AppColors.primaryTeal,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _reconcileTile(
    final BuildContext context,
    final String label,
    final String value, {
    final Color? color,
  }) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 10.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTextStyles.labelLarge.copyWith(
              color: color ?? theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
              fontFeatures: AppTextStyles.tabularFeatures,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTopItemsToday(final BuildContext context, final List<TransactionModel> transactions) {
    final theme = Theme.of(context);
    final qtyMap = <String, int>{};
    final revMap = <String, int>{};

    for (final txn in transactions) {
      for (final item in txn.items ?? const <TransactionItemModel>[]) {
        final name = item.productName.trim().isEmpty ? 'Item' : item.productName.trim();
        qtyMap[name] = (qtyMap[name] ?? 0) + item.quantity;
        revMap[name] = (revMap[name] ?? 0) + item.computedLineTotalPaise;
      }
    }

    if (revMap.isEmpty) return const SizedBox.shrink();

    final ranked = revMap.entries.toList()..sort((final a, final b) => b.value.compareTo(a.value));
    final top = ranked.take(5).toList();
    final maxRev = top.first.value > 0 ? top.first.value : 1;

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Items Sold Today',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            'Best-selling items & services on ${_formatDate(_selectedDate)}',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < top.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${i + 1}. ${top[i].key}',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${qtyMap[top[i].key] ?? 0} sold • ${CurrencyFormatter.formatPaise(top[i].value, showDecimals: false)}',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.primaryTealLight,
                    fontWeight: FontWeight.w700,
                    fontFeatures: AppTextStyles.tabularFeatures,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              child: LinearProgressIndicator(
                value: (top[i].value / maxRev).clamp(0.05, 1.0),
                minHeight: 6,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: i == 0 ? AppColors.primaryTeal : AppColors.accentIndigo,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHourlyChart(final BuildContext context, final Map<String, int> hourlySales) {
    final theme = Theme.of(context);
    final activeHours = hourlySales.entries.where((final e) => e.value > 0).toList()
      ..sort((final a, final b) => b.value.compareTo(a.value));
    final peakHour = activeHours.isNotEmpty ? activeHours.first : null;

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hourly Rush Analysis',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'See which hours brought peak sales',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (peakHour != null)
                VyaparStatusBadge(
                  label: 'Peak: ${peakHour.key} (${CurrencyFormatter.formatPaise(peakHour.value, showDecimals: false)})',
                  color: AppColors.success,
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          BarChartWidget(
            data: hourlySales,
            title: '',
            height: 200,
            barColor: AppColors.primaryTeal,
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsList(final BuildContext context, final List<TransactionModel> transactions) {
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
                Text('Transactions', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                Text('${transactions.length} items', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: transactions.length > 20 ? 20 : transactions.length,
              separatorBuilder: (final _, final __) => const SizedBox(height: 8),
              itemBuilder: (final context, final index) {
                final txn = transactions[index];
                return _TransactionTile(txn);
              },
            ),
            if (transactions.length > 20)
              Padding(
                padding: const EdgeInsets.only(top: AppDimensions.spacingMd),
                child: Center(
                  child: Text(
                    'Showing 20 of ${transactions.length} transactions',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _TransactionTile(final TransactionModel transaction) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingSm),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues( alpha: 0.5),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            ),
            child: Icon(Icons.receipt, color: theme.colorScheme.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.transactionReference,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (transaction.items != null && transaction.items!.isNotEmpty)
                  Text(
                    '${transaction.items!.length} items • ${transaction.totalQuantity} units',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                transaction.formattedNetAmount,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
              Text(
                transaction.paymentMethod ?? 'N/A',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      final business = ref.read(selectedBusinessProvider);
      if (business != null) {
        await ref.read(dailyAnalyticsProvider.notifier).loadDailyAnalytics(
          businessId: business.id,
          date: picked,
        );
      }
    }
  }

  DateTime _previousMonthDate(final DateTime date) {
    final prevMonth = date.month == 1 ? 12 : date.month - 1;
    final prevYear = date.month == 1 ? date.year - 1 : date.year;
    final lastDayOfPrevMonth = DateTime(prevYear, prevMonth + 1, 0).day;
    final clampedDay = date.day > lastDayOfPrevMonth ? lastDayOfPrevMonth : date.day;
    return DateTime(prevYear, prevMonth, clampedDay);
  }

  Future<void> _showComparisonDialog() async {
    final yesterday = _selectedDate.subtract(const Duration(days: 1));
    final lastWeek = _selectedDate.subtract(const Duration(days: 7));
    final lastMonth = _previousMonthDate(_selectedDate);
    final now = DateTime.now();
    final initialCustom = (_comparisonDate ?? lastWeek).isAfter(now) ? now : (_comparisonDate ?? lastWeek);
    var openCustomPicker = false;

    final pickedDate = await showDialog<DateTime>(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        title: const Text('Compare with Another Day'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Yesterday'),
              trailing: Text(_formatDate(yesterday)),
              onTap: () => Navigator.pop(dialogContext, yesterday),
            ),
            ListTile(
              title: const Text('Same Day Last Week'),
              trailing: Text(_formatDate(lastWeek)),
              onTap: () => Navigator.pop(dialogContext, lastWeek),
            ),
            ListTile(
              title: const Text('Same Day Last Month'),
              trailing: Text(_formatDate(lastMonth)),
              onTap: () => Navigator.pop(dialogContext, lastMonth),
            ),
            ListTile(
              title: const Text('Custom Date'),
              trailing: const Icon(Icons.calendar_today),
              onTap: () {
                openCustomPicker = true;
                Navigator.pop(dialogContext);
              },
            ),
          ],
        ),
      ),
    );

    if (!mounted) return;

    if (pickedDate != null) {
      await _loadComparison(pickedDate);
    } else if (openCustomPicker) {
      final customDate = await showDatePicker(
        context: context,
        initialDate: initialCustom,
        firstDate: DateTime(2020),
        lastDate: now,
      );
      if (customDate != null && mounted) {
        await _loadComparison(customDate);
      }
    }
  }

  Future<void> _loadComparison(final DateTime date) async {
    final business = ref.read(selectedBusinessProvider);
    if (business == null) return;

    setState(() {
      _showComparison = true;
      _comparisonDate = date;
    });

    await ref.read(dailyAnalyticsProvider.notifier).loadComparison(
      businessId: business.id,
      currentDate: _selectedDate,
      comparisonDate: date,
    );
  }

  String _monthName(final int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  String _formatDate(final DateTime date) {
    return '${date.day} ${_monthName(date.month)} ${date.year}';
  }
}