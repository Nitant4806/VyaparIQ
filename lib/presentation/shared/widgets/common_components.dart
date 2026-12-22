import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/models/business_model.dart';
import '../../../data/models/report_model.dart';
import 'vyapar_components.dart';

class BusinessCard extends StatelessWidget {
  final BusinessModel business;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onViewDashboard;
  final bool showActions;
  final bool isSelected;

  const BusinessCard({
    super.key,
    required this.business,
    this.onTap,
    this.onEdit,
    this.onViewDashboard,
    this.showActions = true,
    this.isSelected = false,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return VyaparSurface(
      onTap: onTap,
      elevated: isSelected,
      margin: const EdgeInsets.only(bottom: 12),
      borderColor: isSelected ? colorScheme.primary : null,
      topAccentColor: isSelected ? AppColors.primaryTeal : null,
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Row(
        children: [
          _buildLogo(),
          const SizedBox(width: AppDimensions.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        business.businessName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStatusChip(),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(_getCategoryIcon(business.category), size: 14, color: colorScheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(
                      business.categoryDisplay,
                      style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.location_on_outlined, size: 14, color: colorScheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        business.displayAddress,
                        style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (business.subscriptionPlan != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildSubscriptionBadge(),
                      const SizedBox(width: 8),
                      if (business.lastDataUpload != null) _buildLastUpdateText(),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (showActions && (onEdit != null || onViewDashboard != null)) ...[
            const SizedBox(width: AppDimensions.spacingSm),
            PopupMenuButton<String>(
              onSelected: (final value) {
                if (value == 'edit') onEdit?.call();
                if (value == 'view') (onViewDashboard ?? onTap)?.call();
              },
              itemBuilder: (final context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 18),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'view',
                  child: Row(
                    children: [
                      Icon(Icons.visibility_outlined, size: 18),
                      SizedBox(width: 8),
                      Text('View Dashboard'),
                    ],
                  ),
                ),
              ],
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Icon(Icons.more_horiz_rounded, size: 18, color: colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLogo() {
    if (business.logoUrl != null && business.logoUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        child: CachedNetworkImage(
          imageUrl: business.logoUrl!,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          placeholder: (final context, final url) => _buildPlaceholderLogo(),
          errorWidget: (final context, final url, final error) => _buildPlaceholderLogo(),
        ),
      );
    }
    return _buildPlaceholderLogo();
  }

  Widget _buildPlaceholderLogo() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.primaryTeal.withValues( alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Center(
        child: Text(
          business.businessName.isNotEmpty ? business.businessName[0].toUpperCase() : '?',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryTeal,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    Color chipColor;
    String label;
    
    switch (business.status) {
      case 'active':
        chipColor = AppColors.success;
        label = 'Active';
      case 'inactive':
        chipColor = AppColors.textTertiaryLight;
        label = 'Inactive';
      case 'suspended':
        chipColor = AppColors.danger;
        label = 'Suspended';
      default:
        chipColor = AppColors.textTertiaryLight;
        label = business.status.capitalize;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: chipColor.withValues( alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: chipColor,
        ),
      ),
    );
  }

  Widget _buildSubscriptionBadge() {
    if (business.subscriptionPlan == null) return const SizedBox.shrink();
    
    Color badgeColor;
    switch (business.subscriptionPlan) {
      case 'starter':
        badgeColor = AppColors.info;
      case 'growth':
        badgeColor = AppColors.primaryTeal;
      case 'premium':
        badgeColor = AppColors.warning;
      default:
        badgeColor = AppColors.textTertiaryLight;
    }

    final isActive = business.subscriptionActive ?? false;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: badgeColor.withValues( alpha: isActive ? 0.15 : 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        border: Border.all(
          color: badgeColor.withValues( alpha: isActive ? 0.5 : 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: isActive ? AppColors.success : AppColors.textTertiaryLight,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            business.subscriptionPlan!.capitalize,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: badgeColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastUpdateText() {
    return Text(
      'Updated ${_formatRelativeTime(business.lastDataUpload!)}',
      style: const TextStyle(
        fontSize: 10,
        color: AppColors.textTertiaryLight,
      ),
    );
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
      return 'just now';
    }
  }

  IconData _getCategoryIcon(final String category) {
    switch (category.toLowerCase()) {
      case 'restaurant':
        return Icons.restaurant;
      case 'cafe':
        return Icons.local_cafe;
      case 'salon':
        return Icons.content_cut;
      case 'spa':
        return Icons.spa;
      case 'gym':
        return Icons.fitness_center;
      case 'retail':
        return Icons.store;
      default:
        return Icons.business;
    }
  }
}

class ReportCard extends StatelessWidget {
  final ReportModel report;
  final VoidCallback? onTap;
  final VoidCallback? onDownload;
  final bool showDownload;

  const ReportCard({
    super.key,
    required this.report,
    this.onTap,
    this.onDownload,
    this.showDownload = true,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return VyaparSurface(
      onTap: onTap,
      topAccentColor: _getStatusColor(),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: _getStatusColor().withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  border: Border.all(color: _getStatusColor().withValues(alpha: 0.2)),
                ),
                child: Icon(_getReportTypeIcon(), size: 20, color: _getStatusColor()),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.reportName,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildStatusChip(),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            report.periodLabel,
                            style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (showDownload && onDownload != null && report.isPublished)
                IconButton(
                  onPressed: onDownload,
                  icon: Icon(Icons.download_outlined, color: colorScheme.primary),
                  tooltip: 'Download PDF',
                ),
            ],
          ),
          if (report.content != null) ...[
            const SizedBox(height: AppDimensions.spacingMd),
            _buildReportPreview(),
          ],
          if (report.publishedAt != null) ...[
            const SizedBox(height: AppDimensions.spacingSm),
            Row(
              children: [
                Icon(Icons.schedule_rounded, size: 14, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(
                  'Published ${_formatDate(report.publishedAt!)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReportPreview() {
    if (report.content == null) return const SizedBox.shrink();
    
    final kpis = report.content!.kpis;
    if (kpis.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 60,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kpis.length > 4 ? 4 : kpis.length,
        separatorBuilder: (final _, final __) => const SizedBox(width: AppDimensions.spacingSm),
        itemBuilder: (final context, final index) {
          final kpi = kpis[index];
          return Container(
            width: 100,
            padding: const EdgeInsets.all(AppDimensions.spacingSm),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  kpi.label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  kpi.value,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusChip() {
    Color chipColor;
    switch (report.status) {
      case 'published':
        chipColor = AppColors.success;
      case 'draft':
        chipColor = AppColors.textTertiaryLight;
      case 'archived':
        chipColor = AppColors.textTertiaryLight;
      default:
        chipColor = AppColors.textTertiaryLight;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: chipColor.withValues( alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      ),
      child: Text(
        report.statusDisplay,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: chipColor,
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (report.status) {
      case 'published':
        return AppColors.success;
      case 'draft':
        return AppColors.warning;
      case 'archived':
        return AppColors.textTertiaryLight;
      default:
        return AppColors.primaryTeal;
    }
  }

  IconData _getReportTypeIcon() {
    switch (report.reportType) {
      case 'daily':
        return Icons.calendar_view_day;
      case 'weekly':
        return Icons.calendar_view_week;
      case 'monthly':
        return Icons.calendar_month;
      case 'quarterly':
        return Icons.event;
      case 'custom':
        return Icons.description;
      case 'special':
        return Icons.star;
      default:
        return Icons.description;
    }
  }

  String _formatDate(final DateTime date) {
    return '${date.day} ${_monthName(date.month)} ${date.year}';
  }

  String _monthName(final int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}

class InsightCard extends StatelessWidget {
  final String title;
  final String description;
  final String? evidence;
  final String? confidence;
  final IconData? icon;
  final Color? color;
  final VoidCallback? onTap;

  const InsightCard({
    super.key,
    required this.title,
    required this.description,
    this.evidence,
    this.confidence,
    this.icon,
    this.color,
    this.onTap,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? AppColors.primaryTeal;
    final confidenceColor = _getConfidenceColor();

    return VyaparSurface(
      onTap: onTap,
      topAccentColor: effectiveColor,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: effectiveColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                  border: Border.all(color: effectiveColor.withValues(alpha: 0.2)),
                ),
                child: Icon(icon ?? Icons.lightbulb_outline_rounded, size: 18, color: effectiveColor),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (confidence != null) ...[
                const SizedBox(width: 8),
                VyaparStatusBadge(label: confidence!.capitalize, color: confidenceColor),
              ],
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (evidence != null) ...[
            const SizedBox(height: AppDimensions.spacingSm),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              ),
              child: Row(
                children: [
                  Icon(Icons.fact_check_outlined, size: 14, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Evidence: $evidence',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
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

  Color _getConfidenceColor() {
    switch (confidence?.toLowerCase()) {
      case 'high':
        return AppColors.success;
      case 'medium':
        return AppColors.warning;
      case 'low':
        return AppColors.danger;
      default:
        return AppColors.textTertiaryLight;
    }
  }
}

class RecommendationCard extends StatelessWidget {
  final String title;
  final String description;
  final String? priority;
  final String? status;
  final String? successMetric;
  final DateTime? startDate;
  final DateTime? endDate;
  final VoidCallback? onTap;
  final VoidCallback? onStatusChange;

  const RecommendationCard({
    super.key,
    required this.title,
    required this.description,
    this.priority,
    this.status,
    this.successMetric,
    this.startDate,
    this.endDate,
    this.onTap,
    this.onStatusChange,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final priorityColor = _getPriorityColor();
    final statusColor = _getStatusColor();

    return VyaparSurface(
      onTap: onTap,
      topAccentColor: priorityColor,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VyaparStatusBadge(
                label: priority?.toUpperCase() ?? 'MEDIUM',
                color: priorityColor,
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (status != null) ...[
                const SizedBox(width: 8),
                VyaparStatusBadge(
                  label: status!.capitalize.replaceAll('_', ' '),
                  color: statusColor,
                ),
              ],
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (successMetric != null || startDate != null || endDate != null) ...[
            const SizedBox(height: AppDimensions.spacingSm),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                if (successMetric != null)
                  _buildInfoChip(context, Icons.flag_outlined, 'Metric: $successMetric'),
                if (startDate != null)
                  _buildInfoChip(context, Icons.play_arrow_outlined, 'Start: ${_formatDate(startDate!)}'),
                if (endDate != null)
                  _buildInfoChip(context, Icons.stop_outlined, 'End: ${_formatDate(endDate!)}'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoChip(final BuildContext context, final IconData icon, final String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor() {
    switch (priority?.toLowerCase()) {
      case 'critical':
        return AppColors.danger;
      case 'high':
        return AppColors.warning;
      case 'medium':
        return AppColors.primaryTeal;
      case 'low':
        return AppColors.success;
      default:
        return AppColors.primaryTeal;
    }
  }

  Color _getStatusColor() {
    switch (status?.toLowerCase()) {
      case 'proposed':
        return AppColors.info;
      case 'approved':
        return AppColors.success;
      case 'in_progress':
        return AppColors.warning;
      case 'completed':
        return AppColors.primaryTeal;
      case 'evaluated':
        return AppColors.success;
      case 'cancelled':
        return AppColors.danger;
      default:
        return AppColors.textTertiaryLight;
    }
  }

  String _formatDate(final DateTime date) {
    return '${date.day} ${_monthName(date.month)} ${date.year}';
  }

  String _monthName(final int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}

class StatChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? color;
  final bool isPositive;

  const StatChip({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.color,
    this.isPositive = true,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? (isPositive ? AppColors.success : AppColors.danger);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: effectiveColor.withValues( alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: effectiveColor.withValues( alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: effectiveColor),
            const SizedBox(height: 4),
          ],
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: effectiveColor,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: effectiveColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}