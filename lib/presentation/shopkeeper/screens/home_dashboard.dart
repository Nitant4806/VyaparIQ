import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/analytics_model.dart';
import '../../../../data/models/business_model.dart';
import '../../../../data/models/report_model.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/providers/shopkeeper_providers.dart';
import '../../../../presentation/shared/widgets/chart_widgets.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/kpi_card.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';
import '../../../../presentation/shared/widgets/vyapar_components.dart';

enum _HeroPeriodMode { latestDay, monthToDate }

class HomeDashboardScreen extends ConsumerStatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  ConsumerState<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen> {
  List<Map<String, dynamic>> _dailyNotes = [];
  String? _businessLookupError;
  _HeroPeriodMode _heroMode = _HeroPeriodMode.monthToDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) => _initDashboard());
  }

  Future<void> _initDashboard() async {
    var business = ref.read(selectedBusinessProvider);
    if (business == null) {
      try {
        final res = await ref.read(businessRepositoryProvider).getCurrentUserBusiness();
        res.fold(
          (final failure) {
            if (mounted) setState(() => _businessLookupError = failure.message);
          },
          (final b) {
            business = b;
            ref.read(selectedBusinessProvider.notifier).state = b;
            if (mounted && _businessLookupError != null) {
              setState(() => _businessLookupError = null);
            }
          },
        );
      } catch (_) {
        return;
      }
    }
    if (business != null && mounted) {
      await ref.read(shopkeeperDashboardProvider.notifier).loadDashboardData(business!.id);
      await _loadDailyNotes(business!.id);
    }
  }

  Future<void> _loadDailyNotes(final String businessId) async {
    try {
      final rows = await Supabase.instance.client
          .from('daily_notes')
          .select()
          .eq('business_id', businessId)
          .order('note_date', ascending: false)
          .limit(5);
      if (mounted) {
        setState(() => _dailyNotes = List<Map<String, dynamic>>.from(rows));
      }
    } catch (_) {
      // Table may not exist yet or Supabase may be uninitialized in tests
    }
  }

  @override
  Widget build(final BuildContext context) {
    final business = ref.watch(selectedBusinessProvider);
    final dashboardState = ref.watch(shopkeeperDashboardProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryTeal,
          onRefresh: () async {
            if (business != null) {
              await ref.read(shopkeeperDashboardProvider.notifier).refreshDashboard(business.id);
              await _loadDailyNotes(business.id);
            }
          },
          child: _businessLookupError != null
              ? EmptyState(
                  icon: Icons.store_mall_directory_outlined,
                  iconColor: AppColors.warning,
                  title: 'No Business Linked to Your Account',
                  message:
                      'Ask your Admin to link your shopkeeper login (${Supabase.instance.client.auth.currentUser?.email ?? ''}) to your business in Supabase.',
                  action: VyaparActionButton(
                    label: 'Retry Connection',
                    icon: Icons.refresh_rounded,
                    primary: true,
                    onPressed: _initDashboard,
                  ),
                )
              : dashboardState.when(
                  data: (final data) => _buildDashboard(context, business, data),
                  loading: _buildLoadingState,
                  error: (final error, final stack) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppDimensions.spacingMd),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: ErrorBanner(
                          message: 'Failed to load dashboard: $error',
                          onRetry: () {
                            if (business != null) {
                              ref.read(shopkeeperDashboardProvider.notifier).loadDashboardData(business.id);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppDimensions.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SkeletonLoader(
                  width: double.infinity,
                  height: 76,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                SkeletonLoader(
                  width: double.infinity,
                  height: 168,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                LayoutBuilder(
                  builder: (final ctx, final constraints) {
                    final cols = constraints.maxWidth >= AppDimensions.mobileBreakpoint ? 3 : 2;
                    return GridView.count(
                      crossAxisCount: cols,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.75,
                      crossAxisSpacing: AppDimensions.spacingMd,
                      mainAxisSpacing: AppDimensions.spacingMd,
                      children: List.generate(
                        6,
                        (final _) => SkeletonLoader(
                          width: double.infinity,
                          height: 108,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppDimensions.spacingLg),
                SkeletonLoader(
                  width: double.infinity,
                  height: 220,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDashboard(
    final BuildContext context,
    final BusinessModel? business,
    final DashboardDataModel data,
  ) {
    final l10n = AppLocalizations.of(context);
    final isEmpty = data.todaySummary.totalOrders == 0 &&
        data.monthlyAnalytics.totalOrders == 0 &&
        data.recentDays.isEmpty;

    return LayoutBuilder(
      builder: (final ctx, final constraints) {
        final isWide = constraints.maxWidth >= AppDimensions.mobileBreakpoint;
        final isDesktop = constraints.maxWidth >= AppDimensions.tabletBreakpoint;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? AppDimensions.spacingLg : AppDimensions.spacingMd,
            vertical: AppDimensions.spacingMd,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppDimensions.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context, business, data),
                  const SizedBox(height: AppDimensions.spacingMd),
                  _buildHeroSummary(context, business, data),
                  const SizedBox(height: AppDimensions.spacingMd),
                  _buildQuickActions(context, business, data),
                  const SizedBox(height: AppDimensions.spacingLg),

                  if (isEmpty)
                    VyaparFadeIn(
                      child: EmptyState(
                        icon: Icons.bar_chart_rounded,
                        title: 'Waiting for Sales Data',
                        message:
                            'Your VyaparIQ dashboard populates automatically once your Admin imports and verifies your billing CSV or Excel records.',
                        action: business != null
                            ? VyaparActionButton(
                                label: 'Request First Import',
                                icon: Icons.sync_alt,
                                primary: true,
                                onPressed: () => _showRequestDataUpdateDialog(
                                  business.id,
                                  data.todaySummary.summaryDate,
                                ),
                              )
                            : null,
                      ),
                    )
                  else ...[
                    VyaparSectionHeader(
                      kicker: 'Key Performance Indicators',
                      title: 'Business Snapshot',
                      subtitle: 'Calculated from verified transactions in integer paise',
                      trailing: VyaparActionButton(
                        label: l10n.t('business_journey'),
                        icon: Icons.timeline_rounded,
                        onPressed: () => context.go('/shopkeeper/business-journey'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildResponsiveKpiGrid(context, data, isDesktop ? 3 : (isWide ? 3 : 2)),
                    const SizedBox(height: AppDimensions.spacingLg),

                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: _buildRevenueChart(context, data)),
                          const SizedBox(width: AppDimensions.spacingMd),
                          Expanded(flex: 2, child: _buildDailySalesPieSection(context, data)),
                        ],
                      )
                    else ...[
                      _buildRevenueChart(context, data),
                      const SizedBox(height: AppDimensions.spacingMd),
                      _buildDailySalesPieSection(context, data),
                    ],

                    const SizedBox(height: AppDimensions.spacingMd),

                    if (isWide && data.monthlyAnalytics.weekdayComparison.isNotEmpty)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildWeekdayBarChart(context, data)),
                          const SizedBox(width: AppDimensions.spacingMd),
                          Expanded(child: _buildHighlights(context, data)),
                        ],
                      )
                    else ...[
                      if (data.monthlyAnalytics.weekdayComparison.isNotEmpty) ...[
                        _buildWeekdayBarChart(context, data),
                        const SizedBox(height: AppDimensions.spacingMd),
                      ],
                      _buildHighlights(context, data),
                    ],
                  ],

                  const SizedBox(height: AppDimensions.spacingMd),

                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (data.insights.isNotEmpty) ...[
                          Expanded(child: _buildLatestInsight(context, data)),
                          const SizedBox(width: AppDimensions.spacingMd),
                        ],
                        if (data.latestReport != null) ...[
                          Expanded(child: _buildLatestReport(context, data)),
                          const SizedBox(width: AppDimensions.spacingMd),
                        ],
                        Expanded(child: _buildDailyNotesSection(context, business)),
                      ],
                    )
                  else ...[
                    if (data.insights.isNotEmpty) ...[
                      _buildLatestInsight(context, data),
                      const SizedBox(height: AppDimensions.spacingMd),
                    ],
                    if (data.latestReport != null) ...[
                      _buildLatestReport(context, data),
                      const SizedBox(height: AppDimensions.spacingMd),
                    ],
                    _buildDailyNotesSection(context, business),
                  ],

                  const SizedBox(height: 84),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    final BuildContext context,
    final BusinessModel? business,
    final DashboardDataModel data,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final date = data.todaySummary.summaryDate;

    return VyaparSurface(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          if (business?.logoUrl != null && business!.logoUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                business.logoUrl!,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                errorBuilder: (final _, final __, final ___) =>
                    _buildPlaceholderLogo(business.businessName),
              ),
            )
          else
            _buildPlaceholderLogo(business?.businessName ?? ''),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        business?.businessName ?? 'Your Business',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    VyaparStatusBadge(
                      label: business?.categoryDisplay ?? 'Business',
                      color: isDark ? AppColors.primaryTealLight : AppColors.primaryTealDark,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Synced ${_formatRelativeTime(data.todaySummary.calculatedAt)} • ${date.day} ${_monthName(date.month)} ${date.year}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceElevatedDark : AppColors.surfaceWellLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            child: IconButton(
              icon: const Icon(Icons.notifications_none_rounded, size: 20),
              tooltip: AppLocalizations.of(context).t('notifications'),
              onPressed: () => _showNotificationsSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSummary(
    final BuildContext context,
    final BusinessModel? business,
    final DashboardDataModel data,
  ) {
    final isMonth = _heroMode == _HeroPeriodMode.monthToDate;
    final today = data.todaySummary;
    final monthly = data.monthlyAnalytics;
    final prevMonth = data.previousMonthAnalytics;

    final primaryAmount = isMonth ? monthly.formattedMonthlyRevenue : today.formattedNetSales;
    final dayGrowth = prevMonth.dailySalesAveragePaise > 0
        ? ((today.netSalesPaise - prevMonth.dailySalesAveragePaise) /
            prevMonth.dailySalesAveragePaise *
            100)
        : null;

    return VyaparHeroCard(
      kicker: isMonth ? 'Month-to-Date Net Revenue' : 'Latest Active Day Net Revenue',
      primaryValue: primaryAmount,
      subtitle: isMonth
          ? '${monthly.totalOrders} verified orders this period • INR'
          : '${today.totalOrders} orders on ${today.summaryDate.day} ${_monthName(today.summaryDate.month)} ${today.summaryDate.year}',
      growthPercent: isMonth
          ? (prevMonth.monthlyRevenuePaise > 0 ? monthly.revenueGrowthPercent : null)
          : dayGrowth,
      growthLabel: isMonth ? 'vs prev month' : 'vs prev avg day',
      trailingAction: VyaparSegmentedControl<_HeroPeriodMode>(
        items: const [_HeroPeriodMode.latestDay, _HeroPeriodMode.monthToDate],
        selected: _heroMode,
        labelBuilder: (final mode) => mode == _HeroPeriodMode.latestDay ? 'Day' : 'Month',
        onChanged: (final mode) => setState(() => _heroMode = mode),
      ),
      breakdownItems: [
        (
          label: 'Gross Sales',
          value: isMonth ? monthly.formattedGrossSales : today.formattedTotalSales,
        ),
        (
          label: 'Discounts',
          value: CurrencyFormatter.formatPaise(
            isMonth ? monthly.totalDiscountsPaise : today.totalDiscountsPaise,
          ),
        ),
        (
          label: 'Orders',
          value: (isMonth ? monthly.totalOrders : today.totalOrders).toString(),
        ),
      ],
    );
  }

  Widget _buildQuickActions(
    final BuildContext context,
    final BusinessModel? business,
    final DashboardDataModel data,
  ) {
    return Wrap(
      spacing: AppDimensions.spacingSm,
      runSpacing: AppDimensions.spacingSm,
      children: [
        VyaparActionButton(
          label: 'Upload Daily Data',
          icon: Icons.upload_file_rounded,
          primary: true,
          onPressed: business == null ? null : () => _showUploadDailyFileDialog(business.id),
        ),
        VyaparActionButton(
          label: 'Target Graph',
          icon: Icons.track_changes_rounded,
          onPressed: () => context.go('/shopkeeper/targets'),
        ),
        VyaparActionButton(
          label: 'Request Data Update',
          icon: Icons.sync_alt_rounded,
          onPressed: business == null
              ? null
              : () => _showRequestDataUpdateDialog(business.id, data.todaySummary.summaryDate),
        ),
        VyaparActionButton(
          label: 'Add Day Comment',
          icon: Icons.edit_note_rounded,
          onPressed: business == null
              ? null
              : () => _showAddDailyNoteDialog(business.id, data.todaySummary.summaryDate),
        ),
        VyaparActionButton(
          label: 'Daily Analysis',
          icon: Icons.insights_rounded,
          onPressed: () => context.go('/shopkeeper/daily-analytics'),
        ),
      ],
    );
  }

  Widget _buildResponsiveKpiGrid(
    final BuildContext context,
    final DashboardDataModel data,
    final int columns,
  ) {
    final l10n = AppLocalizations.of(context);
    final today = data.todaySummary;
    final monthly = data.monthlyAnalytics;
    final previousMonth = data.previousMonthAnalytics;
    final daysInMonth = _daysInMonth(DateTime.now());
    final prevDailyOrdersAvg = previousMonth.totalOrders > 0 ? previousMonth.totalOrders / daysInMonth : 0.0;

    final kpis = [
      KPICardModel(
        key: 'today_revenue',
        label: l10n.t('todays_revenue'),
        value: today.formattedNetSales,
        comparisonValue: previousMonth.dailySalesAveragePaise > 0
            ? CurrencyFormatter.formatPaise(previousMonth.dailySalesAveragePaise)
            : null,
        comparisonLabel: 'daily avg',
        growthPercent: previousMonth.dailySalesAveragePaise > 0
            ? ((today.netSalesPaise - previousMonth.dailySalesAveragePaise) /
                previousMonth.dailySalesAveragePaise *
                100)
            : null,
        trend: today.netSalesPaise >= previousMonth.dailySalesAveragePaise ? 'up' : 'down',
        icon: Icons.currency_rupee_rounded,
        iconColor: AppColors.success,
      ),
      KPICardModel(
        key: 'today_orders',
        label: l10n.t('todays_orders'),
        value: today.totalOrders.toString(),
        comparisonValue: prevDailyOrdersAvg > 0 ? prevDailyOrdersAvg.toStringAsFixed(0) : null,
        comparisonLabel: 'daily avg',
        growthPercent: prevDailyOrdersAvg > 0
            ? ((today.totalOrders - prevDailyOrdersAvg) / prevDailyOrdersAvg * 100)
            : null,
        trend: today.totalOrders >= prevDailyOrdersAvg ? 'up' : 'down',
        icon: Icons.receipt_long_rounded,
        iconColor: AppColors.primaryTeal,
      ),
      KPICardModel(
        key: 'avg_order_value',
        label: l10n.t('avg_order_value'),
        value: today.formattedAverageOrder,
        comparisonValue: previousMonth.averageOrderValuePaise > 0
            ? CurrencyFormatter.formatPaise(previousMonth.averageOrderValuePaise)
            : null,
        comparisonLabel: 'prev month',
        growthPercent: previousMonth.averageOrderValuePaise > 0
            ? ((today.averageOrderValuePaise - previousMonth.averageOrderValuePaise) /
                previousMonth.averageOrderValuePaise *
                100)
            : null,
        trend: today.averageOrderValuePaise >= previousMonth.averageOrderValuePaise ? 'up' : 'down',
        icon: Icons.analytics_outlined,
        iconColor: AppColors.accentIndigo,
      ),
      KPICardModel(
        key: 'monthly_revenue',
        label: l10n.t('monthly_revenue'),
        value: monthly.formattedMonthlyRevenue,
        comparisonValue: previousMonth.monthlyRevenuePaise > 0
            ? previousMonth.formattedMonthlyRevenue
            : null,
        comparisonLabel: 'prev month',
        growthPercent: previousMonth.monthlyRevenuePaise > 0 ? monthly.revenueGrowthPercent : null,
        trend: monthly.growthTrend,
        icon: Icons.calendar_today_rounded,
        iconColor: AppColors.info,
      ),
      KPICardModel(
        key: 'monthly_orders',
        label: l10n.t('monthly_orders'),
        value: monthly.totalOrders.toString(),
        comparisonValue: previousMonth.totalOrders > 0 ? previousMonth.totalOrders.toString() : null,
        comparisonLabel: 'prev month',
        growthPercent: previousMonth.totalOrders > 0
            ? ((monthly.totalOrders - previousMonth.totalOrders) / previousMonth.totalOrders * 100)
            : null,
        trend: monthly.totalOrders >= previousMonth.totalOrders ? 'up' : 'down',
        icon: Icons.shopping_bag_outlined,
        iconColor: AppColors.warning,
      ),
      KPICardModel(
        key: 'monthly_aov',
        label: l10n.t('monthly_avg_order'),
        value: monthly.formattedAverageOrder,
        comparisonValue: previousMonth.averageOrderValuePaise > 0
            ? CurrencyFormatter.formatPaise(previousMonth.averageOrderValuePaise)
            : null,
        comparisonLabel: 'prev month',
        growthPercent: previousMonth.averageOrderValuePaise > 0
            ? ((monthly.averageOrderValuePaise - previousMonth.averageOrderValuePaise) /
                previousMonth.averageOrderValuePaise *
                100)
            : null,
        trend: monthly.averageOrderValuePaise >= previousMonth.averageOrderValuePaise ? 'up' : 'down',
        icon: Icons.trending_up_rounded,
        iconColor: AppColors.accentViolet,
      ),
    ];

    return LayoutBuilder(
      builder: (final ctx, final box) {
        const gap = 12.0;
        final itemWidth = (box.maxWidth - (gap * (columns - 1))) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: kpis
              .map(
                (final kpi) => SizedBox(
                  width: itemWidth,
                  child: KPICard.fromModel(
                    kpi,
                    onTap: () => context.go('/shopkeeper/analytics'),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildRevenueChart(final BuildContext context, final DashboardDataModel data) {
    final recentDays = data.recentDays;
    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VyaparSectionHeader(
            kicker: '30-Day Trajectory',
            title: 'Revenue Trend',
            subtitle: 'Daily net revenue across recent active days',
            trailing: VyaparStatusBadge(
              label: CurrencyFormatter.formatPaiseCompact(data.monthlyAnalytics.monthlyRevenuePaise),
              color: AppColors.primaryTeal,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          if (recentDays.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: Text('No daily revenue trend points yet.')),
            )
          else
            LineChartWidget(
              data: {
                for (final day in recentDays)
                  '${day.summaryDate.day}/${day.summaryDate.month}': day.netSalesPaise,
              },
              title: '',
              height: 220,
              gradientStartColor: AppColors.primaryTeal,
              gradientEndColor: AppColors.primaryTeal.withValues(alpha: 0.0),
            ),
        ],
      ),
    );
  }

  Widget _buildDailySalesPieSection(final BuildContext context, final DashboardDataModel data) {
    final paymentData = data.monthlyAnalytics.paymentMethodBreakdown;
    final today = data.todaySummary;
    final dailyBreakdown = <String, int>{
      if (today.netSalesPaise > 0) 'Net Sales': today.netSalesPaise,
      if (today.totalDiscountsPaise > 0) 'Discounts': today.totalDiscountsPaise,
      if (today.totalRefundsPaise > 0) 'Refunds': today.totalRefundsPaise,
    };
    final pieData = paymentData.isNotEmpty ? paymentData : dailyBreakdown;

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VyaparSectionHeader(
            kicker: 'Channel Mix',
            title: paymentData.isNotEmpty
                ? 'Payment Methods'
                : 'Daily Mix (${today.summaryDate.day}/${today.summaryDate.month})',
            subtitle: 'Tap a slice or legend item to inspect',
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          if (pieData.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: Text('No payment breakdown available.')),
            )
          else
            PieChartWidget(
              data: pieData.map((final k, final v) => MapEntry(k.toUpperCase(), v)),
              title: '',
              height: 220,
            ),
        ],
      ),
    );
  }

  Widget _buildWeekdayBarChart(final BuildContext context, final DashboardDataModel data) {
    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VyaparSectionHeader(
            kicker: 'Weekly Rhythm',
            title: 'Revenue by Weekday',
            subtitle: 'Identify peak trading days vs slow days',
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          BarChartWidget(
            data: data.monthlyAnalytics.weekdayComparison.map(
              (final k, final v) => MapEntry(k.substring(0, k.length >= 3 ? 3 : k.length), v),
            ),
            title: '',
            height: 200,
            barColor: AppColors.primaryTeal,
          ),
        ],
      ),
    );
  }

  Widget _buildHighlights(final BuildContext context, final DashboardDataModel data) {
    final highlights = data.highlights.highlights;
    final theme = Theme.of(context);

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VyaparSectionHeader(
            kicker: 'Automated Observations',
            title: 'Business Highlights',
            subtitle: 'Verified signals from your uploaded dataset',
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          if (highlights.isEmpty)
            Text(
              'Highlights appear once multiple active days are available for comparison.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else
            ...highlights.map(
              (final highlight) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryTeal,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        highlight,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLatestInsight(final BuildContext context, final DashboardDataModel data) {
    final insight = data.insights.first;
    final theme = Theme.of(context);

    return VyaparSurface(
      topAccentColor: AppColors.info,
      onTap: () => context.go('/shopkeeper/insights'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VyaparSectionHeader(
            kicker: 'Analyst Pick',
            title: 'Latest Insight',
            trailing: VyaparStatusBadge(label: 'Verified', color: AppColors.info),
          ),
          const SizedBox(height: 12),
          Text(
            insight.title,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            insight.description,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          if (insight.evidence != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.fact_check_outlined, size: 15, color: AppColors.info),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      insight.evidence!.toString(),
                      style: theme.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLatestReport(final BuildContext context, final DashboardDataModel data) {
    final report = data.latestReport!;
    final theme = Theme.of(context);

    return VyaparSurface(
      topAccentColor: AppColors.success,
      onTap: () => context.go('/shopkeeper/reports/${report.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VyaparSectionHeader(
            kicker: 'Published Intelligence',
            title: 'Latest Report',
            trailing: VyaparStatusBadge(label: 'Published', color: AppColors.success),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  report.reportName,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Icon(Icons.arrow_forward_rounded, size: 18, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _ReportMetaItem(
                icon: Icons.calendar_today_rounded,
                label: 'Period',
                value: report.periodLabel,
              ),
              const SizedBox(width: 12),
              _ReportMetaItem(
                icon: Icons.schedule_rounded,
                label: 'Published',
                value: report.publishedAt != null
                    ? '${report.publishedAt!.day}/${report.publishedAt!.month}/${report.publishedAt!.year}'
                    : 'N/A',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDailyNotesSection(final BuildContext context, final BusinessModel? business) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VyaparSectionHeader(
            kicker: 'Owner Context',
            title: 'Daily Notes',
            subtitle: 'Notes shared with your Admin',
            trailing: business != null
                ? VyaparActionButton(
                    label: 'Add',
                    icon: Icons.add_rounded,
                    onPressed: () => _showAddDailyNoteDialog(business.id, DateTime.now()),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          if (_dailyNotes.isEmpty)
            Text(
              'No daily comments yet. Record festival rushes, price changes, or data update requests.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else
            ..._dailyNotes.take(4).map(
              (final note) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceWellDark : AppColors.surfaceWellLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note['note_date']?.toString() ?? '',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isDark ? AppColors.primaryTealLight : AppColors.primaryTealDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      note['comment']?.toString() ?? '',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderLogo(final String name) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF23344D)),
      ),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'V',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryTealLight,
          ),
        ),
      ),
    );
  }

  Future<void> _showNotificationsSheet(final BuildContext context) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    List<Map<String, dynamic>> items = [];
    if (userId != null) {
      try {
        final rows = await Supabase.instance.client
            .from('notifications')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: false)
            .limit(20);
        items = List<Map<String, dynamic>>.from(rows);
      } on Exception catch (_) {}
    }

    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (final sheetCtx) => Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.t('notifications'),
                  style: Theme.of(sheetCtx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (items.isNotEmpty && userId != null)
                  TextButton(
                    onPressed: () async {
                      await Supabase.instance.client
                          .from('notifications')
                          .update({'read_at': DateTime.now().toIso8601String()})
                          .eq('user_id', userId)
                          .isFilter('read_at', null);
                      if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                    },
                    child: Text(l10n.t('mark_all_read')),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(child: Text(l10n.t('no_notifications'))),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (final _, final __) => const Divider(height: 1),
                  itemBuilder: (final _, final i) {
                    final n = items[i];
                    final isUnread = n['read_at'] == null;
                    return ListTile(
                      leading: Icon(
                        Icons.notifications_active_outlined,
                        color: isUnread ? AppColors.primaryTeal : AppColors.textTertiaryLight,
                      ),
                      title: Text(
                        n['title']?.toString() ?? '',
                        style: TextStyle(fontWeight: isUnread ? FontWeight.w600 : FontWeight.normal),
                      ),
                      subtitle: Text(n['message']?.toString() ?? ''),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRequestDataUpdateDialog(final String businessId, final DateTime initialDate) async {
    var selectedDate = initialDate;
    final detailsController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (final dialogContext) => StatefulBuilder(
        builder: (final ctx, final setDialogState) => AlertDialog(
          title: const Text('Request Data Update'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Raw POS/billing datasets are validated and imported exclusively by your VyaparIQ Admin to ensure calculation accuracy.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setDialogState(() => selectedDate = picked);
                  }
                },
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text('${selectedDate.day} ${_monthName(selectedDate.month)} ${selectedDate.year}'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: detailsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'What needs to be updated?',
                  hintText: 'e.g., Ready with new POS CSV export for this week...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final details = detailsController.text.trim();
                final userId = Supabase.instance.client.auth.currentUser?.id;
                if (userId == null) return;
                final formatted =
                    '[Data Update Request] ${details.isEmpty ? 'Please import latest billing data.' : details}';
                try {
                  await Supabase.instance.client.from('daily_notes').upsert({
                    'business_id': businessId,
                    'user_id': userId,
                    'note_date': selectedDate.toIso8601String().split('T').first,
                    'comment': formatted,
                    'updated_at': DateTime.now().toIso8601String(),
                  }, onConflict: 'business_id,note_date');
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  await _loadDailyNotes(businessId);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Data update request sent to VyaparIQ Admin!'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  }
                } on Exception catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to submit request: $e'), backgroundColor: AppColors.danger),
                    );
                  }
                }
              },
              child: const Text('Send Request'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddDailyNoteDialog(final String businessId, final DateTime initialDate) async {
    var selectedDate = initialDate;
    final commentController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (final dialogContext) => StatefulBuilder(
        builder: (final ctx, final setDialogState) => AlertDialog(
          title: const Text('Add Daily Comment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setDialogState(() => selectedDate = picked);
                  }
                },
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text('${selectedDate.day} ${_monthName(selectedDate.month)} ${selectedDate.year}'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: commentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Comment for Admin & Yourself',
                  hintText: 'e.g., Festival rush, price change, or rainy evening...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final text = commentController.text.trim();
                if (text.isEmpty) return;
                final userId = Supabase.instance.client.auth.currentUser?.id;
                if (userId == null) return;
                try {
                  await Supabase.instance.client.from('daily_notes').upsert({
                    'business_id': businessId,
                    'user_id': userId,
                    'note_date': selectedDate.toIso8601String().split('T').first,
                    'comment': text,
                    'updated_at': DateTime.now().toIso8601String(),
                  }, onConflict: 'business_id,note_date');
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  await _loadDailyNotes(businessId);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Daily comment saved!'), backgroundColor: AppColors.success),
                    );
                  }
                } on Exception catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to save note: $e'), backgroundColor: AppColors.danger),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  int _daysInMonth(final DateTime date) => DateTime(date.year, date.month + 1, 0).day;

  String _monthName(final int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  Future<void> _showUploadDailyFileDialog(final String businessId) async {
    PlatformFile? selectedCsv;
    var isUploading = false;
    String? dialogErr;

    await showDialog<void>(
      context: context,
      builder: (final dialogCtx) => StatefulBuilder(
        builder: (final ctx, final setDialogState) => AlertDialog(
          title: const Text('Upload Daily Data CSV'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Upload a CSV with columns: date, gross_sales, orders, discounts, refunds, customers.\nYour dashboard & graphs update immediately.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: isUploading
                    ? null
                    : () async {
                        final picked = await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: ['csv'],
                          withData: true,
                        );
                        if (picked != null && picked.files.isNotEmpty) {
                          setDialogState(() {
                            selectedCsv = picked.files.first;
                            dialogErr = null;
                          });
                        }
                      },
                icon: const Icon(Icons.upload_file),
                label: Text(
                  selectedCsv == null ? 'Select CSV File' : selectedCsv!.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (dialogErr != null) ...[
                const SizedBox(height: 8),
                Text(dialogErr!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: isUploading ? null : () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: isUploading
                  ? null
                  : () async {
                      if (selectedCsv == null || selectedCsv!.bytes == null) {
                        setDialogState(() => dialogErr = 'Please select a CSV file first.');
                        return;
                      }
                      setDialogState(() {
                        isUploading = true;
                        dialogErr = null;
                      });
                      try {
                        final content = utf8
                            .decode(selectedCsv!.bytes!, allowMalformed: true)
                            .replaceFirst('\uFEFF', '');
                        final lines = const LineSplitter()
                            .convert(content)
                            .where((final l) => l.trim().isNotEmpty)
                            .toList();
                        if (lines.length < 2) {
                          throw Exception('CSV file must have a header row and at least 1 data row.');
                        }
                        final headers = _splitCsvLine(lines.first)
                            .map((final h) => h.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_'))
                            .toList();
                        int idxOf(final List<String> keys) =>
                            headers.indexWhere((final h) => keys.any((final k) => h.contains(k)));

                        final dateIdx = idxOf(['date', 'day']);
                        final salesIdx = idxOf(['gross', 'total_sales', 'sales', 'revenue', 'amount', 'total']);
                        final ordersIdx = idxOf(['order', 'bill_count', 'txn_count', 'invoices']);
                        final discIdx = idxOf(['discount', 'disc']);
                        final refIdx = idxOf(['refund', 'return']);
                        final custIdx = idxOf(['customer', 'guest']);

                        if (dateIdx < 0 || salesIdx < 0) {
                          throw Exception('CSV must contain date and sales/amount columns.');
                        }

                        final dailyAgg = <String, Map<String, int>>{};
                        for (var i = 1; i < lines.length; i++) {
                          final cells = _splitCsvLine(lines[i]).map((final c) => c.trim()).toList();
                          if (dateIdx >= cells.length || salesIdx >= cells.length) continue;
                          final dt = _parseFlexibleShopkeeperDate(cells[dateIdx]);
                          if (dt == null) continue;
                          final sales = _parseMoneyRupees(cells[salesIdx]);
                          if (sales == null || sales < 0) continue;
                          final orders = (ordersIdx >= 0 && ordersIdx < cells.length)
                              ? (int.tryParse(cells[ordersIdx]) ?? 1)
                              : 1;
                          final disc = (discIdx >= 0 && discIdx < cells.length)
                              ? (_parseMoneyRupees(cells[discIdx]) ?? 0)
                              : 0.0;
                          final refund = (refIdx >= 0 && refIdx < cells.length)
                              ? (_parseMoneyRupees(cells[refIdx]) ?? 0)
                              : 0.0;
                          final cust = (custIdx >= 0 && custIdx < cells.length)
                              ? int.tryParse(cells[custIdx])
                              : null;

                          final dateStr = dt.toIso8601String().split('T').first;
                          final bucket = dailyAgg.putIfAbsent(dateStr, () => {
                            'gross': 0,
                            'orders': 0,
                            'disc': 0,
                            'refund': 0,
                            'cust': -1,
                          });
                          bucket['gross'] = bucket['gross']! + (sales * 100).round();
                          bucket['orders'] = bucket['orders']! + orders;
                          bucket['disc'] = bucket['disc']! + (disc * 100).round();
                          bucket['refund'] = bucket['refund']! + (refund * 100).round();
                          if (cust != null) {
                            bucket['cust'] = (bucket['cust']! < 0 ? 0 : bucket['cust']!) + cust;
                          }
                        }

                        if (dailyAgg.isEmpty) {
                          throw Exception('No valid rows found (supports YYYY-MM-DD or DD/MM/YYYY dates and numeric sales).');
                        }

                        final client = Supabase.instance.client;
                        for (final entry in dailyAgg.entries) {
                          final dateStr = entry.key;
                          final m = entry.value;
                          final grossPaise = m['gross']!;
                          final orders = m['orders']!;
                          final discPaise = m['disc']!;
                          final refundPaise = m['refund']!;
                          final cust = m['cust']! >= 0 ? m['cust'] : null;

                          try {
                            await client.rpc(
                              'shopkeeper_upsert_daily_summary_rpc',
                              params: {
                                'p_business_id': businessId,
                                'p_summary_date': dateStr,
                                'p_total_sales_paise': grossPaise,
                                'p_total_orders': orders,
                                'p_total_discounts_paise': discPaise,
                                'p_total_refunds_paise': refundPaise,
                                'p_total_customers': cust,
                              },
                            );
                          } on PostgrestException catch (_) {
                            await client.from('daily_summaries').upsert({
                              'business_id': businessId,
                              'summary_date': dateStr,
                              'total_sales_paise': grossPaise,
                              'total_orders': orders,
                              'total_discounts_paise': discPaise,
                              'total_refunds_paise': refundPaise,
                              'net_sales_paise': grossPaise - discPaise - refundPaise,
                              if (cust != null) 'total_customers': cust,
                              'data_completeness': 'complete',
                              'calculated_at': DateTime.now().toIso8601String(),
                            }, onConflict: 'business_id,summary_date');
                          }
                        }

                        final imported = dailyAgg.length;
                        await ref.read(shopkeeperDashboardProvider.notifier).refreshDashboard(businessId);
                        if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Uploaded $imported day(s) & updated all dashboard graphs!'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      } on Exception catch (e) {
                        setDialogState(() {
                          dialogErr = e.toString().replaceFirst('Exception: ', '');
                          isUploading = false;
                        });
                      }
                    },
              child: Text(isUploading ? 'Uploading...' : 'Upload & Update Graphs'),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _splitCsvLine(final String line) {
    final result = <String>[];
    final current = StringBuffer();
    var inQuotes = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        inQuotes = !inQuotes;
      } else if (ch == ',' && !inQuotes) {
        result.add(current.toString());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    result.add(current.toString());
    return result;
  }

  DateTime? _parseFlexibleShopkeeperDate(final String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return iso;
    final match = RegExp(r'^(\d{1,2})[/\-](\d{1,2})[/\-](\d{2,4})$').firstMatch(trimmed);
    if (match != null) {
      final d = int.tryParse(match.group(1)!);
      final m = int.tryParse(match.group(2)!);
      var y = int.tryParse(match.group(3)!);
      if (d != null && m != null && y != null) {
        if (y < 100) y += 2000;
        if (m >= 1 && m <= 12 && d >= 1 && d <= 31) {
          return DateTime(y, m, d);
        }
      }
    }
    return null;
  }

  double? _parseMoneyRupees(final String raw) {
    final cleaned = raw
        .replaceAll('₹', '')
        .replaceAll(RegExp(r'\b(?:rs\.?|inr)\b', caseSensitive: false), '')
        .replaceAll(',', '')
        .trim();
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  String _formatRelativeTime(final DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}

class _ReportMetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ReportMetaItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
