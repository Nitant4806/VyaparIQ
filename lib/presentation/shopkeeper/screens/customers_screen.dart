import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../presentation/providers/app_providers.dart';
import '../../../presentation/shared/widgets/error_states.dart';
import '../../../presentation/shared/widgets/loading_states.dart';
import '../../../presentation/shared/widgets/vyapar_components.dart';

/// Privacy-safe Customer Intelligence & CRM view shared across
/// Restaurants, Cafés, and Salons. Never exposes raw customer phone numbers.
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  bool _isLoading = true;
  bool _rpcPendingMigration = false;
  String? _error;
  String _selectedSegment = 'all';
  String _searchQuery = '';
  int _windowDays = 90;

  Map<String, dynamic> _summary = const {};
  List<Map<String, dynamic>> _customers = const [];
  List<Map<String, dynamic>> _feedback = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) => _loadData());
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
      _rpcPendingMigration = false;
    });

    var business = ref.read(selectedBusinessProvider);
    if (business == null) {
      final res = await ref.read(businessRepositoryProvider).getCurrentUserBusiness();
      res.fold((final _) {}, (final b) {
        business = b;
        ref.read(selectedBusinessProvider.notifier).state = b;
      });
    }

    if (business == null) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    try {
      final res = await Supabase.instance.client.rpc(
        'get_customer_crm_rpc',
        params: {
          'p_business_id': business!.id,
          'p_days': _windowDays,
          'p_limit': 100,
        },
      );

      if (res is Map<String, dynamic>) {
        if (mounted) {
          setState(() {
            _summary = Map<String, dynamic>.from(
              (res['summary'] as Map?) ?? const {},
            );
            _customers = (res['customers'] as List? ?? const [])
                .whereType<Map<dynamic, dynamic>>()
                .map(Map<String, dynamic>.from)
                .toList();
            _feedback = (res['recent_feedback'] as List? ?? const [])
                .whereType<Map<dynamic, dynamic>>()
                .map(Map<String, dynamic>.from)
                .toList();
            _isLoading = false;
          });
        }
        return;
      }
      if (mounted) {
        setState(() => _isLoading = false);
      }
    } on PostgrestException catch (e) {
      if (mounted) {
        final isMissingRpc = e.code == 'PGRST202' || e.code == '42883';
        setState(() {
          _rpcPendingMigration = isMissingRpc;
          _error = isMissingRpc ? null : e.message;
          _isLoading = false;
        });
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  List<Map<String, dynamic>> get _filteredCustomers {
    final q = _searchQuery.trim().toLowerCase();
    return _customers.where((final c) {
      final matchesSegment =
          _selectedSegment == 'all' || (c['segment']?.toString() ?? '') == _selectedSegment;
      final label = (c['display_label']?.toString() ?? '').toLowerCase();
      final matchesQuery = q.isEmpty || label.contains(q);
      return matchesSegment && matchesQuery;
    }).toList();
  }

  @override
  Widget build(final BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final business = ref.watch(selectedBusinessProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.t('customer_intelligence')),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'Time window',
            initialValue: _windowDays,
            onSelected: (final days) {
              setState(() => _windowDays = days);
              _loadData();
            },
            itemBuilder: (final _) => const [
              PopupMenuItem(value: 30, child: Text('Last 30 days')),
              PopupMenuItem(value: 90, child: Text('Last 90 days')),
              PopupMenuItem(value: 180, child: Text('Last 180 days')),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Center(
                child: Text(
                  '${_windowDays}d',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryTeal,
                      ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: business == null
          ? const EmptyState(
              title: 'No Business Selected',
              message: 'Please select a business to view customer intelligence.',
            )
          : _isLoading
              ? _buildLoading()
              : _rpcPendingMigration
                  ? _buildMigrationNotice(context)
                  : _error != null
                      ? ErrorBanner(
                          message: 'Could not load customer intelligence: $_error',
                          onRetry: _loadData,
                        )
                      : _buildBody(context, l10n),
    );
  }

  Widget _buildLoading() {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      children: List.generate(
        5,
        (final _) => Padding(
          padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
          child: SkeletonLoader(
            width: double.infinity,
            height: 92,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          ),
        ),
      ),
    );
  }

  Widget _buildMigrationNotice(final BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        child: VyaparSurface(
          topAccentColor: AppColors.warning,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.qr_code_2_rounded, size: 42, color: AppColors.primaryTeal),
              const SizedBox(height: 12),
              Text(
                'Customer CRM Setup Pending',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Apply the latest Customer CRM SQL migration on Supabase to unlock repeat-visit segments, at-risk alerts, and feedback tracking.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => context.go('/shopkeeper/profile'),
                icon: const Icon(Icons.qr_code_rounded),
                label: const Text('Open QR Check-In Card'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(final BuildContext context, final AppLocalizations l10n) {
    final theme = Theme.of(context);
    final identifiedTotal = (_summary['identified_total'] as num?)?.toInt() ?? 0;
    final returningTotal = (_summary['returning_total'] as num?)?.toInt() ?? 0;
    final new30d = (_summary['new_30d'] as num?)?.toInt() ?? 0;
    final frequentCount = (_summary['frequent_count'] as num?)?.toInt() ?? 0;
    final atRiskCount = (_summary['at_risk_count'] as num?)?.toInt() ?? 0;
    final inactiveCount = (_summary['inactive_count'] as num?)?.toInt() ?? 0;
    final repeatRate = (_summary['repeat_rate_pct'] as num?)?.toDouble() ?? 0;
    final anonVisits = (_summary['anonymous_visits_30d'] as num?)?.toInt() ?? 0;
    final totalVisits = (_summary['total_visits_30d'] as num?)?.toInt() ?? 0;
    final avgRating = (_summary['avg_rating_30d'] as num?)?.toDouble();
    final ratingCount = (_summary['rating_count_30d'] as num?)?.toInt() ?? 0;
    final unidentifiedPct = totalVisits > 0 ? (anonVisits / totalVisits) * 100 : 0.0;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: ListView(
            padding: const EdgeInsets.all(AppDimensions.spacingMd),
            children: [
              // Transparency note (never count anonymous bills as new customers)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_user_outlined, size: 18, color: AppColors.primaryTeal),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        totalVisits > 0
                            ? 'Data completeness: ${unidentifiedPct.toStringAsFixed(0)}% of customer visits ($anonVisits of $totalVisits in 30d) are unidentified guests and are never counted as new customers. Raw phone numbers stay hidden.'
                            : 'Privacy-safe view: raw customer phone numbers are hidden. Anonymous QR scans/visits are tracked separately and never counted as new customers.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),

              // KPI Grid
              GridView.count(
                crossAxisCount: MediaQuery.sizeOf(context).width >= 720 ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.45,
                children: [
                  _MiniKpiTile(
                    label: l10n.t('identified_customers'),
                    value: '$identifiedTotal',
                    subtitle: '+$new30d new (30d)',
                    color: AppColors.primaryTeal,
                    icon: Icons.people_outline_rounded,
                  ),
                  _MiniKpiTile(
                    label: l10n.t('repeat_rate'),
                    value: '${repeatRate.toStringAsFixed(1)}%',
                    subtitle: '$returningTotal returning',
                    color: AppColors.success,
                    icon: Icons.repeat_rounded,
                  ),
                  _MiniKpiTile(
                    label: l10n.t('avg_rating'),
                    value: avgRating != null ? avgRating.toStringAsFixed(1) : '—',
                    subtitle: '$ratingCount reviews (30d)',
                    color: AppColors.warning,
                    icon: Icons.star_rounded,
                  ),
                  _MiniKpiTile(
                    label: l10n.t('anonymous_visits'),
                    value: '$anonVisits',
                    subtitle: 'of $totalVisits total (30d)',
                    color: AppColors.accentViolet,
                    icon: Icons.qr_code_scanner_rounded,
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingLg),

              // Segment Filter Chips
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Customer Segments',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  TextButton.icon(
                    onPressed: () => context.go('/shopkeeper/profile'),
                    icon: const Icon(Icons.qr_code_2_rounded, size: 16),
                    label: const Text('QR Link'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                onChanged: (final v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  hintText: 'Search customer label (e.g. Guest #A1B2)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _SegmentChip(
                      label: 'All ($identifiedTotal)',
                      selected: _selectedSegment == 'all',
                      onTap: () => setState(() => _selectedSegment = 'all'),
                    ),
                    _SegmentChip(
                      label: 'Frequent ($frequentCount)',
                      selected: _selectedSegment == 'frequent',
                      color: AppColors.success,
                      onTap: () => setState(() => _selectedSegment = 'frequent'),
                    ),
                    _SegmentChip(
                      label: 'New ($new30d)',
                      selected: _selectedSegment == 'new',
                      color: AppColors.primaryTeal,
                      onTap: () => setState(() => _selectedSegment = 'new'),
                    ),
                    _SegmentChip(
                      label: 'At-Risk ($atRiskCount)',
                      selected: _selectedSegment == 'at_risk',
                      color: AppColors.warning,
                      onTap: () => setState(() => _selectedSegment = 'at_risk'),
                    ),
                    _SegmentChip(
                      label: 'Inactive ($inactiveCount)',
                      selected: _selectedSegment == 'inactive',
                      color: AppColors.danger,
                      onTap: () => setState(() => _selectedSegment = 'inactive'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              if (_filteredCustomers.isEmpty)
                VyaparSurface(
                  child: Column(
                    children: [
                      const Icon(Icons.groups_2_outlined, size: 36, color: AppColors.textTertiaryLight),
                      const SizedBox(height: 8),
                      Text(
                        identifiedTotal == 0
                            ? 'No identified customers yet'
                            : 'No customers in this segment',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        identifiedTotal == 0
                            ? 'Share your QR check-in page at the billing counter so customers can voluntarily check in and leave feedback.'
                            : 'Try selecting another segment filter above.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                )
              else
                ..._filteredCustomers.map((final c) => _CustomerTile(customer: c)),

              const SizedBox(height: AppDimensions.spacingLg),
              Text(
                l10n.t('recent_feedback'),
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (_feedback.isEmpty)
                VyaparSurface(
                  child: Text(
                    'No customer ratings or comments recorded in the last $_windowDays days.',
                    style: theme.textTheme.bodySmall,
                  ),
                )
              else
                ..._feedback.map((final fb) => _FeedbackTile(feedback: fb)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniKpiTile extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _MiniKpiTile({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return VyaparSurface(
      topAccentColor: color,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          Text(
            subtitle,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SegmentChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;

  const _SegmentChip({
    required this.label,
    required this.selected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(final BuildContext context) {
    final activeColor = color ?? AppColors.primaryTeal;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: activeColor.withValues(alpha: 0.16),
        checkmarkColor: activeColor,
        labelStyle: TextStyle(
          color: selected ? activeColor : theme.colorScheme.onSurface,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
        side: BorderSide(
          color: selected ? activeColor.withValues(alpha: 0.6) : theme.colorScheme.outlineVariant,
        ),
        onSelected: (final _) => onTap(),
      ),
    );
  }
}

class _CustomerTile extends StatelessWidget {
  final Map<String, dynamic> customer;

  const _CustomerTile({required this.customer});

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final label = customer['display_label']?.toString() ?? 'Guest';
    final visits = (customer['visit_count'] as num?)?.toInt() ?? 0;
    final daysAgo = (customer['days_since_last_visit'] as num?)?.toInt() ?? 0;
    final segment = customer['segment']?.toString() ?? 'returning';
    final segColor = switch (segment) {
      'frequent' => AppColors.success,
      'new' => AppColors.primaryTeal,
      'at_risk' => AppColors.warning,
      'inactive' => AppColors.danger,
      _ => AppColors.accentViolet,
    };

    final isInactiveAlert = segment == 'inactive' || daysAgo >= 60;
    return VyaparSurface(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      topAccentColor: isInactiveAlert ? AppColors.danger : null,
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: segColor.withValues(alpha: 0.14),
            child: Icon(
              isInactiveAlert ? Icons.warning_amber_rounded : Icons.person_outline_rounded,
              size: 18,
              color: segColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  '$visits confirmed ${visits == 1 ? 'visit' : 'visits'} • Last seen ${daysAgo == 0 ? 'today' : '${daysAgo}d ago'}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          VyaparStatusBadge(
            label: segment.replaceAll('_', ' ').toUpperCase(),
            color: segColor,
          ),
        ],
      ),
    );
  }
}

class _FeedbackTile extends StatelessWidget {
  final Map<String, dynamic> feedback;

  const _FeedbackTile({required this.feedback});

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final rating = (feedback['rating'] as num?)?.toInt() ?? 0;
    final comment = feedback['comment']?.toString() ?? '';
    final isAnon = feedback['is_anonymous'] == true;
    final rawDate = feedback['created_at']?.toString() ?? '';
    final parsedLocal = DateTime.tryParse(rawDate)?.toLocal();
    final shortDate = parsedLocal != null
        ? '${parsedLocal.year}-${parsedLocal.month.toString().padLeft(2, '0')}-${parsedLocal.day.toString().padLeft(2, '0')}'
        : (rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate);

    return VyaparSurface(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  5,
                  (final i) => Icon(
                    i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 16,
                    color: i < rating ? AppColors.warning : AppColors.textTertiaryLight,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              VyaparStatusBadge(
                label: isAnon ? 'ANONYMOUS' : 'IDENTIFIED',
                color: isAnon ? AppColors.textTertiaryLight : AppColors.primaryTeal,
              ),
              const Spacer(),
              Text(
                shortDate,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (comment.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(comment, style: theme.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
