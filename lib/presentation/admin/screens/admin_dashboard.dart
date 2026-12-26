import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../data/models/business_model.dart';
import '../../../../data/models/import_model.dart';
import '../../../../presentation/providers/admin_providers.dart';
import '../../../../presentation/shared/widgets/common_components.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/kpi_card.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';
import '../../../../presentation/shared/widgets/vyapar_components.dart';
import '../widgets/admin_business_search_bar.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  String _searchCategory = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      ref.read(adminDashboardProvider.notifier).loadDashboardData();
      ref.read(businessManagementProvider.notifier).loadBusinesses();
    });
  }

  @override
  Widget build(final BuildContext context) {
    final dashboardState = ref.watch(adminDashboardProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(adminDashboardProvider.notifier).loadDashboardData();
          },
          child: dashboardState.when(
            data: (final data) => _buildDashboard(context, data),
            loading: _buildLoadingState,
            error: (final error, final stack) => ErrorBanner(
              message: 'Failed to load dashboard: $error',
              onRetry: () => ref.read(adminDashboardProvider.notifier).loadDashboardData(),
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
        const SkeletonLoader(width: double.infinity, height: 120),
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
        const SizedBox(height: AppDimensions.spacingLg),
        const Text('Recent Businesses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: AppDimensions.spacingMd),
        const SkeletonList(itemHeight: 100),
      ],
    );
  }

  Widget _buildDashboard(final BuildContext context, final AdminDashboardData data) {
    return LayoutBuilder(
      builder: (final ctx, final constraints) {
        final isWide = constraints.maxWidth >= AppDimensions.mobileBreakpoint;
        final kpiCols = constraints.maxWidth >= AppDimensions.tabletBreakpoint ? 4 : 2;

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
                  VyaparSectionHeader(
                    kicker: 'Control Centre',
                    title: 'Admin Overview',
                    subtitle: 'Multi-tenant client operations, imports, and report publishing',
                    trailing: VyaparActionButton(
                      label: 'Add Business',
                      icon: Icons.add_business_rounded,
                      primary: true,
                      onPressed: () => context.go('/admin/businesses/create'),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),

                  AdminBusinessSearchBar(
                    businesses: ref.watch(businessManagementProvider).valueOrNull ?? data.recentBusinesses,
                    selectedType: _searchCategory,
                    searchQuery: _searchQuery,
                    showResultsDropdown: true,
                    onTypeChanged: (final type) => setState(() => _searchCategory = type),
                    onSearchChanged: (final q) => setState(() => _searchQuery = q),
                    onBusinessSelected: (final business) => _showBusinessActions(context, business),
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),

                  VyaparHeroCard(
                    kicker: 'Platform Status',
                    primaryValue: '${data.activeClients} / ${data.totalClients} Active',
                    subtitle: 'Registered client businesses across Gujarat & India',
                    breakdownItems: [
                      (label: 'MRR', value: '₹${(data.mrrPaise / 100).toStringAsFixed(0)}'),
                      (label: 'Churn', value: '${data.churnRatePercent.toStringAsFixed(1)}%'),
                      (label: '7d Compliance', value: '${data.complianceRatePercent.toStringAsFixed(0)}%'),
                      (label: 'Failed Imports', value: data.failedImports.toString()),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),

                  _buildResponsiveAdminKpis(context, data, kpiCols),

                  if (data.categoryBreakdown.isNotEmpty) ...[
                    const SizedBox(height: AppDimensions.spacingMd),
                    VyaparSurface(
                      padding: const EdgeInsets.all(14),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'PORTFOLIO MIX',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          ...data.categoryBreakdown.entries.map(
                            (final e) => VyaparStatusBadge(
                              label: '${e.key.toUpperCase()} · ${e.value}',
                              color: AppColors.primaryTeal,
                              icon: Icons.storefront_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (data.dataHealthRows.isNotEmpty) ...[
                    const SizedBox(height: AppDimensions.spacingLg),
                    const VyaparSectionHeader(
                      kicker: 'Data Health (Last 7 Days)',
                      title: 'Client Upload Compliance',
                      subtitle: 'Businesses needing reminders appear at the top',
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    ...data.dataHealthRows.take(6).map((final h) {
                      final color = h.daysUploaded7d >= 5
                          ? AppColors.success
                          : (h.daysUploaded7d >= 1 ? AppColors.warning : AppColors.danger);
                      return VyaparSurface(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        topAccentColor: color,
                        onTap: () => context.go('/admin/businesses/${h.businessId}/data-upload'),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    h.businessName,
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    '${h.category.toUpperCase()} • Last sync: ${h.lastSummaryDate ?? 'None'}'
                                    '${h.failedImportsCount > 0 ? ' • ${h.failedImportsCount} failed' : ''}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            VyaparStatusBadge(
                              label: '${h.daysUploaded7d}/7d',
                              color: color,
                            ),
                          ],
                        ),
                      );
                    }),
                  ],

                  if (data.recentImports.isNotEmpty) ...[
                    const SizedBox(height: AppDimensions.spacingLg),
                    VyaparSectionHeader(
                      kicker: 'Ingestion Pipeline',
                      title: 'Latest Data Uploads',
                      trailing: data.failedImports > 0
                          ? VyaparStatusBadge(
                              label: '${data.failedImports} failed',
                              color: AppColors.danger,
                            )
                          : const VyaparStatusBadge(
                              label: 'Healthy',
                              color: AppColors.success,
                            ),
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    ...data.recentImports.take(3).map(
                      (final imp) => VyaparSurface(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        topAccentColor: imp.isFailed ? AppColors.danger : AppColors.success,
                        child: Row(
                          children: [
                            Icon(
                              imp.isFailed ? Icons.error_outline : Icons.check_circle_outline,
                              color: imp.isFailed ? AppColors.danger : AppColors.success,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    imp.fileName,
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${imp.importTypeDisplay} • ${imp.successCount}/${imp.rowCount} rows',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            VyaparStatusBadge(
                              label: imp.statusDisplay,
                              color: imp.isFailed ? AppColors.danger : AppColors.success,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: AppDimensions.spacingLg),
                  _buildRecentBusinesses(context, data),
                  const SizedBox(height: AppDimensions.spacingLg),
                  _buildQuickActions(context),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildResponsiveAdminKpis(final BuildContext context, final AdminDashboardData data, final int columns) {
    final kpis = [
      KPICardModel(
        key: 'total_clients',
        label: 'Total Clients',
        value: data.totalClients.toString(),
        icon: Icons.storefront_outlined,
        iconColor: AppColors.info,
      ),
      KPICardModel(
        key: 'active_clients',
        label: 'Active Clients',
        value: data.activeClients.toString(),
        comparisonValue: '${data.inactiveClients} inactive',
        growthPercent: data.totalClients > 0 ? (data.activeClients / data.totalClients * 100) : 0,
        trend: 'up',
        icon: Icons.verified_outlined,
        iconColor: AppColors.success,
      ),
      KPICardModel(
        key: 'reports_published',
        label: 'Reports Published',
        value: data.reportsPublished.toString(),
        icon: Icons.description_outlined,
        iconColor: AppColors.primaryTeal,
      ),
      KPICardModel(
        key: 'pending_reports',
        label: 'Pending Reports',
        value: data.pendingReports.toString(),
        icon: Icons.pending_actions_outlined,
        iconColor: AppColors.warning,
      ),
    ];

    return LayoutBuilder(
      builder: (final ctx, final box) {
        const gap = 12.0;
        final itemWidth = (box.maxWidth - (gap * (columns - 1))) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: kpis.map((final kpi) => SizedBox(width: itemWidth, child: KPICard.fromModel(kpi))).toList(),
        );
      },
    );
  }

  Widget _buildRecentBusinesses(final BuildContext context, final AdminDashboardData data) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Businesses',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => context.go('/admin/businesses'),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        data.recentBusinesses.isEmpty
            ? EmptyState(
                title: 'No Businesses Yet',
                message: 'Start by adding your first business',
                action: FilledButton.icon(
                  onPressed: () => context.go('/admin/businesses/create'),
                  icon: const Icon(Icons.add_business),
                  label: const Text('Add Business'),
                ),
              )
            : Column(
                children: data.recentBusinesses.asMap().entries.map((final entry) {
                  final index = entry.key;
                  final business = entry.value;
                  return Column(
                    children: [
                      BusinessCard(
                        business: business,
                        onTap: () => _showBusinessActions(context, business),
                        onEdit: () => _showBusinessActions(context, business),
                      ),
                      if (index < data.recentBusinesses.length - 1)
                        const SizedBox(height: AppDimensions.spacingSm),
                    ],
                  );
                }).toList(),
              ),
      ],
    );
  }

  Widget _buildQuickActions(final BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Icons.upload,
                label: 'Upload Data',
                color: AppColors.primaryTeal,
                onTap: () => _navigateForBusinessAction(context, 'data-upload', 'Upload Data'),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.assessment,
                label: 'Generate Reports',
                color: AppColors.warning,
                onTap: () => _navigateForBusinessAction(context, 'reports', 'Generate Reports'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Icons.history,
                label: 'Import History',
                color: AppColors.info,
                onTap: () => _navigateForBusinessAction(context, 'imports', 'Import History'),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.security,
                label: 'Audit Logs',
                color: AppColors.danger,
                onTap: () => _navigateForBusinessAction(context, 'audit-logs', 'Audit Logs'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _navigateForBusinessAction(
    final BuildContext context,
    final String routeSuffix,
    final String actionLabel,
  ) async {
    var businesses = ref.read(businessManagementProvider).valueOrNull ?? [];
    if (businesses.isEmpty) {
      await ref.read(businessManagementProvider.notifier).loadBusinesses();
      businesses = ref.read(businessManagementProvider).valueOrNull ?? [];
    }

    if (!context.mounted) return;
    if (businesses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Create a business first to open $actionLabel.')),
      );
      context.go('/admin/businesses/create');
      return;
    }

    if (businesses.length == 1) {
      context.go('/admin/businesses/${businesses.first.id}/$routeSuffix');
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (final sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Select Business for $actionLabel',
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Divider(height: 1),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: businesses.length,
                itemBuilder: (final _, final index) {
                  final b = businesses[index];
                  return ListTile(
                    leading: const Icon(Icons.storefront_outlined),
                    title: Text(b.businessName),
                    subtitle: Text(b.category.toUpperCase()),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.go('/admin/businesses/${b.id}/$routeSuffix');
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBusinessActions(final BuildContext context, final BusinessModel business) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (final context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.visibility),
              title: const Text('View Dashboard'),
              onTap: () {
                Navigator.pop(context);
                context.go('/admin/businesses/${business.id}/dashboard');
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_note),
              title: const Text('Data Editor'),
              onTap: () {
                Navigator.pop(context);
                context.go('/admin/businesses/${business.id}/data-editor');
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Business'),
              onTap: () {
                Navigator.pop(context);
                _showEditBusinessDialog(this.context, business);
              },
            ),
            ListTile(
              leading: const Icon(Icons.upload),
              title: const Text('Upload Data'),
              onTap: () {
                Navigator.pop(context);
                context.go('/admin/businesses/${business.id}/data-upload');
              },
            ),
            ListTile(
              leading: const Icon(Icons.assessment),
              title: const Text('Manage Reports'),
              onTap: () {
                Navigator.pop(context);
                context.go('/admin/businesses/${business.id}/reports');
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Import History'),
              onTap: () {
                Navigator.pop(context);
                context.go('/admin/businesses/${business.id}/imports');
              },
            ),
            ListTile(
              leading: const Icon(Icons.security),
              title: const Text('Audit Logs'),
              onTap: () {
                Navigator.pop(context);
                context.go('/admin/businesses/${business.id}/audit-logs');
              },
            ),
            if (business.isActive)
              ListTile(
                leading: const Icon(Icons.pause_circle, color: Colors.orange),
                title: const Text('Deactivate'),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDeactivate(context, business);
                },
              )
            else
              ListTile(
                leading: const Icon(Icons.play_circle, color: Colors.green),
                title: const Text('Activate'),
                onTap: () {
                  Navigator.pop(context);
                  _confirmActivate(context, business);
                },
              ),
          ],
        ),
        ),
      ),
    );
  }

  void _showEditBusinessDialog(final BuildContext context, final BusinessModel business) {
    final nameController = TextEditingController(text: business.businessName);
    var selectedCategory = business.category;
    final cityController = TextEditingController(text: business.city ?? '');
    final stateController = TextEditingController(text: business.state ?? '');

    showDialog<void>(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        title: const Text('Edit Business'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Business Name'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  const DropdownMenuItem(value: 'restaurant', child: Text('Restaurant')),
                  const DropdownMenuItem(value: 'cafe', child: Text('Café')),
                  const DropdownMenuItem(value: 'salon', child: Text('Salon')),
                  if (!const {'restaurant', 'cafe', 'salon'}.contains(business.category.toLowerCase()))
                    DropdownMenuItem(
                      value: business.category,
                      child: Text('${business.category.toUpperCase()} (Legacy)'),
                    ),
                ],
                onChanged: (final value) {
                  if (value != null) selectedCategory = value;
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: cityController,
                decoration: const InputDecoration(labelText: 'City'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: stateController,
                decoration: const InputDecoration(labelText: 'State'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await ref.read(businessManagementProvider.notifier).updateBusiness(business.id, {
                'business_name': nameController.text.trim(),
                'category': selectedCategory,
                'city': cityController.text.trim(),
                'state': stateController.text.trim(),
              });
              await ref.read(adminDashboardProvider.notifier).loadDashboardData();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDeactivate(final BuildContext context, final BusinessModel business) {
    showDialog(
      context: context,
      builder: (final context) => AlertDialog(
        title: const Text('Deactivate Business'),
        content: Text('Are you sure you want to deactivate "${business.businessName}"? The owner will not be able to access their dashboard.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(businessManagementProvider.notifier).deactivateBusiness(business.id);
              ref.read(adminDashboardProvider.notifier).loadDashboardData();
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
  }

  void _confirmActivate(final BuildContext context, final BusinessModel business) {
    showDialog(
      context: context,
      builder: (final context) => AlertDialog(
        title: const Text('Activate Business'),
        content: Text('Are you sure you want to activate "${business.businessName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(businessManagementProvider.notifier).activateBusiness(business.id);
              ref.read(adminDashboardProvider.notifier).loadDashboardData();
            },
            child: const Text('Activate'),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return VyaparSurface(
      onTap: onTap,
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, size: 24, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}