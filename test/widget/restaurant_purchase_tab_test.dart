import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vyapariq/core/utils/restaurant_purchase_model.dart';
import 'package:vyapariq/presentation/shopkeeper/widgets/restaurant_purchase_tab.dart';

void main() {
  testWidgets('RestaurantPurchaseTab renders Excel grid and handles row/cell dialogs without assertion errors', (final tester) async {
    SharedPreferences.setMockInitialValues({});
    final cfg = PurchaseSheetConfig(
      setupCompleted: true,
      columns: [
        PurchaseColumn(id: 'ing_paneer', name: 'Paneer', unit: 'kg'),
        PurchaseColumn(id: 'ing_onion', name: 'Onion', unit: 'kg'),
      ],
    );
    await PurchaseLocalStore.saveConfig('biz_test', cfg);
    await PurchaseLocalStore.saveRows('biz_test', [
      PurchaseDayRow(
        date: '2027-01-02',
        entries: {
          'ing_paneer': const PurchaseCellEntry(weightKg: 3, costPaise: 90000),
        },
        note: 'Mandi',
      ),
    ]);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: RestaurantPurchaseTab(
              businessId: 'biz_test',
              netSalesByDatePaise: {'2027-01-02': 300000},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Paneer'), findsWidgets);
    expect(find.text('Food Cost: 30% (target 28–35%)'), findsOneWidget);
    expect(find.text('3 kg · ₹900'), findsOneWidget);

    // Open and save cell editor dialog — ensures zero _dependents / dispose crashes
    await tester.tap(find.text('3 kg · ₹900'));
    await tester.pumpAndSettle();
    expect(find.text('Save Cell'), findsOneWidget);
    await tester.tap(find.text('Save Cell'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
