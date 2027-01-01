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
import '../../../../core/utils/custom_register_model.dart';
import '../../../../core/utils/restaurant_purchase_model.dart';
import '../../../../data/models/analytics_model.dart';
import '../../../../data/models/business_model.dart';
import '../../../../data/models/report_model.dart';
import '../../../../data/services/offline_sync_service.dart';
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
  List<String> _extraHighlights = [];
  String? _businessLookupError;
  _HeroPeriodMode _heroMode = _HeroPeriodMode.monthToDate;
  int _pendingOfflineCount = 0;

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
      await _syncOfflineQueueIfOnline(business!.id);
      await ref.read(shopkeeperDashboardProvider.notifier).loadDashboardData(business!.id);
      await _loadDailyNotes(business!.id);
      await _loadRegisterHighlights(business!.id, business!.category);
    }
  }

  Future<void> _loadRegisterHighlights(final String businessId, final String? category) async {
    final bullets = <String>[];
    final now = DateTime.now();
    final todayIso =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    // 1. Check Custom Daily Bill Register (local + cloud) for today's item, staff & peak hour insights
    try {
      var cfg = await RegisterLocalStore.loadConfig(businessId, category);
      var rows = await RegisterLocalStore.loadDayRows(businessId, todayIso);

      if (rows.isEmpty) {
        try {
          final client = Supabase.instance.client;
          final cloudCfg = await client
              .from('business_sheet_configs')
              .select('config_json')
              .eq('business_id', businessId)
              .maybeSingle();
          if (cloudCfg != null && cloudCfg['config_json'] is Map) {
            cfg = RegisterSheetConfig.fromJson(
              Map<String, dynamic>.from(cloudCfg['config_json'] as Map),
            );
          }
          final cloudDay = await client
              .from('custom_register_days')
              .select('rows_json')
              .eq('business_id', businessId)
              .eq('register_date', todayIso)
              .maybeSingle();
          if (cloudDay != null && cloudDay['rows_json'] is List) {
            rows = (cloudDay['rows_json'] as List)
                .whereType<Map<dynamic, dynamic>>()
                .map((final m) => RegisterRow.fromJson(Map<String, dynamic>.from(m)))
                .toList();
          }
        } catch (_) {}
      }

      if (rows.isNotEmpty) {
        final prior = await RegisterLocalStore.loadPriorCustomers(
          businessId,
          excludeIsoDate: todayIso,
        );
        final s = RegisterDaySummary.compute(
          config: cfg,
          rows: rows,
          previouslySeenCustomerKeys: prior.keys.toSet(),
        );
        if (s.billCount > 0) {
          if (s.newCustomers > 0 || s.returningCustomers > 0) {
            bullets.add(
              'Customers today: ${s.returningCustomers} returning, ${s.newCustomers} new (${s.repeatRatePercent.toStringAsFixed(0)}% repeat)',
            );
          }
          if (s.topItem != null) {
            final itemWord = switch ((category ?? '').toLowerCase()) {
              'salon' => 'service',
              'restaurant' => 'dish',
              _ => 'item',
            };
            bullets.add(
              'Best $itemWord: ${s.topItem!.name} (${s.topItem!.qty}x · ${CurrencyFormatter.formatPaise(s.topItem!.revenuePaise, showDecimals: false)})',
            );
          }
          if ((category ?? '').toLowerCase() == 'restaurant' &&
              s.topChannel != null &&
              s.netPaise > 0) {
            final chRev = s.channelMixPaise[s.topChannel!] ?? 0;
            final chPct = (chRev / s.netPaise) * 100;
            bullets.add(
              'Top order channel: ${RegisterDaySummary.formatChannel(s.topChannel!)} (${chPct.toStringAsFixed(0)}%)',
            );
          }
          if (s.topStaff != null) {
            if (s.lowestStaff != null &&
                s.lowestStaff!.staffId != s.topStaff!.staffId &&
                s.topStaff!.billsServed == s.lowestStaff!.billsServed) {
              bullets.add(
                'Staff workload tied: ${s.topStaff!.name} & ${s.lowestStaff!.name} (${s.topStaff!.billsServed} bill(s) each)',
              );
            } else {
              bullets.add(
                'Highest performer: ${s.topStaff!.name} (${s.topStaff!.billsServed} bill(s) · ${CurrencyFormatter.formatPaise(s.topStaff!.attributedRevenuePaise, showDecimals: false)})',
              );
            }
          }
          if (s.peakHour != null) {
            bullets.add(
              'Peak rush hour today: ${RegisterDaySummary.formatHour(s.peakHour!)} (${s.hourlyBills[s.peakHour!] ?? 0} bill(s))',
            );
          }
        }
      }
    } catch (_) {}

    // 2. Fallback: pull Best item from cloud sales_items if register wasn't populated
    if (!bullets.any((final b) => b.startsWith('Best '))) {
      try {
        final itemRows = await Supabase.instance.client
            .from('sales_items')
            .select('product_name, quantity, line_total_paise')
            .eq('business_id', businessId)
            .limit(300);
        final revByName = <String, int>{};
        final qtyByName = <String, int>{};
        for (final r in itemRows) {
          final name = r['product_name']?.toString() ?? '';
          if (name.isEmpty) continue;
          revByName[name] = (revByName[name] ?? 0) + ((r['line_total_paise'] as num?)?.toInt() ?? 0);
          qtyByName[name] = (qtyByName[name] ?? 0) + ((r['quantity'] as num?)?.toInt() ?? 0);
        }
        if (revByName.isNotEmpty) {
          final sorted = revByName.entries.toList()..sort((final a, final b) => b.value.compareTo(a.value));
          final top = sorted.first;
          final itemWord = switch ((category ?? '').toLowerCase()) {
            'salon' => 'service',
            'restaurant' => 'dish',
            _ => 'item',
          };
          bullets.add(
            'Best $itemWord: ${top.key} (${qtyByName[top.key] ?? 0}x · ${CurrencyFormatter.formatPaise(top.value, showDecimals: false)})',
          );
        }
      } catch (_) {}
    }

    // 3. Restaurant-only Kitchen Purchase highlights (top spend + rate jump alert)
    if ((category ?? '').toLowerCase() == 'restaurant') {
      try {
        var pCfg = await PurchaseLocalStore.loadConfig(businessId);
        var pRows = await PurchaseLocalStore.loadRows(businessId);
        if (pRows.isEmpty) {
          try {
            final client = Supabase.instance.client;
            final cloudCfg = await client
                .from('restaurant_purchase_configs')
                .select('config_json')
                .eq('business_id', businessId)
                .maybeSingle();
            if (cloudCfg != null && cloudCfg['config_json'] is Map) {
              pCfg = PurchaseSheetConfig.fromJson(
                Map<String, dynamic>.from(cloudCfg['config_json'] as Map),
              );
            }
            final cloudDays = await client
                .from('restaurant_purchase_days')
                .select('purchase_date, entries_json, note')
                .eq('business_id', businessId)
                .order('purchase_date', ascending: false)
                .limit(30);
            pRows = cloudDays
                .map(
                  (final d) => PurchaseDayRow.fromJson({
                    'date': (d['purchase_date']?.toString() ?? '').split('T').first,
                    'entries': d['entries_json'] ?? const {},
                    'note': d['note'] ?? '',
                  }),
                )
                .toList();
          } on Exception catch (_) {}
        }
        if (pRows.isNotEmpty) {
          final pSum = PurchaseSheetSummary.compute(config: pCfg, rows: pRows);
          if (pSum.topSpendItem != null) {
            bullets.add(
              'Top kitchen spend: ${pSum.topSpendItem!.name} (${PurchaseSheetSummary.formatWeight(pSum.topSpendItem!.totalWeight)} ${pSum.topSpendItem!.unit} · ${CurrencyFormatter.formatPaise(pSum.topSpendItem!.totalCostPaise, showDecimals: false)})',
            );
          }
          if (pSum.biggestRateSpike != null &&
              pSum.biggestRateSpike!.latestRatePerUnitPaise != null) {
            final sp = pSum.biggestRateSpike!;
            bullets.add(
              'Rate jump: ${sp.name} ${CurrencyFormatter.formatPaise(sp.latestRatePerUnitPaise!, showDecimals: false)}/${sp.unit} (+${sp.latestSpikePercent!.toStringAsFixed(0)}% vs avg)',
            );
          }
        }
      } on Exception catch (_) {}
    }

    if (mounted) {
      setState(() => _extraHighlights = bullets);
    }
  }

  Future<void> _syncOfflineQueueIfOnline(final String businessId) async {
    final isOnline = ref.read(connectivityProvider).valueOrNull ?? true;
    final pending = await OfflineSyncService.getPendingCount(businessId);
    if (isOnline && pending > 0) {
      final synced = await OfflineSyncService.flushQueue(businessId);
      final left = await OfflineSyncService.getPendingCount(businessId);
      if (mounted) {
        setState(() => _pendingOfflineCount = left);
        if (synced > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Synced $synced queued offline day(s).'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    } else if (mounted) {
      setState(() => _pendingOfflineCount = pending);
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
              await _loadRegisterHighlights(business.id, business.category);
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

  List<Widget> _buildStatusBanners(
    final BuildContext context,
    final BusinessModel? business,
    final DashboardDataModel data,
  ) {
    final l10n = AppLocalizations.of(context);
    final isOnline = ref.watch(connectivityProvider).valueOrNull ?? true;
    final banners = <Widget>[];

    // 1. Offline / pending queue banner
    if (!isOnline || _pendingOfflineCount > 0) {
      banners.add(
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Icon(
                isOnline ? Icons.cloud_upload_outlined : Icons.wifi_off_rounded,
                color: AppColors.warning,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  !isOnline
                      ? l10n.t('offline_banner')
                      : '$_pendingOfflineCount offline update(s) ready to sync',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
              if (isOnline && business != null && _pendingOfflineCount > 0)
                TextButton(
                  onPressed: () async {
                    await _syncOfflineQueueIfOnline(business.id);
                    await ref.read(shopkeeperDashboardProvider.notifier).refreshDashboard(business.id);
                  },
                  child: Text(l10n.t('sync_now')),
                ),
            ],
          ),
        ),
      );
    }

    // 2. Missing yesterday data alert (only once business has started uploading data)
    if (data.recentDays.isNotEmpty) {
      final now = DateTime.now();
      final yesterday = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1));
      final hasYesterday = data.recentDays.any(
        (final d) =>
            d.summaryDate.year == yesterday.year &&
            d.summaryDate.month == yesterday.month &&
            d.summaryDate.day == yesterday.day &&
            d.totalOrders > 0,
      );
      if (!hasYesterday) {
        banners.add(
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.info.withValues(alpha: 0.30)),
            ),
            child: Row(
              children: [
                const Icon(Icons.event_note_outlined, color: AppColors.info, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.t('missing_yesterday'),
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                  ),
                ),
                if (business != null)
                  TextButton(
                    onPressed: () => _showUploadDailyFileDialog(business.id),
                    child: Text(l10n.t('upload')),
                  ),
              ],
            ),
          ),
        );
      }
    }

    // 3. Neutral revenue anomaly alert (drop >= 10% vs previous equal period)
    final growth = data.monthlyAnalytics.revenueGrowthPercent;
    if (data.previousMonthAnalytics.netSalesPaise > 0 && growth <= -10.0) {
      banners.add(
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.danger.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.danger.withValues(alpha: 0.30)),
          ),
          child: Row(
            children: [
              const Icon(Icons.trending_down_rounded, color: AppColors.danger, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Net revenue is down ${growth.abs().toStringAsFixed(1)}% vs the previous period. Check Insights & Daily Notes for context.',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                ),
              ),
              TextButton(
                onPressed: () => context.go('/shopkeeper/insights'),
                child: Text(l10n.t('insights')),
              ),
            ],
          ),
        ),
      );
    }

    return banners;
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
                    final aspect = constraints.maxWidth < 450 ? 1.3 : 1.75;
                    return GridView.count(
                      crossAxisCount: cols,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: aspect,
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
    final isEmpty = data.todaySummary.totalOrders == 0 &&
        data.monthlyAnalytics.totalOrders == 0 &&
        data.recentDays.isEmpty;

    return LayoutBuilder(
      builder: (final ctx, final constraints) {
        final isWide = constraints.maxWidth >= AppDimensions.mobileBreakpoint;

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
                  ..._buildStatusBanners(context, business, data),
                  _buildHeroSummary(context, business, data),
                  const SizedBox(height: 12),

                  if (isEmpty) ...[
                    _buildQuickActions(context, business, data),
                    const SizedBox(height: AppDimensions.spacingLg),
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
                    ),
                  ] else ...[
                    _buildTodaySummaryStrip(context, data),
                    const SizedBox(height: AppDimensions.spacingMd),

                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: _buildDailyAnalysisCard(context, data)),
                          const SizedBox(width: AppDimensions.spacingMd),
                          Expanded(flex: 2, child: _buildDailySalesPieSection(context, data)),
                        ],
                      )
                    else ...[
                      _buildDailyAnalysisCard(context, data),
                      const SizedBox(height: AppDimensions.spacingMd),
                      _buildDailySalesPieSection(context, data),
                    ],

                    const SizedBox(height: AppDimensions.spacingMd),
                    _buildQuickActions(context, business, data),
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
    final ownerName = business?.ownerName?.trim() ?? '';
    final ownerKicker = ownerName.isNotEmpty
        ? 'WELCOME, ${ownerName.toUpperCase()}'
        : 'OWNER COMMAND CENTER';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (business?.logoUrl != null && business!.logoUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                business.logoUrl!,
                width: 48,
                height: 48,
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
                Text(
                  ownerKicker,
                  style: AppTextStyles.kicker.copyWith(
                    color: isDark ? AppColors.primaryTealLight : AppColors.primaryTealDark,
                    fontSize: 9.5,
                    letterSpacing: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  business?.businessName ?? 'Your Business',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 21,
                    letterSpacing: -0.4,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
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
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        '${business?.categoryDisplay ?? 'Business'} • Synced ${_formatRelativeTime(data.todaySummary.calculatedAt)}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 11.5,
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
          if (business != null)
            InkWell(
              onTap: () => _showUploadDailyFileDialog(business.id),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: theme.colorScheme.onSurface,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      AppLocalizations.of(context).t('upload'),
                      style: AppTextStyles.labelMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(width: 6),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, size: 22),
            tooltip: AppLocalizations.of(context).t('notifications'),
            onPressed: () => _showNotificationsSheet(context),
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

    final primaryAmount = CurrencyFormatter.formatPaise(
      isMonth ? monthly.monthlyRevenuePaise : today.netSalesPaise,
      showDecimals: false,
    );
    final dayGrowth = prevMonth.dailySalesAveragePaise > 0
        ? ((today.netSalesPaise - prevMonth.dailySalesAveragePaise) /
            prevMonth.dailySalesAveragePaise *
            100)
        : null;

    final l10n = AppLocalizations.of(context);
    return VyaparHeroCard(
      kicker: isMonth ? l10n.t('net_revenue_mtd') : l10n.t('net_revenue_today'),
      primaryValue: primaryAmount,
      subtitle: isMonth
          ? '${monthly.totalOrders} verified orders'
          : '${today.totalOrders} orders on ${today.summaryDate.day} ${_monthName(today.summaryDate.month)}',
      growthPercent: isMonth
          ? (prevMonth.monthlyRevenuePaise > 0 ? monthly.revenueGrowthPercent : null)
          : dayGrowth,
      growthLabel: isMonth ? 'vs last mo' : 'vs avg day',
      trailingAction: VyaparSegmentedControl<_HeroPeriodMode>(
        items: const [_HeroPeriodMode.latestDay, _HeroPeriodMode.monthToDate],
        selected: _heroMode,
        labelBuilder: (final mode) => mode == _HeroPeriodMode.latestDay ? 'Day' : 'Month',
        onChanged: (final mode) => setState(() => _heroMode = mode),
      ),
      breakdownItems: [
        (
          label: l10n.t('gross_sales'),
          value: CurrencyFormatter.formatPaise(
            isMonth ? monthly.grossSalesPaise : today.totalSalesPaise,
            showDecimals: false,
          ),
        ),
        (
          label: l10n.t('discounts'),
          value: CurrencyFormatter.formatPaise(
            isMonth ? monthly.totalDiscountsPaise : today.totalDiscountsPaise,
            showDecimals: false,
          ),
        ),
        (
          label: l10n.t('avg_order'),
          value: CurrencyFormatter.formatPaise(
            isMonth ? monthly.averageOrderValuePaise : today.averageOrderValuePaise,
            showDecimals: false,
          ),
        ),
      ],
    );
  }

  Widget _buildTodaySummaryStrip(
    final BuildContext context,
    final DashboardDataModel data,
  ) {
    final theme = Theme.of(context);
    final today = data.todaySummary;

    Widget buildMiniTile(final String label, final String value) {
      return Expanded(
        child: VyaparSurface(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          borderRadius: AppDimensions.radiusMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: AppTextStyles.numberHeadline.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }

    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        buildMiniTile(
          l10n.t('todays_sales'),
          CurrencyFormatter.formatPaise(today.netSalesPaise, showDecimals: false),
        ),
        const SizedBox(width: 10),
        buildMiniTile(l10n.t('todays_orders'), today.totalOrders.toString()),
        const SizedBox(width: 10),
        buildMiniTile(
          l10n.t('todays_aov'),
          CurrencyFormatter.formatPaise(today.averageOrderValuePaise, showDecimals: false),
        ),
      ],
    );
  }

  Widget _buildDailyAnalysisCard(
    final BuildContext context,
    final DashboardDataModel data,
  ) {
    final theme = Theme.of(context);
    final t = data.todaySummary;
    final aov = t.totalOrders > 0 ? t.netSalesPaise ~/ t.totalOrders : 0;
    final dateIso = t.summaryDate.toIso8601String().split('T').first;

    return VyaparSurface(
      topAccentColor: AppColors.primaryTeal,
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
                      AppLocalizations.of(context).t('daily_analysis'),
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Day-end reconciliation • $dateIso',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () => context.go('/shopkeeper/daily-analytics?date=$dateIso'),
                icon: const Icon(Icons.open_in_new_rounded, size: 15),
                label: const Text('Full Day'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              _dailyReconPill(context, 'Gross', CurrencyFormatter.formatPaise(t.totalSalesPaise, showDecimals: false), theme.colorScheme.onSurface),
              _dailyReconPill(context, 'Discounts', '− ${CurrencyFormatter.formatPaise(t.totalDiscountsPaise, showDecimals: false)}', AppColors.warning),
              _dailyReconPill(context, 'Refunds', '− ${CurrencyFormatter.formatPaise(t.totalRefundsPaise, showDecimals: false)}', AppColors.danger),
              _dailyReconPill(context, 'Net Sales', CurrencyFormatter.formatPaise(t.netSalesPaise, showDecimals: false), AppColors.success),
              _dailyReconPill(context, 'Orders', '${t.totalOrders}', AppColors.primaryTeal),
              _dailyReconPill(context, 'AOV', CurrencyFormatter.formatPaise(aov, showDecimals: false), AppColors.info),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.go('/shopkeeper/data-sheet'),
                  icon: const Icon(Icons.grid_on_rounded, size: 16),
                  label: const Text('Update Sheet'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => context.go('/shopkeeper/business-journey'),
                  icon: const Icon(Icons.trending_up_rounded, size: 16),
                  label: const Text('Revenue Trend'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dailyReconPill(
    final BuildContext context,
    final String label,
    final String value,
    final Color color,
  ) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          Text(value, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }

  Widget _buildQuickActions(
    final BuildContext context,
    final BusinessModel? business,
    final DashboardDataModel data,
  ) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          VyaparActionButton(
            label: l10n.t('data_sheet'),
            icon: Icons.table_chart_outlined,
            primary: true,
            onPressed: () => context.go('/shopkeeper/data-sheet'),
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          VyaparActionButton(
            label: l10n.t('target_graph'),
            icon: Icons.track_changes_rounded,
            onPressed: () => context.go('/shopkeeper/targets'),
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          VyaparActionButton(
            label: l10n.t('daily_analysis'),
            icon: Icons.insights_rounded,
            onPressed: () => context.go('/shopkeeper/daily-analytics'),
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          VyaparActionButton(
            label: l10n.t('business_journey'),
            icon: Icons.timeline_rounded,
            onPressed: () => context.go('/shopkeeper/business-journey'),
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          VyaparActionButton(
            label: 'Add Day Comment',
            icon: Icons.edit_note_rounded,
            onPressed: business == null
                ? null
                : () => _showAddDailyNoteDialog(business.id, data.todaySummary.summaryDate),
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          VyaparActionButton(
            label: 'Request Data Update',
            icon: Icons.sync_alt_rounded,
            onPressed: business == null
                ? null
                : () => _showRequestDataUpdateDialog(business.id, data.todaySummary.summaryDate),
          ),
        ],
      ),
    );
  }

  // ignore: unused_element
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

  // ignore: unused_element
  Widget _buildRevenueChart(final BuildContext context, final DashboardDataModel data) {
    final theme = Theme.of(context);
    final recentDays = data.recentDays;
    final sortedBySales = [...recentDays]
      ..sort((final a, final b) => b.netSalesPaise.compareTo(a.netSalesPaise));
    final peakDay = sortedBySales.isNotEmpty ? sortedBySales.first : null;
    final lowDay = sortedBySales.length >= 2 ? sortedBySales.last : null;

    double? trendPct;
    if (recentDays.length >= 4) {
      final mid = recentDays.length ~/ 2;
      final firstHalf = recentDays.take(mid).fold<int>(0, (final s, final d) => s + d.netSalesPaise) / mid;
      final secondHalf = recentDays.skip(mid).fold<int>(0, (final s, final d) => s + d.netSalesPaise) /
          (recentDays.length - mid);
      if (firstHalf > 0) {
        trendPct = ((secondHalf - firstHalf) / firstHalf) * 100;
      }
    }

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
                      AppLocalizations.of(context).t('revenue_trend'),
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Last ${recentDays.length} active days',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (trendPct != null)
                VyaparDeltaChip(percent: trendPct, label: 'trend')
              else
                VyaparStatusBadge(
                  label: CurrencyFormatter.formatPaiseCompact(data.monthlyAnalytics.monthlyRevenuePaise),
                  color: AppColors.primaryTeal,
                ),
            ],
          ),
          if (peakDay != null) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                VyaparStatusBadge(
                  label:
                      'Peak: ${_shortWeekday(peakDay.summaryDate.weekday)} ${peakDay.summaryDate.day}/${peakDay.summaryDate.month} • ${CurrencyFormatter.formatPaise(peakDay.netSalesPaise, showDecimals: false)}',
                  color: AppColors.success,
                ),
                if (lowDay != null)
                  VyaparStatusBadge(
                    label:
                        'Low: ${_shortWeekday(lowDay.summaryDate.weekday)} ${lowDay.summaryDate.day}/${lowDay.summaryDate.month} • ${CurrencyFormatter.formatPaise(lowDay.netSalesPaise, showDecimals: false)}',
                    color: AppColors.warning,
                  ),
              ],
            ),
          ],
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
              height: 205,
              gradientStartColor: AppColors.primaryTeal,
              gradientEndColor: AppColors.primaryTeal.withValues(alpha: 0.0),
            ),
        ],
      ),
    );
  }

  Widget _buildDailySalesPieSection(final BuildContext context, final DashboardDataModel data) {
    final theme = Theme.of(context);
    final paymentData = data.monthlyAnalytics.paymentMethodBreakdown;
    final today = data.todaySummary;
    final dailyBreakdown = <String, int>{
      if (today.netSalesPaise > 0) 'Net Sales': today.netSalesPaise,
      if (today.totalDiscountsPaise > 0) 'Discounts': today.totalDiscountsPaise,
      if (today.totalRefundsPaise > 0) 'Refunds': today.totalRefundsPaise,
    };
    final mixData = paymentData.isNotEmpty ? paymentData : dailyBreakdown;
    final entries = mixData.entries.where((final e) => e.value > 0).toList()
      ..sort((final a, final b) => b.value.compareTo(a.value));
    final total = entries.fold<int>(0, (final s, final e) => s + e.value);
    const segmentColors = [
      AppColors.primaryTeal,
      AppColors.warning,
      AppColors.accentIndigo,
      AppColors.info,
      AppColors.accentViolet,
    ];

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  paymentData.isNotEmpty
                      ? AppLocalizations.of(context).t('payment_mix')
                      : 'Daily Mix (${today.summaryDate.day}/${today.summaryDate.month})',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              InkWell(
                onTap: () => context.go('/shopkeeper/analytics'),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Analytics',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.primaryTeal,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.primaryTeal),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (entries.isEmpty || total <= 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: Text('No payment breakdown available.')),
            )
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              child: SizedBox(
                height: 12,
                child: Row(
                  children: [
                    for (int i = 0; i < entries.length; i++) ...[
                      if (i > 0) const SizedBox(width: 3),
                      Expanded(
                        flex: entries[i].value,
                        child: Container(
                          color: segmentColors[i % segmentColors.length],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 16,
              runSpacing: 10,
              children: [
                for (int i = 0; i < entries.length; i++)
                  _PaymentMixLegendItem(
                    color: segmentColors[i % segmentColors.length],
                    label: entries[i].key.toUpperCase(),
                    percent: (entries[i].value / total) * 100,
                    amountText: CurrencyFormatter.formatPaiseCompact(entries[i].value),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWeekdayBarChart(final BuildContext context, final DashboardDataModel data) {
    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VyaparSectionHeader(
            kicker: 'Weekly Rhythm',
            title: AppLocalizations.of(context).t('revenue_by_weekday'),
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
    final highlights = <String>[
      ...data.highlights.highlights,
      ..._extraHighlights,
    ];
    final theme = Theme.of(context);

    return VyaparSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VyaparSectionHeader(
            kicker: 'Automated Observations',
            title: AppLocalizations.of(context).t('business_highlights'),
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
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primaryTealLight.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryTeal.withValues(alpha: 0.16),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'V',
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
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
                final noteDate = selectedDate.toIso8601String().split('T').first;
                try {
                  await Supabase.instance.client.from('daily_notes').upsert({
                    'business_id': businessId,
                    'user_id': userId,
                    'note_date': noteDate,
                    'note_type': 'update_request',
                    'comment': formatted,
                    'updated_at': DateTime.now().toIso8601String(),
                  }, onConflict: 'business_id,note_date,note_type');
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
                final noteDate = selectedDate.toIso8601String().split('T').first;
                try {
                  await Supabase.instance.client.from('daily_notes').upsert({
                    'business_id': businessId,
                    'user_id': userId,
                    'note_date': noteDate,
                    'note_type': 'owner_comment',
                    'comment': text,
                    'updated_at': DateTime.now().toIso8601String(),
                  }, onConflict: 'business_id,note_date,note_type');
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

                        final isOnline = ref.read(connectivityProvider).valueOrNull ?? true;
                        final client = Supabase.instance.client;
                        var queuedOffline = 0;

                        for (final entry in dailyAgg.entries) {
                          final dateStr = entry.key;
                          final m = entry.value;
                          final grossPaise = m['gross']!;
                          final orders = m['orders']!;
                          final discPaise = m['disc']!;
                          final refundPaise = m['refund']!;
                          final cust = m['cust']! >= 0 ? m['cust'] : null;

                          if (!isOnline) {
                            await OfflineSyncService.enqueueDailySummary({
                              'business_id': businessId,
                              'p_summary_date': dateStr,
                              'p_total_sales_paise': grossPaise,
                              'p_total_orders': orders,
                              'p_total_discounts_paise': discPaise,
                              'p_total_refunds_paise': refundPaise,
                              'p_total_customers': cust,
                            });
                            queuedOffline++;
                            continue;
                          }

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
                        }

                        final imported = dailyAgg.length;
                        if (queuedOffline > 0) {
                          final pending = await OfflineSyncService.getPendingCount(businessId);
                          if (mounted) setState(() => _pendingOfflineCount = pending);
                        } else {
                          await ref.read(shopkeeperDashboardProvider.notifier).refreshDashboard(businessId);
                        }
                        if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                queuedOffline > 0
                                    ? 'Saved $queuedOffline day(s) offline — will sync when reconnected.'
                                    : 'Uploaded $imported day(s) & updated all dashboard graphs!',
                              ),
                              backgroundColor: queuedOffline > 0 ? AppColors.warning : AppColors.success,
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

  String _shortWeekday(final int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[(weekday - 1).clamp(0, 6)];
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

class _PaymentMixLegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final double percent;
  final String amountText;

  const _PaymentMixLegendItem({
    required this.color,
    required this.label,
    required this.percent,
    required this.amountText,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.labelMedium.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '${percent.toStringAsFixed(0)}% • $amountText',
          style: AppTextStyles.bodySmall.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontFeatures: AppTextStyles.tabularFeatures,
          ),
        ),
      ],
    );
  }
}
