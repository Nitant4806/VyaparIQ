import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../data/models/insight_model.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/providers/shopkeeper_providers.dart';
import '../../../../presentation/shared/widgets/common_components.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';
import '../../../../presentation/shared/widgets/vyapar_components.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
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
      await ref.read(insightsProvider.notifier).loadInsights(business!.id);
      await ref.read(recommendationsProvider.notifier).loadRecommendations(business!.id);
    }
  }

  @override
  Widget build(final BuildContext context) {
    final business = ref.watch(selectedBusinessProvider);
    final insightsState = ref.watch(insightsProvider);
    final recommendationsState = ref.watch(recommendationsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Insights & Recommendations'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/shopkeeper/home'),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _initData,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Insights'),
              Tab(text: 'Recommendations'),
            ],
          ),
        ),
        body: business == null
            ? const EmptyState(title: 'No Business Selected', message: 'Please select a business')
            : TabBarView(
                children: [
                  insightsState.when(
                    data: (final state) => _buildInsightsList(context, state),
                    loading: _buildLoadingState,
                    error: (final error, final stack) => ErrorBanner(
                      message: 'Failed to load insights: $error',
                      onRetry: _initData,
                    ),
                  ),
                  recommendationsState.when(
                    data: (final state) => _buildRecommendationsList(context, state),
                    loading: _buildLoadingState,
                    error: (final error, final stack) => ErrorBanner(
                      message: 'Failed to load recommendations: $error',
                      onRetry: _initData,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      children: List.generate(
        6,
        (final _) => Padding(
          padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
          child: SkeletonLoader(
            width: double.infinity,
            height: 100,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          ),
        ),
      ),
    );
  }

  Widget _buildInsightsList(final BuildContext context, final InsightsState state) {
    final insights = state.insights;

    if (insights.isEmpty) {
      return EmptyState(
        title: 'No Insights Available',
        message: 'Data-driven insights will appear here when your admin publishes them',
        icon: Icons.lightbulb_outline,
        action: FilledButton.icon(
          onPressed: _initData,
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _initData,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppDimensions.spacingMd),
            itemCount: insights.length,
            itemBuilder: (final context, final index) {
              final insight = insights[index];
              return InsightCard(
                title: insight.title,
                description: insight.description,
                evidence: insight.evidence?.toString(),
                confidence: insight.confidence,
                icon: _getInsightIcon(insight.title),
                color: _getInsightColor(insight.confidence),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRecommendationsList(final BuildContext context, final RecommendationsState state) {
    final recs = state.recommendations;
    final theme = Theme.of(context);

    if (recs.isEmpty) {
      return EmptyState(
        title: 'No Recommendations Yet',
        message: 'Evidence-based action items from your Admin will appear here.',
        icon: Icons.recommend_outlined,
        action: FilledButton.icon(
          onPressed: _initData,
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _initData,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppDimensions.spacingMd),
            itemCount: recs.length,
            itemBuilder: (final context, final index) {
              final rec = recs[index];
              final statusColor = _getRecStatusColor(rec.status);
              return VyaparSurface(
                margin: const EdgeInsets.only(bottom: 12),
                topAccentColor: statusColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            rec.title,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 8),
                        VyaparStatusBadge(
                          label: rec.statusDisplay,
                          color: statusColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(rec.description, style: theme.textTheme.bodyMedium),
                    if (rec.proposedAction != null && rec.proposedAction!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Action: ${rec.proposedAction!}',
                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                    if (rec.successMetric != null && rec.successMetric!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Monitor: ${rec.successMetric!}',
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.primaryTeal),
                      ),
                    ],
                    if (rec.outcome != null && rec.outcome!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Measured Outcome: ${rec.outcome!}',
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.success),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Color _getRecStatusColor(final String status) {
    switch (status) {
      case 'completed':
      case 'evaluated':
        return AppColors.success;
      case 'in_progress':
        return AppColors.primaryTeal;
      case 'approved':
        return AppColors.accentViolet;
      case 'cancelled':
        return AppColors.danger;
      default:
        return AppColors.warning;
    }
  }

  IconData _getInsightIcon(final String title) {
    final lowerTitle = title.toLowerCase();
    if (lowerTitle.contains('revenue') || lowerTitle.contains('sales')) return Icons.trending_up;
    if (lowerTitle.contains('customer') || lowerTitle.contains('retention')) return Icons.people;
    if (lowerTitle.contains('product') || lowerTitle.contains('menu')) return Icons.restaurant_menu;
    if (lowerTitle.contains('weekend') || lowerTitle.contains('weekday')) return Icons.calendar_today;
    if (lowerTitle.contains('hour') || lowerTitle.contains('time')) return Icons.access_time;
    if (lowerTitle.contains('cost') || lowerTitle.contains('margin') || lowerTitle.contains('profit')) return Icons.attach_money;
    return Icons.lightbulb;
  }

  Color _getInsightColor(final String? confidence) {
    switch (confidence?.toLowerCase()) {
      case 'high':
        return AppColors.success;
      case 'medium':
        return AppColors.warning;
      case 'low':
        return AppColors.danger;
      default:
        return AppColors.primaryTeal;
    }
  }
}
