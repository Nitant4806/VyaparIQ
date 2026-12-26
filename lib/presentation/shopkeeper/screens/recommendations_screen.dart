import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/dimensions.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/providers/shopkeeper_providers.dart';
import '../../../../presentation/shared/widgets/common_components.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';
import '../widgets/recommendation_action_bar.dart';

class RecommendationsScreen extends ConsumerStatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  ConsumerState<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends ConsumerState<RecommendationsScreen> {
  String _filterStatus = 'all';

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
      await ref.read(recommendationsProvider.notifier).loadRecommendations(business!.id);
    }
  }

  @override
  Widget build(final BuildContext context) {
    final business = ref.watch(selectedBusinessProvider);
    final recommendationsState = ref.watch(recommendationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommendations'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/shopkeeper/home'),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (final value) => setState(() => _filterStatus = value),
            itemBuilder: (final context) => [
              const PopupMenuItem(value: 'all', child: Text('All')),
              const PopupMenuItem(value: 'proposed', child: Text('Proposed')),
              const PopupMenuItem(value: 'approved', child: Text('Approved')),
              const PopupMenuItem(value: 'in_progress', child: Text('In Progress')),
              const PopupMenuItem(value: 'completed', child: Text('Completed')),
              const PopupMenuItem(value: 'evaluated', child: Text('Evaluated')),
              const PopupMenuItem(value: 'cancelled', child: Text('Cancelled')),
            ],
            child: Chip(
              label: Text(_filterStatus.capitalize),
              avatar: const Icon(Icons.filter_list, size: 16),
              onDeleted: () => setState(() => _filterStatus = 'all'),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (business != null) {
                ref.read(recommendationsProvider.notifier).loadRecommendations(business.id);
              }
            },
          ),
        ],
      ),
      body: business == null
          ? const EmptyState(title: 'No Business Selected', message: 'Please select a business')
          : recommendationsState.when(
              data: (final state) => _buildRecommendationsList(context, state),
              loading: _buildLoadingState,
              error: (final error, final stack) => ErrorBanner(
                message: 'Failed to load recommendations: $error',
                onRetry: () {
                  ref.read(recommendationsProvider.notifier).loadRecommendations(business.id);
                },
              ),
            ),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      children: List.generate(10, (final _) => Padding(
        padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
        child: SkeletonLoader(
          width: double.infinity,
          height: 120,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        ),
      )),
    );
  }

  Widget _buildRecommendationsList(final BuildContext context, final RecommendationsState state) {
    var recommendations = state.recommendations;

    if (_filterStatus != 'all') {
      recommendations = recommendations.where((final r) => r.status == _filterStatus).toList();
    }

    if (recommendations.isEmpty) {
      return EmptyState(
        title: _filterStatus != 'all' ? 'No ${_filterStatus.capitalize} Recommendations' : 'No Recommendations',
        message: _filterStatus != 'all'
            ? 'Try changing the filter or check back later'
            : 'Actionable recommendations will appear here when your admin publishes them',
        icon: Icons.recommend_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final business = ref.read(selectedBusinessProvider);
        if (business != null) {
          await ref.read(recommendationsProvider.notifier).loadRecommendations(business.id);
        }
      },
      child: ListView.separated(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        itemCount: recommendations.length,
        separatorBuilder: (final _, final __) => const SizedBox(height: AppDimensions.spacingMd),
        itemBuilder: (final context, final index) {
          final rec = recommendations[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RecommendationCard(
                title: rec.title,
                description: rec.description,
                priority: rec.priority,
                status: rec.status,
                successMetric: rec.successMetric,
                startDate: rec.startDate,
                endDate: rec.endDate,
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: RecommendationActionBar(recommendation: rec),
              ),
            ],
          );
        },
      ),
    );
  }
}