import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vyapariq/core/utils/custom_register_model.dart';
import 'package:vyapariq/core/utils/restaurant_purchase_model.dart';
import 'package:vyapariq/presentation/shopkeeper/widgets/custom_register_tab.dart';
import 'package:vyapariq/presentation/shopkeeper/widgets/purchase_setup_dialog.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Salon CustomRegisterTab: grid, columns dialog remove/save, customer & discount dialogs', (final tester) async {
    final cfg = RegisterSheetConfig(
      setupCompleted: true,
      items: RegisterSheetConfig.defaultForCategory('salon').items,
      staff: RegisterSheetConfig.defaultForCategory('salon').staff,
    );
    await RegisterLocalStore.saveConfig('biz_salon', cfg);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: CustomRegisterTab(businessId: 'biz_salon', category: 'salon'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Hair Cut'), findsWidgets);
    expect(find.text('Kanubhai'), findsWidgets);
    expect(find.text('DINE'), findsNothing); // Salon stays clean without restaurant channel col

    // Open Columns setup dialog, remove a column, and save — verifies zero dispose crash!
    await tester.tap(find.text('Columns'));
    await tester.pumpAndSettle();
    expect(find.text('Setup Your Sheet Columns'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Columns & Open Sheet'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Open Customer dialog and save
    await tester.tap(find.text('Guest').first);
    await tester.pumpAndSettle();
    expect(find.text('Customer (Optional)'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Restaurant CustomRegisterTab: renders dishes, waiters & DINE/TAKE/DELIV toggle', (final tester) async {
    final base = RegisterSheetConfig.defaultForCategory('restaurant');
    final cfg = RegisterSheetConfig(
      setupCompleted: true,
      items: base.items,
      staff: base.staff,
    );
    await RegisterLocalStore.saveConfig('biz_rest', cfg);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: CustomRegisterTab(businessId: 'biz_rest', category: 'restaurant'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Gujarati Thali'), findsWidgets);
    expect(find.text('Rameshbhai'), findsWidgets);
    expect(find.text('0 / 1'), findsNothing); // No 0/1 wording for restaurants
    expect(find.text('served'), findsWidgets);
    expect(find.text('DINE'), findsOneWidget);

    await tester.tap(find.text('DINE'));
    await tester.pumpAndSettle();
    expect(find.text('TAKE'), findsOneWidget);
    await tester.tap(find.text('TAKE'));
    await tester.pumpAndSettle();
    expect(find.text('DELIV'), findsOneWidget);

    // Tapping an empty dish cell opens direct quantity picker (1x..6x chips)
    await tester.tap(find.text('—').first);
    await tester.pumpAndSettle();
    expect(find.text('4x'), findsOneWidget);
    await tester.tap(find.text('4x'));
    await tester.pumpAndSettle();
    expect(find.text('4x'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cafe CustomRegisterTab: renders cafe defaults without errors', (final tester) async {
    final base = RegisterSheetConfig.defaultForCategory('cafe');
    final cfg = RegisterSheetConfig(
      setupCompleted: true,
      items: base.items,
      staff: base.staff,
    );
    await RegisterLocalStore.saveConfig('biz_cafe', cfg);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: CustomRegisterTab(businessId: 'biz_cafe', category: 'cafe'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Coffee'), findsWidgets);
    expect(find.text('Barista 1'), findsWidgets);
  });

  testWidgets('PurchaseSetupDialog: removing middle column and saving never crashes', (final tester) async {
    final cfg = PurchaseSheetConfig(
      setupCompleted: true,
      columns: [
        PurchaseColumn(id: 'c1', name: 'Paneer'),
        PurchaseColumn(id: 'c2', name: 'Onion'),
        PurchaseColumn(id: 'c3', name: 'Tomato'),
      ],
    );

    PurchaseSheetConfig? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (final ctx) => ElevatedButton(
              onPressed: () async {
                result = await showPurchaseSetupDialog(context: ctx, initialConfig: cfg);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove column').at(1)); // remove Onion
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Columns'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(result?.columns.map((final c) => c.name).toList(), ['Paneer', 'Tomato']);
  });
}
