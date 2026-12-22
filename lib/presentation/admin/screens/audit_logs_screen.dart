import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../data/models/audit_log_model.dart';
import '../../../../data/services/audit_log_service.dart';
import '../../../../presentation/providers/admin_providers.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';

class AuditLogsScreen extends ConsumerStatefulWidget {
  final String businessId;

  const AuditLogsScreen({super.key, required this.businessId});

  @override
  ConsumerState<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends ConsumerState<AuditLogsScreen> {
  String _selectedAction = 'all';
  String _selectedWindow = 'all'; // 'all', 'today', '7d', '30d'
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      ref.read(auditLogsProvider(widget.businessId).notifier).loadLogs(widget.businessId, limit: 200);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final logsState = ref.watch(auditLogsProvider(widget.businessId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit Logs'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin/businesses'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined),
            tooltip: 'Export Logs CSV',
            onPressed: () => _exportLogs(logsState.valueOrNull ?? []),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => ref.read(auditLogsProvider(widget.businessId).notifier).loadLogs(widget.businessId, limit: 200),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Bar
          _buildFilterBar(),
          
          // Search Bar
          _buildSearchBar(),
          
          // Logs List
          Expanded(
            child: logsState.when(
              data: (final logs) => _buildLogsList(context, logs),
              loading: _buildLoadingState,
              error: (final error, final stack) => ErrorBanner(
                message: 'Failed to load audit logs: $error',
                onRetry: () => ref.read(auditLogsProvider(widget.businessId).notifier).loadLogs(widget.businessId),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    final actions = [
      'all',
      'create',
      'update',
      'delete',
      'import',
      'export',
      'publish',
      'archive',
      'login',
      'permission_change',
      'daily_summary_upsert',
      'business_created',
    ];

    final windows = const [
      ('all', 'All Time'),
      ('today', 'Today'),
      ('7d', 'Last 7d'),
      ('30d', 'Last 30d'),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingMd),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: actions.length,
            separatorBuilder: (final _, final __) => const SizedBox(width: 8),
            itemBuilder: (final context, final index) {
              final action = actions[index];
              final isSelected = _selectedAction == action;

              return FilterChip(
                label: Text(action.replaceAll('_', ' ').capitalize),
                selected: isSelected,
                onSelected: (final _) => setState(() => _selectedAction = action),
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                selectedColor: Theme.of(context).colorScheme.primaryContainer,
                labelStyle: TextStyle(
                  color: isSelected
                      ? Theme.of(context).colorScheme.onPrimaryContainer
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              );
            },
          ),
        ),
        Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingMd),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: windows.length,
            separatorBuilder: (final _, final __) => const SizedBox(width: 8),
            itemBuilder: (final context, final index) {
              final (val, label) = windows[index];
              return ChoiceChip(
                label: Text(label),
                selected: _selectedWindow == val,
                onSelected: (final _) => setState(() => _selectedWindow = val),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search audit logs...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          ),
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerHighest,
        ),
        onChanged: (final value) => setState(() => _searchQuery = value),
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
          height: 80,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        ),
      )),
    );
  }

  Widget _buildLogsList(final BuildContext context, final List<AuditLogModel> logs) {
    var filtered = logs;
    
    if (_selectedAction != 'all') {
      filtered = filtered.where((final log) => log.action.toLowerCase() == _selectedAction.toLowerCase()).toList();
    }

    if (_selectedWindow != 'all') {
      final now = DateTime.now();
      final cutoff = _selectedWindow == 'today'
          ? DateTime(now.year, now.month, now.day)
          : _selectedWindow == '7d'
              ? now.subtract(const Duration(days: 7))
              : now.subtract(const Duration(days: 30));
      filtered = filtered.where((final log) => !log.createdAt.isBefore(cutoff)).toList();
    }
    
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((final log) => 
        log.action.toLowerCase().contains(query) ||
        log.entityType.toLowerCase().contains(query) ||
        (log.oldValues?.toString().toLowerCase().contains(query) ?? false) ||
        (log.newValues?.toString().toLowerCase().contains(query) ?? false) ||
        (log.reason?.toLowerCase().contains(query) ?? false)
      ).toList();
    }

    if (filtered.isEmpty) {
      final hasFilter = _selectedAction != 'all' || _selectedWindow != 'all' || _searchQuery.isNotEmpty;
      return EmptyState(
        title: hasFilter ? 'No Matching Logs' : 'No Audit Logs',
        message: hasFilter
            ? 'No "${_selectedAction.replaceAll('_', ' ')}" logs found. Try showing all logs or clearing search.'
            : 'No audit activity recorded yet',
        action: hasFilter
            ? FilledButton.icon(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _selectedAction = 'all';
                    _selectedWindow = 'all';
                    _searchQuery = '';
                  });
                },
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Show All Logs'),
              )
            : null,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      itemCount: filtered.length,
      separatorBuilder: (final _, final __) => const SizedBox(height: AppDimensions.spacingSm),
      itemBuilder: (final context, final index) {
        final log = filtered[index];
        return _AuditLogTile(log: log);
      },
    );
  }

  Future<void> _exportLogs(final List<AuditLogModel> logs) async {
    if (logs.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No audit logs to export')),
        );
      }
      return;
    }

    final filtered = _selectedAction == 'all'
        ? logs
        : logs.where((final l) => l.action.toLowerCase() == _selectedAction.toLowerCase()).toList();

    final buffer = StringBuffer('id,action,entity_type,entity_id,actor_id,reason,created_at\n');
    for (final log in filtered) {
      final reason = (log.reason ?? '').replaceAll('"', '""');
      buffer.writeln(
        '${log.id},${log.action},${log.entityType},${log.entityId ?? ''},${log.actorId},"$reason",${log.createdAt.toIso8601String()}',
      );
    }

    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    await AuditLogService.record(
      businessId: widget.businessId,
      action: 'export',
      entityType: 'audit_logs',
      newValues: {'exported_count': filtered.length, 'filter': _selectedAction},
      reason: 'Exported audit logs CSV to clipboard',
    );
    if (mounted) {
      await ref.read(auditLogsProvider(widget.businessId).notifier).loadLogs(widget.businessId, limit: 200);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Copied ${filtered.length} audit log(s) as CSV to clipboard'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}

class _AuditLogTile extends StatelessWidget {
  final AuditLogModel log;

  const _AuditLogTile({required this.log});

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final actionColor = _getActionColor();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: actionColor.withValues( alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                  child: Icon(
                    _getActionIcon(),
                    size: 20,
                    color: actionColor,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log.action.capitalize.replaceAll('_', ' '),
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        log.entityType.capitalize,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: actionColor.withValues( alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                  child: Text(
                    _shortId(log.entityId),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: actionColor,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            
            // Changes
            if (log.oldValues != null || log.newValues != null) ...[
              _buildChangesSection(context),
              const SizedBox(height: AppDimensions.spacingMd),
            ],
            
            // Reason
            if (log.reason != null && log.reason!.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(AppDimensions.spacingSm),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: Row(
                  children: [
                    Icon(Icons.note, size: 16, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        log.reason!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
            ],
            
            // Timestamp & Actor
            Row(
              children: [
                Icon(Icons.access_time, size: 14, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(
                  _formatDateTime(log.createdAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.person, size: 14, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(
                  'Actor: ${_shortId(log.actorId)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChangesSection(final BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Changes',
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        if (log.oldValues != null)
          _buildChangeCard(context, 'Before', log.oldValues!, AppColors.danger),
        if (log.newValues != null)
          _buildChangeCard(context, 'After', log.newValues!, AppColors.success),
      ],
    );
  }

  Widget _buildChangeCard(final BuildContext context, final String label, final Map<String, dynamic> values, final Color color) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(AppDimensions.spacingSm),
      decoration: BoxDecoration(
        color: color.withValues( alpha: 0.05),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        border: Border.all(color: color.withValues( alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues( alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${values.length} fields',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: values.entries.map((final entry) {
              final value = entry.value?.toString() ?? 'null';
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      value.length > 50 ? '${value.substring(0, 50)}...' : value,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Color _getActionColor() {
    switch (log.action) {
      case 'create': return AppColors.success;
      case 'update': return AppColors.warning;
      case 'delete': return AppColors.danger;
      case 'import': return AppColors.primaryTeal;
      case 'export': return AppColors.info;
      case 'publish': return AppColors.success;
      case 'archive': return AppColors.textTertiaryLight;
      case 'login': return AppColors.primaryTeal;
      case 'permission_change': return AppColors.warning;
      default: return AppColors.primaryTeal;
    }
  }

  IconData _getActionIcon() {
    switch (log.action) {
      case 'create': return Icons.add_circle;
      case 'update': return Icons.edit;
      case 'delete': return Icons.delete;
      case 'import': return Icons.download;
      case 'export': return Icons.upload;
      case 'publish': return Icons.publish;
      case 'archive': return Icons.archive;
      case 'login': return Icons.login;
      case 'permission_change': return Icons.security;
      default: return Icons.history;
    }
  }

  String _shortId(final String? id) {
    if (id == null || id.isEmpty) return 'N/A';
    return id.length > 8 ? id.substring(0, 8) : id;
  }

  String _formatDateTime(final DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}