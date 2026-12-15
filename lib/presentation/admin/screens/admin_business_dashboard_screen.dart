import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models/business_model.dart';
import '../../providers/admin_providers.dart';
import '../../providers/app_providers.dart';
import '../../providers/shopkeeper_providers.dart';
import '../../shopkeeper/screens/home_dashboard.dart';

/// Displays the full Shopkeeper Dashboard for any client business selected by the Admin.
class AdminBusinessDashboardScreen extends ConsumerStatefulWidget {
  final String businessId;

  const AdminBusinessDashboardScreen({super.key, required this.businessId});

  @override
  ConsumerState<AdminBusinessDashboardScreen> createState() =>
      _AdminBusinessDashboardScreenState();
}

class _AdminBusinessDashboardScreenState
    extends ConsumerState<AdminBusinessDashboardScreen> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) => _initBusiness());
  }

  Future<void> _initBusiness() async {
    var businesses = ref.read(businessManagementProvider).valueOrNull ?? [];
    if (businesses.isEmpty) {
      await ref.read(businessManagementProvider.notifier).loadBusinesses();
      businesses = ref.read(businessManagementProvider).valueOrNull ?? [];
    }
    BusinessModel? match =
        businesses.where((final b) => b.id == widget.businessId).firstOrNull;
    if (match == null) {
      final res = await ref.read(businessRepositoryProvider).getBusinessById(widget.businessId);
      res.fold((final _) {}, (final b) => match = b);
    }
    if (match != null) {
      ref.read(selectedBusinessProvider.notifier).state = match;
    }
    await ref.read(shopkeeperDashboardProvider.notifier).refreshDashboard(widget.businessId);
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(final BuildContext context) {
    final business = ref.watch(selectedBusinessProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('${business?.businessName ?? 'Business'} — Shopkeeper View'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin/businesses'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file),
            tooltip: 'Upload Data',
            onPressed: () => context.go('/admin/businesses/${widget.businessId}/data-upload'),
          ),
          IconButton(
            icon: const Icon(Icons.assessment),
            tooltip: 'Manage Reports',
            onPressed: () => context.go('/admin/businesses/${widget.businessId}/reports'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Dashboard',
            onPressed: () => ref
                .read(shopkeeperDashboardProvider.notifier)
                .refreshDashboard(widget.businessId),
          ),
        ],
      ),
      body: _ready
          ? const HomeDashboardScreen()
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
