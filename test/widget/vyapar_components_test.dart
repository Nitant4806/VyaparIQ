import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyapariq/core/theme/app_theme.dart';
import 'package:vyapariq/presentation/shared/widgets/vyapar_components.dart';

void main() {
  group('Vyapar Design System Components', () {
    testWidgets('VyaparHeroCard renders value, growth delta, and breakdown items in light theme', (final tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: VyaparHeroCard(
              kicker: 'Month-to-Date Net Revenue',
              primaryValue: '₹4,85,000',
              subtitle: '2,310 verified orders',
              growthPercent: 12.4,
              growthLabel: 'vs prev month',
              breakdownItems: [
                (label: 'Gross Sales', value: '₹4,95,000'),
                (label: 'Discounts', value: '₹10,000'),
                (label: 'Orders', value: '2,310'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('MONTH-TO-DATE NET REVENUE'), findsOneWidget);
      expect(find.text('₹4,85,000'), findsOneWidget);
      expect(find.text('+12.4% vs prev month'), findsOneWidget);
      expect(find.text('Gross Sales'), findsOneWidget);
      expect(find.text('₹4,95,000'), findsOneWidget);
    });

    testWidgets('VyaparSegmentedControl switches selected item in dark theme', (final tester) async {
      var selected = 'day';
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: StatefulBuilder(
            builder: (final context, final setState) => Scaffold(
              body: VyaparSegmentedControl<String>(
                items: const ['day', 'month'],
                selected: selected,
                labelBuilder: (final item) => item == 'day' ? 'Day' : 'Month',
                onChanged: (final val) => setState(() => selected = val),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Day'), findsOneWidget);
      expect(find.text('Month'), findsOneWidget);
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(selected, 'month');
    });
  });
}
