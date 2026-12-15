import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/analytics_model.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/vyapar_components.dart';

enum TargetMetric {
  netSales('net_sales', 'Net Sales (₹)', true),
  grossRevenue('gross_revenue', 'Gross Revenue (₹)', true),
  orders('orders', 'Daily Orders', false),
  avgOrderValue('aov', 'Avg Order Value (₹)', true),
  customers('customers', 'Daily Customers', false);

  final String key;
  final String label;
  final bool isCurrency;
  const TargetMetric(this.key, this.label, this.isCurrency);
}

class TargetTrackerScreen extends ConsumerStatefulWidget {
  const TargetTrackerScreen({super.key});

  @override
  ConsumerState<TargetTrackerScreen> createState() => _TargetTrackerScreenState();
}

class _TargetTrackerScreenState extends ConsumerState<TargetTrackerScreen> {
  TargetMetric _selectedMetric = TargetMetric.netSales;
  String _historyFilter = 'all'; // 'all', 'achieved', 'missed'
  final Map<TargetMetric, double> _targets = {};
  List<DailySummaryModel> _summaries = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) => _loadData());
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    var business = ref.read(selectedBusinessProvider);
    if (business == null) {
      final bRes = await ref.read(businessRepositoryProvider).getCurrentUserBusiness();
      bRes.fold((final _) {}, (final b) {
        business = b;
        ref.read(selectedBusinessProvider.notifier).state = b;
      });
    }

    if (business == null) {
      if (mounted) {
        setState(() {
          _error = 'No business linked to your account.';
          _isLoading = false;
        });
      }
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    for (final metric in TargetMetric.values) {
      final saved = prefs.getDouble('target_${business!.id}_${metric.key}');
      if (saved != null && saved > 0) {
        _targets[metric] = saved;
      }
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final res = await ref.read(transactionRepositoryProvider).getDailySummaries(
          businessId: business!.id,
          startDate: today.subtract(const Duration(days: 365)),
          endDate: today,
        );

    if (!mounted) return;
    res.fold(
      (final f) => setState(() {
        _error = f.message;
        _isLoading = false;
      }),
      (final list) {
        final sorted = List<DailySummaryModel>.from(list)
          ..sort((final a, final b) => a.summaryDate.compareTo(b.summaryDate));
        setState(() {
          _summaries = sorted;
          _isLoading = false;
        });
      },
    );
  }

  double _actualValue(final DailySummaryModel day, final TargetMetric metric) {
    switch (metric) {
      case TargetMetric.netSales:
        return day.netSalesPaise / 100.0;
      case TargetMetric.grossRevenue:
        return day.totalSalesPaise / 100.0;
      case TargetMetric.orders:
        return day.totalOrders.toDouble();
      case TargetMetric.avgOrderValue:
        return day.averageOrderValuePaise / 100.0;
      case TargetMetric.customers:
        return (day.totalCustomers ?? 0).toDouble();
    }
  }

  String _formatMetricValue(final double value, final TargetMetric metric) {
    if (metric.isCurrency) {
      return CurrencyFormatter.formatPaise((value * 100).round());
    }
    return value.round().toString();
  }

  Future<void> _showSetTargetDialog() async {
    final business = ref.read(selectedBusinessProvider);
    if (business == null) return;

    final current = _targets[_selectedMetric];
    final controller = TextEditingController(
      text: current != null ? current.toStringAsFixed(0) : '',
    );
    String? err;

    await showDialog<void>(
      context: context,
      builder: (final dialogCtx) => StatefulBuilder(
        builder: (final ctx, final setDialogState) => AlertDialog(
          title: Text('Set Target: ${_selectedMetric.label}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: _selectedMetric.isCurrency ? 'Daily Target (₹)' : 'Daily Target Count',
                  hintText: _selectedMetric.isCurrency ? 'e.g., 15000' : 'e.g., 50',
                ),
              ),
              if (err != null) ...[
                const SizedBox(height: 8),
                Text(err!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final val = double.tryParse(controller.text.trim());
                if (val == null || val <= 0) {
                  setDialogState(() => err = 'Enter a valid target greater than 0.');
                  return;
                }
                final prefs = await SharedPreferences.getInstance();
                await prefs.setDouble('target_${business.id}_${_selectedMetric.key}', val);
                if (mounted) {
                  setState(() => _targets[_selectedMetric] = val);
                }
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              },
              child: const Text('Save Target'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDayDetailSheet(final DailySummaryModel day, final double actual, final double? target) {
    final achieved = target != null && actual >= target;
    final diff = target != null ? actual - target : 0.0;
    final pct = (target != null && target > 0) ? (actual / target * 100) : 0.0;

    showModalBottomSheet<void>(
      context: context,
      builder: (final ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Day Detail • ${day.summaryDate.toIso8601String().split('T').first}',
                      style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (target != null) ...[
                    const SizedBox(width: 8),
                    VyaparStatusBadge(
                      label: achieved ? 'Achieved' : 'Missed',
                      color: achieved ? AppColors.success : AppColors.danger,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              _detailRow('Selected Metric', _selectedMetric.label),
              _detailRow('Actual Achieved', _formatMetricValue(actual, _selectedMetric)),
              if (target != null) ...[
                _detailRow('Daily Target', _formatMetricValue(target, _selectedMetric)),
                _detailRow(
                  achieved ? 'Surplus' : 'Shortfall',
                  '${diff >= 0 ? '+' : '-'}${_formatMetricValue(diff.abs(), _selectedMetric)} (${pct.toStringAsFixed(1)}%)',
                  valueColor: achieved ? AppColors.success : AppColors.danger,
                ),
              ],
              const Divider(height: 24),
              _detailRow('Gross Sales', day.formattedTotalSales),
              _detailRow('Net Sales', day.formattedNetSales),
              _detailRow('Total Orders', day.totalOrders.toString()),
              _detailRow('Avg Order Value', day.formattedAverageOrder),
              if (day.totalCustomers != null) _detailRow('Customers', day.totalCustomers.toString()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(final String label, final String value, {final Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.w600, color: valueColor),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final target = _targets[_selectedMetric];
    final achievedCount = target == null
        ? 0
        : _summaries.where((final d) => _actualValue(d, _selectedMetric) >= target).length;
    final missedCount = target == null ? 0 : (_summaries.length - achievedCount);
    final rate = (_summaries.isNotEmpty && target != null)
        ? (achievedCount / _summaries.length * 100)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Target & Goal Tracker'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/shopkeeper/home'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErrorBanner(message: _error!, onRetry: _loadData)
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppDimensions.spacingMd),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppDimensions.maxContentWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Step 1: Select what to target
                          VyaparSurface(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const VyaparSectionHeader(
                                  kicker: 'Step 1 • Choose Metric',
                                  title: 'What Do You Want to Target?',
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: TargetMetric.values.map((final metric) {
                                    final selected = _selectedMetric == metric;
                                    final hasTarget = _targets.containsKey(metric);
                                    return ChoiceChip(
                                      label: Text(
                                        hasTarget ? '${metric.label} ✓' : metric.label,
                                      ),
                                      selected: selected,
                                      onSelected: (final _) => setState(() => _selectedMetric = metric),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        target != null
                                            ? 'Current Target: ${_formatMetricValue(target, _selectedMetric)} / day'
                                            : 'No target set yet for ${_selectedMetric.label}',
                                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    FilledButton.icon(
                                      onPressed: _showSetTargetDialog,
                                      icon: Icon(target != null ? Icons.edit : Icons.add_task),
                                      label: Text(target != null ? 'Edit Target' : 'Set Target'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spacingMd),

                          // Summary Row
                          if (target != null && _summaries.isNotEmpty) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: VyaparSurface(
                                    child: Column(
                                      children: [
                                        Text('$achievedCount', style: theme.textTheme.headlineMedium?.copyWith(color: AppColors.success, fontWeight: FontWeight.bold)),
                                        const Text('Days Achieved'),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: VyaparSurface(
                                    child: Column(
                                      children: [
                                        Text('$missedCount', style: theme.textTheme.headlineMedium?.copyWith(color: AppColors.danger, fontWeight: FontWeight.bold)),
                                        const Text('Days Missed'),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: VyaparSurface(
                                    child: Column(
                                      children: [
                                        Text('${rate.toStringAsFixed(0)}%', style: theme.textTheme.headlineMedium?.copyWith(color: AppColors.primaryTeal, fontWeight: FontWeight.bold)),
                                        const Text('Hit Rate'),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppDimensions.spacingMd),
                          ],

                          // Target vs Actual Graph
                          VyaparSurface(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                VyaparSectionHeader(
                                  kicker: 'Performance vs Goal',
                                  title: 'Target Achievement Graph',
                                  subtitle: target == null
                                      ? 'Set a target above to see Achieved (green) vs Missed (red) days'
                                      : 'Green bars met/beat target • Red bars below target line',
                                ),
                                const SizedBox(height: 16),
                                if (_summaries.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 36),
                                    child: Center(child: Text('No daily data recorded yet.')),
                                  )
                                else
                                  _buildTargetChart(target),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spacingMd),

                          // Full Day-by-Day History
                          VyaparSurface(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const VyaparSectionHeader(
                                  kicker: 'Full History',
                                  title: 'Day-by-Day Target History',
                                  subtitle: 'Tap any day to see complete achievement details',
                                ),
                                if (target != null && _summaries.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      ChoiceChip(
                                        label: Text('All (${_summaries.length})'),
                                        selected: _historyFilter == 'all',
                                        onSelected: (final _) => setState(() => _historyFilter = 'all'),
                                      ),
                                      ChoiceChip(
                                        label: Text('Achieved ($achievedCount)'),
                                        selected: _historyFilter == 'achieved',
                                        onSelected: (final _) => setState(() => _historyFilter = 'achieved'),
                                      ),
                                      ChoiceChip(
                                        label: Text('Missed ($missedCount)'),
                                        selected: _historyFilter == 'missed',
                                        onSelected: (final _) => setState(() => _historyFilter = 'missed'),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 12),
                                if (_summaries.isEmpty)
                                  const Text('No daily records yet.')
                                else
                                  ..._summaries.reversed.where((final day) {
                                    if (target == null || _historyFilter == 'all') return true;
                                    final achieved = _actualValue(day, _selectedMetric) >= target;
                                    return _historyFilter == 'achieved' ? achieved : !achieved;
                                  }).map((final day) {
                                    final actual = _actualValue(day, _selectedMetric);
                                    final achieved = target != null && actual >= target;
                                    final diff = target != null ? actual - target : 0.0;
                                    final dateStr = day.summaryDate.toIso8601String().split('T').first;
                                    return Material(
                                      type: MaterialType.transparency,
                                      child: ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(
                                          target == null
                                              ? Icons.calendar_today_outlined
                                              : (achieved ? Icons.check_circle : Icons.cancel),
                                          color: target == null
                                              ? AppColors.primaryTeal
                                              : (achieved ? AppColors.success : AppColors.danger),
                                        ),
                                        title: Text(dateStr, style: const TextStyle(fontWeight: FontWeight.w600)),
                                        subtitle: Text(
                                          target == null
                                              ? 'Actual: ${_formatMetricValue(actual, _selectedMetric)}'
                                              : 'Actual: ${_formatMetricValue(actual, _selectedMetric)} / Target: ${_formatMetricValue(target, _selectedMetric)} (${diff >= 0 ? '+' : '-'}${_formatMetricValue(diff.abs(), _selectedMetric)})',
                                        ),
                                        trailing: target != null
                                            ? VyaparStatusBadge(
                                                label: achieved ? 'Achieved' : 'Missed',
                                                color: achieved ? AppColors.success : AppColors.danger,
                                              )
                                            : const Icon(Icons.chevron_right),
                                        onTap: () => _showDayDetailSheet(day, actual, target),
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _buildTargetChart(final double? target) {
    final recent = _summaries.length > 15 ? _summaries.sublist(_summaries.length - 15) : _summaries;
    final maxActual = recent.map((final d) => _actualValue(d, _selectedMetric)).fold<double>(0, math.max);
    final maxY = math.max(maxActual, target ?? 0) * 1.2;
    final safeMaxY = maxY <= 0 ? 100.0 : maxY;
    final interval = (safeMaxY / 4).clamp(1.0, double.infinity);

    return SizedBox(
      height: 240,
      child: RepaintBoundary(
        child: BarChart(
          BarChartData(
            maxY: safeMaxY,
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (final group, final groupIndex, final rod, final rodIndex) {
                  final day = recent[groupIndex];
                  final dateLabel = '${day.summaryDate.day}/${day.summaryDate.month}';
                  return BarTooltipItem(
                    '$dateLabel\n${_formatMetricValue(rod.toY, _selectedMetric)}',
                    const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                  );
                },
              ),
            ),
            extraLinesData: target != null
                ? ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: target,
                        color: AppColors.warning,
                        strokeWidth: 2,
                        dashArray: [6, 4],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          labelResolver: (final _) => 'Target: ${_formatMetricValue(target, _selectedMetric)}',
                          style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                    ],
                  )
                : const ExtraLinesData(),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 54,
                  interval: interval,
                  getTitlesWidget: (final value, final meta) => SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      _selectedMetric.isCurrency
                          ? CurrencyFormatter.formatPaiseCompact((value * 100).round())
                          : value.round().toString(),
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  getTitlesWidget: (final value, final meta) {
                    final idx = value.toInt();
                    if (idx < 0 || idx >= recent.length) return const SizedBox.shrink();
                    final d = recent[idx].summaryDate;
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text('${d.day}/${d.month}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: recent.asMap().entries.map((final entry) {
              final val = _actualValue(entry.value, _selectedMetric);
              final achieved = target == null || val >= target;
              return BarChartGroupData(
                x: entry.key,
                barRods: [
                  BarChartRodData(
                    toY: val,
                    width: 14,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    color: target == null
                        ? AppColors.primaryTeal
                        : (achieved ? AppColors.success : AppColors.danger),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
