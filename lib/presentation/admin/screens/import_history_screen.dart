import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../data/models/import_model.dart';
import '../../../../presentation/providers/admin_providers.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';

class ImportHistoryScreen extends ConsumerStatefulWidget {
  final String businessId;

  const ImportHistoryScreen({super.key, required this.businessId});

  @override
  ConsumerState<ImportHistoryScreen> createState() => _ImportHistoryScreenState();
}

class _ImportHistoryScreenState extends ConsumerState<ImportHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      ref.read(importHistoryProvider(widget.businessId).notifier).loadHistory(widget.businessId, limit: 100);
    });
  }

  @override
  Widget build(final BuildContext context) {
    final historyState = ref.watch(importHistoryProvider(widget.businessId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Import History'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin/businesses'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(importHistoryProvider(widget.businessId).notifier).loadHistory(widget.businessId),
          ),
        ],
      ),
      body: historyState.when(
        data: (final imports) => _buildImportList(context, imports),
        loading: _buildLoadingState,
        error: (final error, final stack) => ErrorBanner(
          message: 'Failed to load import history: $error',
          onRetry: () => ref.read(importHistoryProvider(widget.businessId).notifier).loadHistory(widget.businessId),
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
          height: 100,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        ),
      )),
    );
  }

  Widget _buildImportList(final BuildContext context, final List<DataImportModel> imports) {
    if (imports.isEmpty) {
      return EmptyState(
        title: 'No Import History',
        message: 'Data imports will appear here once you upload files',
        action: FilledButton.icon(
          onPressed: () => context.go('/admin/businesses/${widget.businessId}/data-upload'),
          icon: const Icon(Icons.upload),
          label: const Text('Upload Data'),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      itemCount: imports.length,
      separatorBuilder: (final _, final __) => const SizedBox(height: AppDimensions.spacingSm),
      itemBuilder: (final context, final index) {
        final import = imports[index];
        return _ImportTile(import: import);
      },
    );
  }
}

class _ImportTile extends StatelessWidget {
  final DataImportModel import;

  const _ImportTile({required this.import});

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _getStatusColor();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: statusColor.withValues( alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                  child: Icon(
                    _getImportIcon(),
                    size: 24,
                    color: statusColor,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        import.fileName,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        import.importTypeDisplay,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues( alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                  child: Text(
                    import.statusDisplay,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            
            // Stats Row
            Row(
              children: [
                _StatItem(
                  label: 'Rows',
                  value: import.rowCount.toString(),
                  icon: Icons.table_rows,
                ),
                _StatItem(
                  label: 'Success',
                  value: import.successCount.toString(),
                  icon: Icons.check_circle,
                  color: AppColors.success,
                ),
                _StatItem(
                  label: 'Errors',
                  value: import.errorCount.toString(),
                  icon: Icons.error,
                  color: import.errorCount > 0 ? AppColors.danger : AppColors.success,
                ),
                _StatItem(
                  label: 'Warnings',
                  value: import.warningCount.toString(),
                  icon: Icons.warning,
                  color: import.warningCount > 0 ? AppColors.warning : AppColors.success,
                ),
                if (import.successRate > 0)
                  _StatItem(
                    label: 'Success Rate',
                    value: '${import.successRate.toStringAsFixed(1)}%',
                    icon: Icons.percent,
                    color: AppColors.primaryTeal,
                  ),
              ],
            ),
            
            const SizedBox(height: AppDimensions.spacingMd),
            
            // Date & User
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(
                  'Uploaded ${_formatRelativeTime(import.createdAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (import.completedAt != null) ...[
                  const SizedBox(width: 16),
                  const Icon(Icons.check, size: 16, color: AppColors.success),
                  const SizedBox(width: 4),
                  Text(
                    'Completed ${_formatRelativeTime(import.completedAt!)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                ],
              ],
            ),
            
            // View Details Button
            if (import.status == 'completed' || import.status == 'partial')
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _showImportDetails(context, import),
                  icon: const Icon(Icons.visibility, size: 18),
                  label: const Text('View Details'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showImportDetails(final BuildContext context, final DataImportModel import) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (final context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (final context, final scrollController) => Container(
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Import Details', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailRow(label: 'File Name', value: import.fileName),
                      _DetailRow(label: 'Import Type', value: import.importTypeDisplay),
                      _DetailRow(label: 'Status', value: import.statusDisplay),
                      _DetailRow(label: 'Total Rows', value: import.rowCount.toString()),
                      _DetailRow(label: 'Successful', value: import.successCount.toString()),
                      _DetailRow(label: 'Errors', value: import.errorCount.toString()),
                      _DetailRow(label: 'Warnings', value: import.warningCount.toString()),
                      _DetailRow(label: 'Success Rate', value: '${import.successRate.toStringAsFixed(1)}%'),
                      _DetailRow(label: 'Uploaded', value: _formatDateTime(import.createdAt)),
                      if (import.completedAt != null)
                        _DetailRow(label: 'Completed', value: _formatDateTime(import.completedAt!)),
                      if (import.importMetadata != null) ...[
                        const SizedBox(height: AppDimensions.spacingMd),
                        Text('Metadata', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        ...import.importMetadata!.entries.map((final e) => _DetailRow(label: e.key, value: e.value.toString())),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (import.status) {
      case 'completed': return AppColors.success;
      case 'partial': return AppColors.warning;
      case 'failed': return AppColors.danger;
      case 'processing': return AppColors.info;
      case 'pending': return AppColors.textTertiaryLight;
      default: return AppColors.primaryTeal;
    }
  }

  IconData _getImportIcon() {
    switch (import.importType) {
      case 'sales_transactions': return Icons.receipt_long;
      case 'daily_summary': return Icons.calendar_view_day;
      case 'products': return Icons.inventory;
      case 'expenses': return Icons.payments;
      case 'inventory': return Icons.warehouse;
      case 'customers': return Icons.people;
      case 'services': return Icons.room_service;
      case 'memberships': return Icons.card_membership;
      default: return Icons.upload;
    }
  }

  String _formatRelativeTime(final DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  String _formatDateTime(final DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? theme.colorScheme.primary;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spacingSm),
        decoration: BoxDecoration(
          color: effectiveColor.withValues( alpha: 0.1),
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: effectiveColor),
            const SizedBox(height: 4),
            Text(value, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: effectiveColor)),
            Text(label, style: theme.textTheme.labelSmall?.copyWith(color: effectiveColor)),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            )),
          ),
          Expanded(
            child: Text(value, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}