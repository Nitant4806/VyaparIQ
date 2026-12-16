import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../core/theme/text_styles.dart';

/// Custom 2027 fintech surface container replacing default Material Card.
class VyaparSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? topAccentColor;
  final VoidCallback? onTap;
  final bool elevated;

  const VyaparSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppDimensions.spacingMd),
    this.margin,
    this.borderRadius = AppDimensions.radiusLg,
    this.backgroundColor,
    this.borderColor,
    this.topAccentColor,
    this.onTap,
    this.elevated = false,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = backgroundColor ?? (isDark ? AppColors.surfaceDark : AppColors.surfaceLight);
    final border = borderColor ?? (isDark ? AppColors.borderDark : AppColors.borderLight);

    final shadows = elevated
        ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.05),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.025),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ]
        : [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.025),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ];

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (topAccentColor != null)
          Container(height: 2.5, color: topAccentColor),
        Padding(
          padding: padding ?? EdgeInsets.zero,
          child: child,
        ),
      ],
    );

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: border, width: 1),
        boxShadow: shadows,
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                splashColor: AppColors.primaryTeal.withValues(alpha: 0.08),
                highlightColor: AppColors.primaryTeal.withValues(alpha: 0.04),
                child: content,
              ),
            )
          : content,
    );
  }
}

/// Editorial uppercase kicker + bold section title with optional action slot.
class VyaparSectionHeader extends StatelessWidget {
  final String? kicker;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const VyaparSectionHeader({
    super.key,
    this.kicker,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final kickerColor = isDark ? AppColors.primaryTealLight : AppColors.primaryTealDark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (kicker != null && kicker!.isNotEmpty) ...[
                Text(
                  kicker!.toUpperCase(),
                  style: AppTextStyles.kicker.copyWith(color: kickerColor),
                ),
                const SizedBox(height: 3),
              ],
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppDimensions.spacingSm),
          trailing!,
        ],
      ],
    );
  }
}

/// Crisp directional growth badge with tabular numerals.
class VyaparDeltaChip extends StatelessWidget {
  final double? percent;
  final String? label;
  final bool darkSurface;

  const VyaparDeltaChip({
    super.key,
    this.percent,
    this.label,
    this.darkSurface = false,
  });

  @override
  Widget build(final BuildContext context) {
    if (percent == null && (label == null || label!.isEmpty)) {
      return const SizedBox.shrink();
    }
    final isPositive = (percent ?? 0) > 0;
    final isNegative = (percent ?? 0) < 0;

    final Color fg;
    final Color bg;
    if (isPositive) {
      fg = darkSurface ? AppColors.successLight : AppColors.success;
      bg = AppColors.success.withValues(alpha: darkSurface ? 0.2 : 0.1);
    } else if (isNegative) {
      fg = darkSurface ? AppColors.dangerLight : AppColors.danger;
      bg = AppColors.danger.withValues(alpha: darkSurface ? 0.2 : 0.1);
    } else {
      fg = darkSurface ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
      bg = (darkSurface ? AppColors.white : AppColors.textTertiaryLight).withValues(alpha: 0.1);
    }

    final text = percent != null
        ? '${percent! >= 0 ? '+' : ''}${percent!.toStringAsFixed(1)}%${label != null ? ' $label' : ''}'
        : label!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
        border: Border.all(color: fg.withValues(alpha: 0.22), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (percent != null) ...[
            Icon(
              isPositive
                  ? Icons.north_east_rounded
                  : isNegative
                      ? Icons.south_east_rounded
                      : Icons.remove_rounded,
              size: 12,
              color: fg,
            ),
            const SizedBox(width: 3),
          ],
          Text(
            text,
            style: AppTextStyles.labelSmall.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
              fontFeatures: AppTextStyles.tabularFeatures,
            ),
          ),
        ],
      ),
    );
  }
}

/// Restrained semantic pill badge.
class VyaparStatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const VyaparStatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(final BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom tactile segmented pill bar for time filters & view switches.
class VyaparSegmentedControl<T> extends StatelessWidget {
  final List<T> items;
  final T selected;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onChanged;

  const VyaparSegmentedControl({
    super.key,
    required this.items,
    required this.selected,
    required this.labelBuilder,
    required this.onChanged,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final wellBg = isDark ? AppColors.surfaceWellDark : AppColors.surfaceWellLight;
    final activeBg = isDark ? AppColors.surfaceElevatedDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: wellBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border, width: 1),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: items.map((final item) {
            final isSelected = item == selected;
            return GestureDetector(
              onTap: () => onChanged(item),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected ? activeBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: isSelected ? Border.all(color: border, width: 0.8) : null,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  labelBuilder(item),
                  style: AppTextStyles.labelMedium.copyWith(
                    color: isSelected
                        ? (isDark ? AppColors.primaryTealLight : AppColors.primaryNavy)
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

/// Compact fintech action pill button (primary, secondary, or ghost).
class VyaparActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool primary;
  final bool isLoading;

  const VyaparActionButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.primary = false,
    this.isLoading = false,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = primary
        ? (isDark ? AppColors.primaryTealLight : AppColors.midnightNavy)
        : (isDark ? AppColors.surfaceElevatedDark : AppColors.surfaceLight);
    final fg = primary
        ? (isDark ? AppColors.midnightNavy : AppColors.white)
        : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight);
    final border = primary
        ? Colors.transparent
        : (isDark ? AppColors.borderDark : AppColors.borderLight);

    return Material(
      color: onPressed == null ? bg.withValues(alpha: 0.5) : bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: AppDimensions.compactButtonHeight,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading)
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                )
              else if (icon != null)
                Icon(icon, size: 16, color: fg),
              if (icon != null || isLoading) const SizedBox(width: 7),
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Executive net-revenue summary card with midnight slate finish.
class VyaparHeroCard extends StatelessWidget {
  final String kicker;
  final String primaryValue;
  final String subtitle;
  final double? growthPercent;
  final String? growthLabel;
  final List<({String label, String value})> breakdownItems;
  final Widget? trailingAction;

  const VyaparHeroCard({
    super.key,
    required this.kicker,
    required this.primaryValue,
    required this.subtitle,
    this.growthPercent,
    this.growthLabel,
    this.breakdownItems = const [],
    this.trailingAction,
  });

  @override
  Widget build(final BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: AppColors.primaryTealLight.withValues(alpha: 0.22),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryTealLight,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        kicker.toUpperCase(),
                        style: AppTextStyles.kicker.copyWith(
                          color: AppColors.primaryTealLight,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailingAction != null) trailingAction!,
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  primaryValue,
                  key: ValueKey(primaryValue),
                  style: AppTextStyles.numberDisplay.copyWith(
                    color: AppColors.white,
                    fontSize: MediaQuery.sizeOf(context).width < 400 ? 33 : 38,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
              ),
              if (growthPercent != null || growthLabel != null)
                VyaparDeltaChip(
                  percent: growthPercent,
                  label: growthLabel,
                  darkSurface: true,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: AppTextStyles.bodySmall.copyWith(
              color: const Color(0xFF94A3B8),
            ),
          ),
          if (breakdownItems.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              height: 1,
              color: Colors.white.withValues(alpha: 0.08),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 24,
              runSpacing: 10,
              children: breakdownItems
                  .map(
                    (final item) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.label,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: const Color(0xFF94A3B8),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.value,
                          style: AppTextStyles.numberBody.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

/// Crisp entrance reveal animation for dashboard cards & lists.
class VyaparFadeIn extends StatefulWidget {
  final Widget child;
  final Duration delay;

  const VyaparFadeIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  @override
  State<VyaparFadeIn> createState() => _VyaparFadeInState();
}

class _VyaparFadeInState extends State<VyaparFadeIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.03),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}
