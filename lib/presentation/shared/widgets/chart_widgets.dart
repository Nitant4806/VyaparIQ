import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../core/utils/currency_formatter.dart';

class LineChartWidget extends StatelessWidget {
  final Map<String, int> data;
  final String title;
  final String? subtitle;
  final Color? lineColor;
  final Color? gradientStartColor;
  final Color? gradientEndColor;
  final bool showPoints;
  final bool showGrid;
  final bool animate;
  final double? minY;
  final double? maxY;
  final String Function(double)? yAxisFormatter;
  final String Function(String)? xAxisFormatter;
  final EdgeInsets? padding;
  final double height;

  const LineChartWidget({
    super.key,
    required this.data,
    required this.title,
    this.subtitle,
    this.lineColor,
    this.gradientStartColor,
    this.gradientEndColor,
    this.showPoints = true,
    this.showGrid = true,
    this.animate = true,
    this.minY,
    this.maxY,
    this.yAxisFormatter,
    this.xAxisFormatter,
    this.padding,
    this.height = 200,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final effectiveLineColor = lineColor ?? AppColors.primaryTeal;
    final effectiveGradientStart = gradientStartColor ?? effectiveLineColor.withValues( alpha: 0.3);
    final effectiveGradientEnd = gradientEndColor ?? effectiveLineColor.withValues( alpha: 0.0);

    if (data.isEmpty) {
      return _buildEmptyState(context);
    }

    final spots = _generateSpots();
    final xLabels = _generateXLabels();

    return SizedBox(
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty || subtitle != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title.isNotEmpty)
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (subtitle != null) ...[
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
          Expanded(
            child: RepaintBoundary(
              child: LineChart(
                LineChartData(
                minX: 0,
                maxX: spots.length <= 1 ? 1.0 : (spots.length - 1).toDouble(),
                minY: minY ?? _calculateMinY(spots),
                maxY: maxY ?? _calculateMaxY(spots),
                gridData: FlGridData(
                  show: showGrid,
                  drawVerticalLine: false,
                  horizontalInterval: _calculateYInterval(spots),
                  getDrawingHorizontalLine: (final value) => FlLine(
                    color: theme.colorScheme.outlineVariant.withValues( alpha: 0.3),
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 52,
                      interval: _calculateYInterval(spots),
                      getTitlesWidget: _buildYAxisLabel,
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: _calculateXInterval(spots.length),
                      getTitlesWidget: (final value, final meta) => _buildXAxisLabel(value, meta, xLabels),
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    tooltipRoundedRadius: 8,
                    getTooltipItems: (final touchedSpots) {
                      return touchedSpots.map((final spot) {
                        final xIndex = spot.x.toInt();
                        final label = xIndex < xLabels.length ? xLabels[xIndex] : '';
                        return LineTooltipItem(
                          '',
                          theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onInverseSurface),
                          children: [
                            TextSpan(
                              text: '$label\n',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onInverseSurface.withValues( alpha: 0.7),
                              ),
                            ),
                            TextSpan(
                              text: CurrencyFormatter.formatPaise(spot.y.toInt()),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onInverseSurface,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        );
                      }).toList();
                    },
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    gradient: LinearGradient(
                      colors: [effectiveGradientStart, effectiveGradientEnd],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: showPoints,
                      getDotPainter: (final spot, final percent, final barData, final index) => FlDotCirclePainter(
                        radius: 4,
                        color: effectiveLineColor,
                        strokeWidth: 2,
                        strokeColor: theme.colorScheme.surface,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          effectiveLineColor.withValues( alpha: 0.15),
                          effectiveLineColor.withValues( alpha: 0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ),
          ),
        ],
      ),
    );
  }

  List<FlSpot> _generateSpots() {
    final entries = data.entries.toList();
    return entries.asMap().entries.map((final entry) {
      return FlSpot(entry.key.toDouble(), entry.value.value.toDouble());
    }).toList();
  }

  List<String> _generateXLabels() {
    return data.keys.toList();
  }

  double _calculateMinY(final List<FlSpot> spots) {
    if (spots.isEmpty) return 0;
    final min = spots.map((final s) => s.y).reduce((final a, final b) => a < b ? a : b);
    return min > 0 ? 0 : min * 1.1;
  }

  double _calculateMaxY(final List<FlSpot> spots) {
    if (spots.isEmpty) return 100;
    final max = spots.map((final s) => s.y).reduce((final a, final b) => a > b ? a : b);
    if (max <= 0) return 100;
    return max * 1.15;
  }

  double _calculateYInterval(final List<FlSpot> spots) {
    final effectiveMinY = minY ?? _calculateMinY(spots);
    final effectiveMaxY = maxY ?? _calculateMaxY(spots);
    final range = effectiveMaxY - effectiveMinY;
    if (range <= 0) return 25;
    final rawInterval = range / 4;
    if (rawInterval <= 0) return 25;
    final power = math.pow(10, (math.log(rawInterval) / math.ln10).floor()).toDouble();
    final residual = rawInterval / power;
    final niceMultiplier = residual <= 1.5
        ? 1.0
        : residual <= 3.0
            ? 2.0
            : residual <= 7.0
                ? 5.0
                : 10.0;
    final interval = power * niceMultiplier;
    return interval < 1 ? 1.0 : interval;
  }

  double _calculateXInterval(final int count) {
    if (count <= 5) return 1;
    return (count / 5).ceil().toDouble();
  }

  Widget _buildYAxisLabel(final double value, final TitleMeta meta) {
    const theme = Colors.grey;
    String text;
    if (yAxisFormatter != null) {
      text = yAxisFormatter!(value);
    } else {
      text = CurrencyFormatter.formatPaiseCompact(value.toInt());
    }
    return SideTitleWidget(
      axisSide: meta.axisSide,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          color: theme,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildXAxisLabel(final double value, final TitleMeta meta, final List<String> labels) {
    final index = value.toInt();
    if (index < 0 || index >= labels.length) return const SizedBox.shrink();
    
    String text = labels[index];
    if (xAxisFormatter != null) {
      text = xAxisFormatter!(text);
    } else if (text.length > 8) {
      text = text.substring(0, 8);
    }
    
    return SideTitleWidget(
      axisSide: meta.axisSide,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          color: Colors.grey,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildEmptyState(final BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: height,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bar_chart_outlined,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant.withValues( alpha: 0.3),
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Text(
              'No data available',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BarChartWidget extends StatelessWidget {
  final Map<String, int> data;
  final String title;
  final String? subtitle;
  final Color? barColor;
  final List<Color>? barColors;
  final bool showGrid;
  final bool animate;
  final double height;
  final bool horizontal;
  final bool isCurrency;

  const BarChartWidget({
    super.key,
    required this.data,
    required this.title,
    this.subtitle,
    this.barColor,
    this.barColors,
    this.showGrid = true,
    this.animate = true,
    this.height = 200,
    this.horizontal = false,
    this.isCurrency = true,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBarColor = barColor ?? AppColors.primaryTeal;

    if (data.isEmpty) {
      return _buildEmptyState(context);
    }

    final entries = data.entries.toList();
    final maxValue = entries.map((final e) => e.value).reduce((final a, final b) => a > b ? a : b);

    return SizedBox(
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty || subtitle != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title.isNotEmpty)
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (subtitle != null) ...[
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
          Expanded(
            child: horizontal
                ? _buildHorizontalBarChart(theme, entries, maxValue, effectiveBarColor)
                : _buildVerticalBarChart(theme, entries, maxValue, effectiveBarColor),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalBarChart(final ThemeData theme, final List<MapEntry<String, int>> entries, final int maxValue, final Color effectiveBarColor) {
    final safeMax = maxValue <= 0 ? 100 : maxValue;
    final yInterval = (safeMax / 4).ceilToDouble().clamp(1.0, double.infinity);
    return BarChart(
      BarChartData(
        maxY: safeMax.toDouble() * 1.18,
        gridData: FlGridData(
          show: showGrid,
          drawVerticalLine: false,
          horizontalInterval: yInterval,
          getDrawingHorizontalLine: (final value) => FlLine(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 52,
              interval: yInterval,
              getTitlesWidget: (final value, final meta) => SideTitleWidget(
                axisSide: meta.axisSide,
                child: Text(
                  isCurrency
                      ? CurrencyFormatter.formatPaiseCompact(value.toInt())
                      : value.toInt().toString(),
                  style: TextStyle(
                    fontSize: 10,
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (final value, final meta) {
                final index = value.toInt();
                if (index < 0 || index >= entries.length) return const SizedBox.shrink();
                final label = entries[index].key;
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      label.length > 7 ? label.substring(0, 7) : label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: TextStyle(
                        fontSize: 9.5,
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            
            tooltipRoundedRadius: 8,
            getTooltipItem: (final group, final groupIndex, final rod, final rodIndex) {
              return BarTooltipItem(
                '',
                theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onInverseSurface),
                children: [
                  TextSpan(
                    text: '${entries[groupIndex].key}\n',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onInverseSurface.withValues( alpha: 0.7),
                    ),
                  ),
                  TextSpan(
                    text: isCurrency
                        ? CurrencyFormatter.formatPaise(entries[groupIndex].value)
                        : '${entries[groupIndex].value} orders',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onInverseSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        barGroups: entries.asMap().entries.map((final entry) {
          final index = entry.key;
          final value = entry.value.value;
          final colors = barColors ?? [effectiveBarColor];
          
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: value.toDouble(),
                width: 16,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                color: colors[index % colors.length],
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: maxValue.toDouble() * 1.2,
                  color: theme.colorScheme.surfaceContainerHighest.withValues( alpha: 0.3),
                ),
              ),
            ],
          );
        }).toList(),
      ),
      
      
    );
  }

  Widget _buildHorizontalBarChart(final ThemeData theme, final List<MapEntry<String, int>> entries, final int maxValue, final Color effectiveBarColor) {
    return BarChart(
      BarChartData(
        
        gridData: FlGridData(
          show: showGrid,
          drawHorizontalLine: false,
          verticalInterval: (maxValue / 5).ceilToDouble(),
          getDrawingVerticalLine: (final value) => FlLine(
            color: theme.colorScheme.outlineVariant.withValues( alpha: 0.3),
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 100,
              getTitlesWidget: (final value, final meta) {
                final index = value.toInt();
                if (index < 0 || index >= entries.length) return const SizedBox.shrink();
                final label = entries[index].key;
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: (maxValue / 5).ceilToDouble(),
              getTitlesWidget: (final value, final meta) => SideTitleWidget(
                axisSide: meta.axisSide,
                child: Text(
                  isCurrency
                      ? CurrencyFormatter.formatPaiseCompact(value.toInt())
                      : value.toInt().toString(),
                  style: TextStyle(
                    fontSize: 10,
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            
            tooltipRoundedRadius: 8,
            getTooltipItem: (final group, final groupIndex, final rod, final rodIndex) {
              return BarTooltipItem(
                '',
                theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onInverseSurface),
                children: [
                  TextSpan(
                    text: '${entries[groupIndex].key}\n',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onInverseSurface.withValues( alpha: 0.7),
                    ),
                  ),
                  TextSpan(
                    text: isCurrency
                        ? CurrencyFormatter.formatPaise(entries[groupIndex].value)
                        : '${entries[groupIndex].value} orders',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onInverseSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        barGroups: entries.asMap().entries.map((final entry) {
          final index = entry.key;
          final value = entry.value.value;
          final colors = barColors ?? [effectiveBarColor];
          
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: value.toDouble(),
                width: 16,
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                color: colors[index % colors.length],
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: maxValue.toDouble() * 1.2,
                  color: theme.colorScheme.surfaceContainerHighest.withValues( alpha: 0.3),
                ),
              ),
            ],
          );
        }).toList(),
      ),
      
      
    );
  }

  Widget _buildEmptyState(final BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: height,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bar_chart_outlined,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant.withValues( alpha: 0.3),
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Text(
              'No data available',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PieChartWidget extends StatefulWidget {
  final Map<String, int> data;
  final String title;
  final String? subtitle;
  final List<Color>? colors;
  final bool animate;
  final double height;
  final double centerSpaceRadius;
  final bool showLegend;

  const PieChartWidget({
    super.key,
    required this.data,
    required this.title,
    this.subtitle,
    this.colors,
    this.animate = true,
    this.height = 200,
    this.centerSpaceRadius = 42,
    this.showLegend = true,
  });

  @override
  State<PieChartWidget> createState() => _PieChartWidgetState();
}

class _PieChartWidgetState extends State<PieChartWidget> {
  int _touchedIndex = -1;

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColors = widget.colors ?? AppColors.chartColors;

    if (widget.data.isEmpty) {
      return _buildEmptyState(context);
    }

    final entries = widget.data.entries.toList();
    final total = entries.map((final e) => e.value).reduce((final a, final b) => a + b);
    final activeEntry = (_touchedIndex >= 0 && _touchedIndex < entries.length) ? entries[_touchedIndex] : null;

    return SizedBox(
      height: widget.height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.title.isNotEmpty || widget.subtitle != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.title.isNotEmpty)
                    Text(
                      widget.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (widget.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: widget.showLegend ? 3 : 5,
                  child: LayoutBuilder(
                    builder: (final context, final box) {
                      final minDim = box.maxWidth < box.maxHeight ? box.maxWidth : box.maxHeight;
                      final scale = (minDim / 155.0).clamp(0.68, 1.0);
                      final effectiveCenterRadius = widget.centerSpaceRadius * scale;
                      final baseRadius = 32.0 * scale;
                      final touchedRadius = 38.0 * scale;

                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: effectiveCenterRadius,
                              sections: entries.asMap().entries.map((final entry) {
                                final index = entry.key;
                                final isTouched = index == _touchedIndex;
                                final value = entry.value.value;
                                return PieChartSectionData(
                                  color: effectiveColors[index % effectiveColors.length],
                                  value: value.toDouble(),
                                  title: '',
                                  radius: isTouched ? touchedRadius : baseRadius,
                                );
                              }).toList(),
                              pieTouchData: PieTouchData(
                                enabled: true,
                                touchCallback: (final event, final response) {
                                  if (!event.isInterestedForInteractions ||
                                      response == null ||
                                      response.touchedSection == null) {
                                    if (_touchedIndex != -1) setState(() => _touchedIndex = -1);
                                    return;
                                  }
                                  final idx = response.touchedSection!.touchedSectionIndex;
                                  if (idx != _touchedIndex) setState(() => _touchedIndex = idx);
                                },
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  activeEntry != null ? activeEntry.key : 'TOTAL',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 9.0 * scale,
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  CurrencyFormatter.formatPaiseCompact(activeEntry?.value ?? total),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontSize: 13.0 * scale,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (widget.showLegend) ...[
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    flex: 3,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: entries.asMap().entries.map((final entry) {
                          final index = entry.key;
                          final label = entry.value.key;
                          final value = entry.value.value;
                          final percentage = total > 0 ? (value / total * 100) : 0.0;
                          final isSelected = index == _touchedIndex;
                          return InkWell(
                            onTap: () => setState(() => _touchedIndex = isSelected ? -1 : index),
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: effectiveColors[index % effectiveColors.length],
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          label,
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                            color: theme.colorScheme.onSurface,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '${percentage.toStringAsFixed(1)}% • ${CurrencyFormatter.formatPaiseCompact(value)}',
                                          style: theme.textTheme.labelSmall?.copyWith(
                                            color: theme.colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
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

  Widget _buildEmptyState(final BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: widget.height,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.pie_chart_outline,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Text(
              'No data available',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ComparisonBarChart extends StatelessWidget {
  final Map<String, int> currentData;
  final Map<String, int> previousData;
  final String title;
  final String? subtitle;
  final Color currentColor;
  final Color previousColor;
  final bool animate;
  final double height;

  const ComparisonBarChart({
    super.key,
    required this.currentData,
    required this.previousData,
    required this.title,
    this.subtitle,
    this.currentColor = AppColors.primaryTeal,
    this.previousColor = AppColors.primaryTealLight,
    this.animate = true,
    this.height = 200,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    final allKeys = <String>{...currentData.keys, ...previousData.keys}.toList();
    allKeys.sort();

    if (allKeys.isEmpty) {
      return _buildEmptyState(context);
    }

    final maxValue = allKeys.map((final k) => 
      (currentData[k] ?? 0) > (previousData[k] ?? 0) ? currentData[k]! : previousData[k]!
    ).reduce((final a, final b) => a > b ? a : b);
    final safeMaxY = maxValue <= 0 ? 100.0 : maxValue.toDouble() * 1.2;
    final safeInterval = (safeMaxY / 5).clamp(1.0, double.infinity);

    return SizedBox(
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty || subtitle != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title.isNotEmpty)
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (subtitle != null) ...[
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
          Expanded(
            child: RepaintBoundary(
              child: BarChart(
                BarChartData(
                  maxY: safeMaxY,
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    horizontalInterval: safeInterval,
                    getDrawingHorizontalLine: (final value) => FlLine(
                      color: theme.colorScheme.outlineVariant.withValues( alpha: 0.3),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        interval: safeInterval,
                      getTitlesWidget: (final value, final meta) => SideTitleWidget(
                        axisSide: meta.axisSide,
                        child: Text(
                          CurrencyFormatter.formatPaiseCompact(value.toInt()),
                          style: TextStyle(
                            fontSize: 10,
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (final value, final meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= allKeys.length) return const SizedBox.shrink();
                        final label = allKeys[index];
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              label.length > 8 ? '${label.substring(0, 8)}...' : label,
                              style: TextStyle(
                                fontSize: 10,
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: allKeys.asMap().entries.map((final entry) {
                  final index = entry.key;
                  final key = entry.value;
                  final current = currentData[key] ?? 0;
                  final previous = previousData[key] ?? 0;
                  
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: previous.toDouble(),
                        width: 12,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        color: previousColor,
                      ),
                      BarChartRodData(
                        toY: current.toDouble(),
                        width: 12,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        color: currentColor,
                      ),
                    ],
                    barsSpace: 4,
                  );
                }).toList(),
              ),
            ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(final BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: height,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bar_chart_outlined,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant.withValues( alpha: 0.3),
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Text(
              'No data available',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}