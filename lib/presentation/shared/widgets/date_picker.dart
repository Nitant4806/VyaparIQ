import 'package:intl/intl.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/dimensions.dart';

class DateRangePicker extends StatelessWidget {
  final DateTimeRange? selectedRange;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTimeRange> onChanged;
  final String? label;
  final List<DateRangePreset> presets;
  final bool showPresets;

  const DateRangePicker({
    required this.firstDate, required this.lastDate, required this.onChanged, super.key,
    this.selectedRange,
    this.label,
    this.presets = const [],
    this.showPresets = true,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingSm),
        ],
        if (showPresets && presets.isNotEmpty) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: presets.map((final preset) {
                final isSelected = selectedRange != null &&
                    DateUtils.isSameDay(selectedRange!.start, preset.range.start) &&
                    DateUtils.isSameDay(selectedRange!.end, preset.range.end);
                return Padding(
                  padding: const EdgeInsets.only(right: AppDimensions.spacingSm),
                  child: FilterChip(
                    label: Text(preset.label),
                    selected: isSelected,
                    onSelected: (final _) => onChanged(preset.range),
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    selectedColor: theme.colorScheme.primaryContainer,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
        ],
        Row(
          children: [
            Expanded(
              child: _DateField(
                label: 'From',
                date: selectedRange?.start,
                firstDate: firstDate,
                lastDate: lastDate,
                onTap: () => _pickDate(context, true),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: _DateField(
                label: 'To',
                date: selectedRange?.end,
                firstDate: firstDate,
                lastDate: lastDate,
                onTap: () => _pickDate(context, false),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickDate(final BuildContext context, final bool isStart) async {
    final theme = Theme.of(context);
    final rawInitial = (isStart ? selectedRange?.start : selectedRange?.end) ?? DateTime.now();
    final clampedInitial = rawInitial.isBefore(firstDate)
        ? firstDate
        : (rawInitial.isAfter(lastDate) ? lastDate : rawInitial);
    final picked = await showDatePicker(
      context: context,
      initialDate: clampedInitial,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (final context, final child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: theme.colorScheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      DateTime newStart = isStart ? picked : (selectedRange?.start ?? picked);
      DateTime newEnd = isStart ? (selectedRange?.end ?? picked) : picked;
      
      // Ensure start <= end
      if (newStart.isAfter(newEnd)) {
        final temp = newStart;
        newStart = newEnd;
        newEnd = temp;
      }

      onChanged(DateTimeRange(start: newStart, end: newEnd));
    }
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? date;
  final DateTime firstDate;
  final DateTime lastDate;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.firstDate, required this.lastDate, required this.onTap, this.date,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final formattedDate = date != null 
        ? DateFormat(AppConstants.displayDateFormat).format(date!)
        : 'Select date';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingMd,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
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
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    formattedDate,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DateRangePreset {
  final String label;
  final DateTimeRange range;

  const DateRangePreset({required this.label, required this.range});

  static List<DateRangePreset> defaultPresets({final DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final monthStart = DateTime(current.year, current.month);
    final lastMonthStart = DateTime(current.year, current.month - 1);
    final lastMonthEnd = DateTime(current.year, current.month, 0);
    final quarterStart = DateTime(current.year, ((current.month - 1) ~/ 3) * 3 + 1);
    final yearStart = DateTime(current.year);

    return [
      DateRangePreset(label: 'Today', range: DateTimeRange(start: today, end: today)),
      DateRangePreset(label: 'Yesterday', range: DateTimeRange(start: today.subtract(const Duration(days: 1)), end: today.subtract(const Duration(days: 1)))),
      DateRangePreset(label: 'This Week', range: DateTimeRange(start: weekStart, end: today)),
      DateRangePreset(label: 'Last Week', range: DateTimeRange(start: weekStart.subtract(const Duration(days: 7)), end: weekStart.subtract(const Duration(days: 1)))),
      DateRangePreset(label: 'This Month', range: DateTimeRange(start: monthStart, end: today)),
      DateRangePreset(label: 'Last Month', range: DateTimeRange(start: lastMonthStart, end: lastMonthEnd)),
      DateRangePreset(label: 'This Quarter', range: DateTimeRange(start: quarterStart, end: today)),
      DateRangePreset(label: 'This Year', range: DateTimeRange(start: yearStart, end: today)),
    ];
  }
}

class SingleDatePicker extends StatelessWidget {
  final DateTime? selectedDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;
  final String? label;
  final String? hintText;

  const SingleDatePicker({
    required this.firstDate, required this.lastDate, required this.onChanged, super.key,
    this.selectedDate,
    this.label,
    this.hintText,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final formattedDate = selectedDate != null 
        ? DateFormat(AppConstants.displayDateFormat).format(selectedDate!)
        : hintText ?? 'Select date';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingSm),
        ],
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: firstDate,
              lastDate: lastDate,
            );
            if (picked != null) {
              onChanged(picked);
            }
          },
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingMd,
              vertical: AppDimensions.spacingMd,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    formattedDate,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class PeriodSelector extends StatelessWidget {
  final PeriodType selectedPeriod;
  final ValueChanged<PeriodType> onChanged;
  final List<PeriodType> availablePeriods;

  const PeriodSelector({
    super.key,
    required this.selectedPeriod,
    required this.onChanged,
    this.availablePeriods = const [
      PeriodType.day,
      PeriodType.week,
      PeriodType.month,
      PeriodType.quarter,
      PeriodType.year,
    ],
  });

  @override
  Widget build(final BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SegmentedButton<PeriodType>(
        segments: availablePeriods.map((final period) {
          return ButtonSegment<PeriodType>(
            value: period,
            label: Text(period.label),
            icon: Icon(period.icon, size: 16),
          );
        }).toList(),
        selected: {selectedPeriod},
        onSelectionChanged: (final selection) {
          if (selection.isNotEmpty) {
            onChanged(selection.first);
          }
        },
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          ),
        ),
      ),
    );
  }
}

enum PeriodType {
  day(label: 'Day', icon: Icons.calendar_view_day),
  week(label: 'Week', icon: Icons.calendar_view_week),
  month(label: 'Month', icon: Icons.calendar_month),
  quarter(label: 'Quarter', icon: Icons.event),
  year(label: 'Year', icon: Icons.calendar_today);

  const PeriodType({required this.label, required this.icon});
  final String label;
  final IconData icon;
}