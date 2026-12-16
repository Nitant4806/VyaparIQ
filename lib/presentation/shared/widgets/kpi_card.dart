import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../core/theme/text_styles.dart';
import 'vyapar_components.dart';

class KPICardModel {
  final String key;
  final String label;
  final String value;
  final String? comparisonValue;
  final String? comparisonLabel;
  final double? growthPercent;
  final String? trend;
  final IconData? icon;
  final Color? iconColor;

  const KPICardModel({
    required this.label, required this.value, this.key = '',
    this.comparisonValue,
    this.comparisonLabel,
    this.growthPercent,
    this.trend,
    this.icon,
    this.iconColor,
  });
}

class KPICard extends StatelessWidget {
  final String label;
  final String value;
  final String? comparisonValue;
  final String? comparisonLabel;
  final double? growthPercent;
  final String? trend;
  final IconData? icon;
  final Color? iconColor;
  final VoidCallback? onTap;
  final bool isLoading;

  const KPICard({
    super.key,
    required this.label,
    required this.value,
    this.comparisonValue,
    this.comparisonLabel,
    this.growthPercent,
    this.trend,
    this.icon,
    this.iconColor,
    this.onTap,
    this.isLoading = false,
  });

  factory KPICard.fromModel(
    final KPICardModel model, {
    final VoidCallback? onTap,
    final bool isLoading = false,
  }) {
    return KPICard(
      label: model.label,
      value: model.value,
      comparisonValue: model.comparisonValue,
      comparisonLabel: model.comparisonLabel,
      growthPercent: model.growthPercent,
      trend: model.trend,
      icon: model.icon,
      iconColor: model.iconColor,
      onTap: onTap,
      isLoading: isLoading,
    );
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCompactMobile = MediaQuery.sizeOf(context).width < 390;
    final colorScheme = theme.colorScheme;
    final effectiveTrend = trend ??
        (growthPercent != null
            ? (growthPercent! > 0 ? 'up' : growthPercent! < 0 ? 'down' : 'neutral')
            : 'neutral');
    final accent = iconColor ?? (isDark ? AppColors.primaryTealLight : AppColors.primaryTeal);

    return VyaparSurface(
      onTap: onTap,
      borderRadius: AppDimensions.radiusLg,
      padding: EdgeInsets.all(isCompactMobile ? 12 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontSize: isCompactMobile ? 11.5 : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (icon != null)
                Container(
                  width: isCompactMobile ? 26 : 30,
                  height: isCompactMobile ? 26 : 30,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                    border: Border.all(color: accent.withValues(alpha: 0.2), width: 1),
                  ),
                  child: Icon(icon, size: isCompactMobile ? 14 : 15, color: accent),
                ),
            ],
          ),
          SizedBox(height: isCompactMobile ? 8 : 10),
          if (isLoading)
            SizedBox(
              height: 28,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            )
          else
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                value,
                key: ValueKey(value),
                style: AppTextStyles.numberHeadline.copyWith(
                  color: colorScheme.onSurface,
                  fontSize: isCompactMobile ? 19 : 22,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (comparisonValue != null || growthPercent != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (growthPercent != null)
                  VyaparDeltaChip(percent: growthPercent)
                else
                  VyaparStatusBadge(
                    label: 'vs $comparisonValue',
                    color: effectiveTrend == 'up'
                        ? AppColors.success
                        : effectiveTrend == 'down'
                            ? AppColors.danger
                            : colorScheme.onSurfaceVariant,
                  ),
                if (comparisonLabel != null) ...[
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      comparisonLabel!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class KPICardGrid extends StatelessWidget {
  final List<KPICardModel> kpis;
  final int crossAxisCount;
  final double childAspectRatio;
  final VoidCallback? onKpiTap;

  const KPICardGrid({
    super.key,
    required this.kpis,
    this.crossAxisCount = 2,
    this.childAspectRatio = 1.6,
    this.onKpiTap,
  });

  @override
  Widget build(final BuildContext context) {
    return LayoutBuilder(
      builder: (final context, final constraints) {
        final cols = constraints.maxWidth >= AppDimensions.mobileBreakpoint
            ? (crossAxisCount < 3 ? 3 : crossAxisCount)
            : crossAxisCount;
        final gap = constraints.maxWidth < 400
            ? AppDimensions.spacingSm + 4
            : AppDimensions.spacingMd;
        final itemWidth = (constraints.maxWidth - (gap * (cols - 1))) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: kpis
              .map(
                (final kpi) => SizedBox(
                  width: itemWidth,
                  child: KPICard.fromModel(kpi, onTap: onKpiTap),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class CompactKPICard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final IconData? icon;
  final Color? color;
  final bool isLoading;

  const CompactKPICard({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.icon,
    this.color,
    this.isLoading = false,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? theme.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: effectiveColor.withValues( alpha: 0.1),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              ),
              child: Icon(icon, size: 20, color: effectiveColor),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                if (isLoading)
                  SizedBox(
                    height: 16,
                    width: 80,
                    child: LinearProgressIndicator(
                      color: effectiveColor,
                      backgroundColor: effectiveColor.withValues( alpha: 0.1),
                    ),
                  )
                else
                  Text(
                    value,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}