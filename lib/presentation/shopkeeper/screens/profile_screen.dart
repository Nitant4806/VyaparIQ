import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../data/models/analytics_model.dart';
import '../../../../data/models/business_model.dart';
import '../../../../data/models/subscription_model.dart';
import '../../../../data/models/user_model.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/providers/shopkeeper_providers.dart';
import '../../../../presentation/shared/widgets/chart_widgets.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  List<DailySummaryModel> _monthlyDays = [];
  bool _isLoadingMonthly = false;
  String? _loadedBusinessId;
  String? _qrLoadedForBusinessId;
  String? _qrToken;
  Map<String, dynamic>? _customerStats;
  bool _loadingQr = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) async {
      await ref.read(profileProvider.notifier).loadProfile();
      final bizId = ref.read(profileProvider).valueOrNull?.business.id;
      if (bizId != null) {
        await _loadMonthlySummary(bizId, fallbackToLatest: true);
      }
    });
  }

  Future<void> _loadMonthlySummary(final String businessId, {final bool fallbackToLatest = false}) async {
    setState(() {
      _isLoadingMonthly = true;
      _loadedBusinessId = businessId;
    });
    final txRepo = ref.read(transactionRepositoryProvider);
    final monthStart = DateTime(_selectedMonth.year, _selectedMonth.month);
    final monthEnd = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);
    final res = await txRepo.getDailySummaries(businessId: businessId, startDate: monthStart, endDate: monthEnd);
    var days = res.fold((final _) => <DailySummaryModel>[], (final d) => d);

    if (days.isEmpty && fallbackToLatest) {
      final recentRes = await txRepo.getDailySummaries(
        businessId: businessId,
        startDate: DateTime.now().subtract(const Duration(days: 120)),
        endDate: DateTime.now(),
      );
      final recent = recentRes.fold((final _) => <DailySummaryModel>[], (final d) => d);
      if (recent.isNotEmpty) {
        final latest = recent.last.summaryDate;
        _selectedMonth = DateTime(latest.year, latest.month);
        days = recent.where((final d) => d.summaryDate.year == latest.year && d.summaryDate.month == latest.month).toList();
      }
    }

    if (mounted) {
      setState(() {
        _monthlyDays = days;
        _isLoadingMonthly = false;
      });
    }
  }

  @override
  Widget build(final BuildContext context) {
    final profileState = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).t('profile')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/shopkeeper/home'),
        ),
      ),
      body: profileState.when(
        data: (final state) => _buildProfile(context, state),
        loading: _buildLoadingState,
        error: (final error, final stack) => ErrorBanner(
          message: 'Failed to load profile: $error',
          onRetry: () => ref.read(profileProvider.notifier).loadProfile(),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      children: [
        SkeletonLoader(width: double.infinity, height: 200, borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
        const SizedBox(height: AppDimensions.spacingMd),
        SkeletonLoader(width: double.infinity, height: 150, borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
        const SizedBox(height: AppDimensions.spacingMd),
        SkeletonLoader(width: double.infinity, height: 100, borderRadius: BorderRadius.circular(AppDimensions.radiusMd)),
      ],
    );
  }

  Widget _buildProfile(final BuildContext context, final ProfileState state) {
    final user = state.user;
    final business = state.business;
    final subscription = state.subscription;

    return RefreshIndicator(
      onRefresh: () => ref.read(profileProvider.notifier).loadProfile(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // User Profile Card
                _buildUserProfileCard(context, user),

                const SizedBox(height: AppDimensions.spacingMd),

                // Insights & Recommendations (moved into Account)
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x1F16A6A1),
                      child: Icon(Icons.lightbulb_rounded, color: AppColors.primaryTeal),
                    ),
                    title: Text(
                      AppLocalizations.of(context).t('insights_recommendations'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text('Diagnostics, hypotheses & action tracker'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.go('/shopkeeper/insights'),
                  ),
                ),

                const SizedBox(height: AppDimensions.spacingLg),

                // Business Profile Card
                _buildBusinessProfileCard(context, business),

                const SizedBox(height: AppDimensions.spacingLg),

                // QR Customer Check-In & Retention Card
                _buildQrCheckInCard(context, business),

                const SizedBox(height: AppDimensions.spacingLg),

                // Monthly Summary (Day-Wise Chart & Numbers)
                _buildMonthlyDayWiseSummaryCard(context, business),

                const SizedBox(height: AppDimensions.spacingLg),

                // Subscription Card & Request Plan
                if (subscription != null)
                  _buildSubscriptionCard(context, subscription, business.id)
                else
                  _buildNoSubscriptionCard(context, business.id),

                const SizedBox(height: AppDimensions.spacingLg),

                // Account Settings
                _buildAccountSettings(context),

                const SizedBox(height: AppDimensions.spacingLg),

                // Support & Legal
                _buildSupportSection(context),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserProfileCard(final BuildContext context, final UserModel user) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.primaryTeal,
                  child: Text(
                    user.initials,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.role.capitalize,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (user.email != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.email, size: 14, color: theme.colorScheme.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Text(
                              user.email!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppDimensions.spacingMd),
            
            Divider(color: theme.colorScheme.outlineVariant),
            
            const SizedBox(height: AppDimensions.spacingMd),
            
            Row(
              children: [
                Expanded(
                  child: _InfoItem(
                    icon: Icons.phone,
                    label: 'Phone',
                    value: user.phone ?? 'Not set',
                  ),
                ),
                Expanded(
                  child: _InfoItem(
                    icon: Icons.calendar_today,
                    label: 'Member Since',
                    value: _formatDate(user.createdAt),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppDimensions.spacingMd),
            
            OutlinedButton.icon(
              onPressed: _showEditProfileDialog,
              icon: const Icon(Icons.edit, size: 18),
              label: const Text('Edit Profile'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadQrStats(final String businessId) async {
    if (_loadingQr || _qrLoadedForBusinessId == businessId) return;
    _loadingQr = true;
    _qrLoadedForBusinessId = businessId;
    try {
      final client = Supabase.instance.client;
      final biz = await client
          .from('businesses')
          .select('qr_token')
          .eq('id', businessId)
          .maybeSingle();
      final token = biz?['qr_token']?.toString();
      Map<String, dynamic>? stats;
      try {
        final now = DateTime.now();
        final start = now.subtract(const Duration(days: 30)).toIso8601String().split('T').first;
        final end = now.toIso8601String().split('T').first;
        final raw = await client.rpc(
          'get_customer_analytics_rpc',
          params: {
            'p_business_id': businessId,
            'p_start_date': start,
            'p_end_date': end,
          },
        );
        if (raw is Map<String, dynamic>) stats = raw;
      } catch (_) {}
      if (mounted) {
        setState(() {
          _qrToken = token;
          _customerStats = stats;
        });
      }
    } catch (_) {
      // Safe fallback when Supabase isn't initialized (widget tests)
    } finally {
      _loadingQr = false;
    }
  }

  Widget _buildQrCheckInCard(final BuildContext context, final BusinessModel business) {
    final theme = Theme.of(context);
    if (_qrLoadedForBusinessId != business.id && !_loadingQr) {
      WidgetsBinding.instance.addPostFrameCallback((final _) => _loadQrStats(business.id));
    }
    final checkInUrl = _qrToken != null && _qrToken!.isNotEmpty
        ? 'https://vyapariq-qr.hedambanitant.workers.dev/?token=$_qrToken&api=https://vthsreyxteqmkzdnfbnj.supabase.co/functions/v1/qr-checkin'
        : null;
    final newCount = (_customerStats?['new_customers'] as num?)?.toInt() ?? 0;
    final retCount = (_customerStats?['returning_customers'] as num?)?.toInt() ?? 0;
    final anonCount = (_customerStats?['anonymous_visits'] as num?)?.toInt() ?? 0;
    final repeatRate = (_customerStats?['repeat_purchase_rate'] as num?)?.toDouble() ?? 0.0;
    final avgRating = (_customerStats?['average_rating'] as num?)?.toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.qr_code_2_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'QR Customer Check-In (30d)',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                if (avgRating != null)
                  Chip(
                    avatar: const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                    label: Text(avgRating.toStringAsFixed(1)),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildMiniStat('New', '$newCount')),
                Expanded(child: _buildMiniStat('Returning', '$retCount')),
                Expanded(child: _buildMiniStat('Guest', '$anonCount')),
                Expanded(child: _buildMiniStat('Repeat', '${repeatRate.toStringAsFixed(0)}%')),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              checkInUrl ?? 'QR token will appear once the Phase 2 migration is active.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            if (checkInUrl != null) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: checkInUrl));
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('QR check-in link copied to clipboard.'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy, size: 16),
                    label: const Text('Copy Link'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => context.go('/shopkeeper/customers'),
                    icon: const Icon(Icons.people_outline_rounded, size: 16),
                    label: const Text('Customer CRM'),
                  ),
                  TextButton.icon(
                    onPressed: () => _confirmRotateQr(context, business.id),
                    icon: const Icon(Icons.refresh_rounded, size: 16, color: AppColors.warning),
                    label: const Text('Rotate QR', style: TextStyle(color: AppColors.warning)),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmRotateQr(final BuildContext context, final String businessId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (final dialogCtx) => AlertDialog(
        title: const Text('Rotate QR Check-In Code?'),
        content: const Text(
          'Rotating issues a new QR link and immediately invalidates the old printed QR poster. Use this if a poster was copied or misused.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.warning),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Rotate QR'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      final res = await Supabase.instance.client.rpc(
        'rotate_business_qr_token_rpc',
        params: {'p_business_id': businessId},
      );
      if (res is Map<String, dynamic> && res['qr_token'] is String && mounted) {
        setState(() {
          _qrToken = res['qr_token'] as String;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('New QR code issued. Remember to reprint your counter poster.'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not rotate QR code: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  Widget _buildMiniStat(final String label, final String value) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }

  Widget _buildBusinessProfileCard(final BuildContext context, final BusinessModel business) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.business, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Business Profile', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context).t('edit_business'),
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _showEditBusinessProfileDialog(business),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            
            if (business.logoUrl != null && business.logoUrl!.isNotEmpty)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  child: CachedNetworkImage(
                    imageUrl: business.logoUrl!,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    placeholder: (final _, final __) => Container(
                      width: 120,
                      height: 120,
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                    errorWidget: (final _, final __, final ___) => Container(
                      width: 120,
                      height: 120,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Icon(Icons.business, size: 48, color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                ),
              )
            else
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTeal.withValues( alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                  child: Center(
                    child: Text(
                      business.businessName.isNotEmpty ? business.businessName[0].toUpperCase() : '?',
                      style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.primaryTeal),
                    ),
                  ),
                ),
              ),
            
            const SizedBox(height: AppDimensions.spacingMd),
            
            Center(
              child: Text(
                business.businessName,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            
            const SizedBox(height: AppDimensions.spacingMd),
            
            Divider(color: theme.colorScheme.outlineVariant),
            
            const SizedBox(height: AppDimensions.spacingMd),
            
            _buildBusinessInfoRow('Category', business.categoryDisplay),
            _buildBusinessInfoRow('Address', business.displayAddress),
            _buildBusinessInfoRow('Currency', business.currency),
            _buildBusinessInfoRow('Timezone', business.timezone),
            _buildBusinessInfoRow('Status', business.statusDisplay),
            _buildBusinessInfoRow('Created', _formatDate(business.createdAt)),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessInfoRow(final String label, final String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }

  Widget _buildMonthlyDayWiseSummaryCard(final BuildContext context, final BusinessModel business) {
    final theme = Theme.of(context);
    if (_loadedBusinessId != business.id && !_isLoadingMonthly) {
      WidgetsBinding.instance.addPostFrameCallback((final _) => _loadMonthlySummary(business.id, fallbackToLatest: true));
    }

    final totalRevenue = _monthlyDays.fold<int>(0, (final s, final d) => s + d.netSalesPaise);
    final totalOrders = _monthlyDays.fold<int>(0, (final s, final d) => s + d.totalOrders);
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final monthLabel = '${months[_selectedMonth.month - 1]} ${_selectedMonth.year}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Monthly Summary (Day-Wise)', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    setState(() => _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1));
                    _loadMonthlySummary(business.id);
                  },
                ),
                Text(monthLabel, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    setState(() => _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1));
                    _loadMonthlySummary(business.id);
                  },
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Row(
              children: [
                Expanded(
                  child: _InfoItem(
                    icon: Icons.currency_rupee,
                    label: 'Month Net Sales',
                    value: CurrencyFormatter.formatPaise(totalRevenue, showDecimals: false),
                  ),
                ),
                Expanded(
                  child: _InfoItem(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Month Orders',
                    value: totalOrders.toString(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            if (_isLoadingMonthly)
              const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
            else if (_monthlyDays.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text('No daily records for $monthLabel.', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              )
            else ...[
              BarChartWidget(
                data: {
                  for (final d in _monthlyDays) '${d.summaryDate.day}': d.netSalesPaise,
                },
                title: '',
                height: 180,
                barColor: AppColors.primaryTeal,
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              const Divider(),
              ..._monthlyDays.reversed.map((final d) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 72,
                      child: Text(
                        '${d.summaryDate.day} ${months[d.summaryDate.month - 1]}',
                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(
                      child: Text('${d.totalOrders} orders', style: theme.textTheme.bodySmall),
                    ),
                    Text(
                      CurrencyFormatter.formatPaise(d.netSalesPaise, showDecimals: false),
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: AppColors.success),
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

  Widget _buildNoSubscriptionCard(final BuildContext context, final String businessId) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Subscription & Purchases', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('No active plan yet. Choose a VyaparIQ plan to unlock full reports.', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _showRequestPlanDialog(businessId),
              icon: const Icon(Icons.workspace_premium_outlined),
              label: const Text('Request Plan Change'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionCard(final BuildContext context, final SubscriptionModel subscription, final String businessId) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.card_membership, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('Subscription', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: subscription.isActive ? AppColors.success.withValues( alpha: 0.1) : AppColors.danger.withValues( alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                  child: Text(
                    subscription.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: subscription.isActive ? AppColors.success : AppColors.danger,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            
            Row(
              children: [
                Expanded(
                  child: _InfoItem(
                    icon: Icons.star,
                    label: 'Plan',
                    value: subscription.planDisplay,
                  ),
                ),
                Expanded(
                  child: _InfoItem(
                    icon: Icons.currency_rupee,
                    label: 'Price',
                    value: subscription.formattedPrice,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppDimensions.spacingMd),
            
            _buildSubscriptionProgress(subscription),
            
            const SizedBox(height: AppDimensions.spacingMd),
            
            Row(
              children: [
                Expanded(
                  child: _InfoItem(
                    icon: Icons.calendar_today,
                    label: 'Started',
                    value: _formatDate(subscription.startDate),
                  ),
                ),
                Expanded(
                  child: _InfoItem(
                    icon: Icons.event,
                    label: 'Ends',
                    value: _formatDate(subscription.endDate),
                  ),
                ),
              ],
            ),
            
            if (subscription.daysRemaining >= 0) ...[
              const SizedBox(height: AppDimensions.spacingMd),
              Row(
                children: [
                  Icon(
                    subscription.daysRemaining <= 7 ? Icons.warning : Icons.info,
                    size: 16,
                    color: subscription.daysRemaining <= 7 ? AppColors.warning : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    subscription.daysRemaining <= 0
                        ? 'Subscription expired'
                        : subscription.daysRemaining <= 7
                            ? '${subscription.daysRemaining} days remaining - Renew soon!'
                            : '${subscription.daysRemaining} days remaining',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: subscription.daysRemaining <= 7 ? AppColors.warning : theme.colorScheme.onSurfaceVariant,
                      fontWeight: subscription.daysRemaining <= 7 ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppDimensions.spacingMd),
            FilledButton.icon(
              onPressed: () => _showRequestPlanDialog(businessId),
              icon: const Icon(Icons.workspace_premium_outlined),
              label: const Text('Request Plan Change'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRequestPlanDialog(final String businessId) async {
    var selectedPlan = 'growth';
    final plans = {
      'starter': 'Starter — ₹999 / month (Basic Daily & Monthly Reports)',
      'growth': 'Growth — ₹2,499 / month (Full Analytics + Recommendations)',
      'premium': 'Premium — ₹4,999 / month (Multi-branch + Priority Analyst)',
    };

    await showDialog<void>(
      context: context,
      builder: (final dialogContext) => StatefulBuilder(
        builder: (final ctx, final setDialogState) => AlertDialog(
          title: const Text('Request Plan Change'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Subscriptions are activated offline by your VyaparIQ Admin (no in-app payment processing). Select a plan to notify Admin:',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              ...plans.entries.map((final entry) {
                return RadioListTile<String>(
                  value: entry.key,
                  groupValue: selectedPlan,
                  title: Text(entry.value, style: Theme.of(ctx).textTheme.bodyMedium),
                  onChanged: (final val) {
                    if (val != null) setDialogState(() => selectedPlan = val);
                  },
                );
              }),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final userId = Supabase.instance.client.auth.currentUser?.id;
                if (userId == null) return;
                final todayStr = DateTime.now().toIso8601String().split('T').first;
                try {
                  await Supabase.instance.client.from('daily_notes').upsert({
                    'business_id': businessId,
                    'user_id': userId,
                    'note_date': todayStr,
                    'comment': '[Plan Change Request] Requested ${selectedPlan.capitalize} plan (${plans[selectedPlan]}).',
                    'updated_at': DateTime.now().toIso8601String(),
                  }, onConflict: 'business_id,note_date');
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Requested ${selectedPlan.capitalize} plan! VyaparIQ Admin will follow up.'),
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

  Widget _buildSubscriptionProgress(final SubscriptionModel subscription) {
    final theme = Theme.of(context);
    final progress = subscription.progressPercent.clamp(0.0, 100.0);
    final isActive = subscription.isActive;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Period Progress', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
            Text('${progress.toStringAsFixed(0)}%', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: theme.colorScheme.primary)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress / 100,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(
              isActive ? AppColors.primaryTeal : AppColors.danger,
            ),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildAccountSettings(final BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.lock, color: theme.colorScheme.primary),
            title: const Text('Change Password'),
            subtitle: const Text('Update your login password'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showChangePasswordDialog,
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            leading: Icon(Icons.language, color: theme.colorScheme.primary),
            title: const Text('Language'),
            subtitle: Text(_languageDisplay(ref.watch(localeProvider).languageCode)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showLanguageDialog,
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            leading: Icon(Icons.brightness_6_outlined, color: theme.colorScheme.primary),
            title: const Text('Appearance'),
            subtitle: Text(ref.watch(themeModeProvider).name.capitalize),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showThemeDialog,
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            leading: Icon(Icons.download_outlined, color: theme.colorScheme.primary),
            title: Text(AppLocalizations.of(context).t('export_my_data')),
            subtitle: Text(AppLocalizations.of(context).t('export_my_data_sub')),
            trailing: const Icon(Icons.chevron_right),
            onTap: _exportMyBusinessData,
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            leading: Icon(Icons.privacy_tip, color: theme.colorScheme.primary),
            title: const Text('Privacy & Data'),
            subtitle: const Text('DPDP Act 2023 & tenant isolation details'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showDialog<void>(
                context: context,
                builder: (final ctx) => AlertDialog(
                  title: const Text('Privacy & Data Protection'),
                  content: const Text(
                    'Your business data is isolated in PostgreSQL using Row-Level Security (RLS). '
                    'Only your account and authorized VyaparIQ administrators can view your analytics. '
                    'VyaparIQ never sells or shares client data with third parties or external AI APIs.',
                  ),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
                ),
              );
            },
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.danger),
            title: const Text('Logout', style: TextStyle(color: AppColors.danger)),
            subtitle: const Text('Sign out of your account'),
            onTap: _showLogoutConfirmation,
          ),
        ],
      ),
    );
  }

  Widget _buildSupportSection(final BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.help, color: theme.colorScheme.primary),
            title: const Text('Help & Support'),
            subtitle: const Text('Contact support or view FAQs'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Support center coming soon')),
              );
            },
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            leading: Icon(Icons.article, color: theme.colorScheme.primary),
            title: const Text('Terms of Service'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Terms of Service coming soon')),
              );
            },
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            leading: Icon(Icons.policy, color: theme.colorScheme.primary),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Privacy Policy coming soon')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _InfoItem({required final IconData icon, required final String label, required final String value}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 2),
        Text(value, style: theme.textTheme.bodyMedium),
      ],
    );
  }

  Future<void> _showEditBusinessProfileDialog(final BusinessModel business) async {
    final nameController = TextEditingController(text: business.businessName);
    final addressController = TextEditingController(text: business.address ?? '');
    final cityController = TextEditingController(text: business.city ?? '');
    final stateController = TextEditingController(text: business.state ?? '');
    final hoursController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (final dialogCtx) => AlertDialog(
        title: Text(AppLocalizations.of(context).t('edit_business')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Business Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: cityController,
                decoration: const InputDecoration(labelText: 'City'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stateController,
                decoration: const InputDecoration(labelText: 'State'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hoursController,
                decoration: const InputDecoration(
                  labelText: 'Opening Hours (optional)',
                  hintText: 'e.g., 10:00 AM - 10:00 PM',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final updates = <String, dynamic>{
                if (nameController.text.trim().isNotEmpty)
                  'business_name': nameController.text.trim(),
                'address': addressController.text.trim(),
                'city': cityController.text.trim(),
                'state': stateController.text.trim(),
                if (hoursController.text.trim().isNotEmpty)
                  'opening_hours': {'summary': hoursController.text.trim()},
              };
              try {
                final res = await ref
                    .read(businessRepositoryProvider)
                    .updateBusiness(business.id, updates);
                res.fold(
                  (final failure) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to update business: ${failure.message}'),
                          backgroundColor: AppColors.danger,
                        ),
                      );
                    }
                  },
                  (final refreshed) {
                    ref.read(selectedBusinessProvider.notifier).state = refreshed;
                    if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Business profile updated.'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                );
              } on Exception catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to update business: $e'),
                      backgroundColor: AppColors.danger,
                    ),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportMyBusinessData() async {
    final business = ref.read(selectedBusinessProvider);
    if (business == null) return;
    try {
      final client = Supabase.instance.client;
      final summaries = await client
          .from('daily_summaries')
          .select()
          .eq('business_id', business.id)
          .order('summary_date', ascending: false)
          .limit(365);
      final notes = await client
          .from('daily_notes')
          .select()
          .eq('business_id', business.id)
          .order('note_date', ascending: false)
          .limit(365);
      final payload = const JsonEncoder.withIndent('  ').convert({
        'exported_at': DateTime.now().toIso8601String(),
        'business': business.toJson(),
        'daily_summaries': summaries,
        'daily_notes': notes,
      });
      await Clipboard.setData(ClipboardData(text: payload));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Business data JSON copied to clipboard (DPDP export).'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: ref.read(profileProvider).value?.user.fullName ?? '');
    final phoneController = TextEditingController(text: ref.read(profileProvider).value?.user.phone ?? '');

    showDialog(
      context: context,
      builder: (final context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Phone', prefixText: '+91 '),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final result = await ref.read(profileProvider.notifier).updateProfile(
                fullName: nameController.text.isEmpty ? null : nameController.text,
                phone: phoneController.text.isEmpty ? null : phoneController.text,
              );
              result.fold(
                (final failure) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.message), backgroundColor: AppColors.danger)),
                (final _) => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated'), backgroundColor: AppColors.success)),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  String _languageDisplay(final String code) {
    switch (code) {
      case 'hi':
        return 'हिंदी (Hindi)';
      case 'gu':
        return 'ગુજરાતી (Gujarati)';
      default:
        return 'English';
    }
  }

  void _showLanguageDialog() {
    final current = ref.read(localeProvider).languageCode;
    showDialog<void>(
      context: context,
      builder: (final ctx) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              value: 'en',
              groupValue: current,
              title: const Text('English'),
              onChanged: (final v) {
                if (v != null) ref.read(localeProvider.notifier).setLocale(Locale(v));
                Navigator.pop(ctx);
              },
            ),
            RadioListTile<String>(
              value: 'hi',
              groupValue: current,
              title: const Text('हिंदी (Hindi)'),
              onChanged: (final v) {
                if (v != null) ref.read(localeProvider.notifier).setLocale(Locale(v));
                Navigator.pop(ctx);
              },
            ),
            RadioListTile<String>(
              value: 'gu',
              groupValue: current,
              title: const Text('ગુજરાતી (Gujarati)'),
              onChanged: (final v) {
                if (v != null) ref.read(localeProvider.notifier).setLocale(Locale(v));
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeDialog() {
    final current = ref.read(themeModeProvider);
    showDialog<void>(
      context: context,
      builder: (final ctx) => AlertDialog(
        title: const Text('Appearance'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ThemeMode.values.map((final mode) {
            return RadioListTile<ThemeMode>(
              value: mode,
              groupValue: current,
              title: Text(mode.name.capitalize),
              onChanged: (final v) {
                if (v != null) ref.read(themeModeProvider.notifier).setThemeMode(v);
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showChangePasswordDialog() {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (final context) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: currentController,
              decoration: const InputDecoration(labelText: 'Current Password'),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: newController,
              decoration: const InputDecoration(labelText: 'New Password'),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: confirmController,
              decoration: const InputDecoration(labelText: 'Confirm New Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final newPassword = newController.text.trim();
              if (newPassword.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password must be at least 6 characters'), backgroundColor: AppColors.danger),
                );
                return;
              }
              if (newPassword != confirmController.text.trim()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Passwords do not match'), backgroundColor: AppColors.danger),
                );
                return;
              }
              final result = await ref.read(authRepositoryProvider).updatePassword(newPassword);
              if (!context.mounted) return;
              Navigator.pop(context);
              result.fold(
                (final failure) => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed: ${failure.message}'), backgroundColor: AppColors.danger),
                ),
                (final _) => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password updated successfully'), backgroundColor: AppColors.success),
                ),
              );
            },
            child: const Text('Change Password'),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await ref.read(authStateProvider.notifier).signOut();
              ref.read(selectedBusinessProvider.notifier).state = null;
              if (mounted) {
                context.go('/auth/login');
              }
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  String _formatDate(final DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}