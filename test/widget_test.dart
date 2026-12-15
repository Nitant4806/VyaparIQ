import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyapariq/presentation/shared/widgets/kpi_card.dart';

void main() {
  testWidgets('KPICard renders label and value', (final WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: KPICard(
            label: 'Total Revenue',
            value: '₹18,500',
          ),
        ),
      ),
    );

    expect(find.text('Total Revenue'), findsOneWidget);
    expect(find.text('₹18,500'), findsOneWidget);
  });
}
