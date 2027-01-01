import 'package:flutter_test/flutter_test.dart';
import 'package:vyapariq/core/utils/custom_register_model.dart';
import 'package:vyapariq/core/utils/restaurant_purchase_model.dart';

void main() {
  group('RestaurantPurchaseSheet', () {
    test('computes daily kg totals, rupee totals, avg rate/kg, and rate spike alerts', () {
      final cfg = PurchaseSheetConfig(
        setupCompleted: true,
        columns: [
          PurchaseColumn(id: 'ing_paneer', name: 'Paneer', unit: 'kg'),
          PurchaseColumn(id: 'ing_tomato', name: 'Tomato', unit: 'kg'),
          PurchaseColumn(id: 'ing_oil', name: 'Cooking Oil', unit: 'L'),
        ],
      );

      final rows = [
        PurchaseDayRow(
          date: '2027-01-01',
          entries: {
            'ing_paneer': const PurchaseCellEntry(weightKg: 4, costPaise: 120000), // ₹300/kg
            'ing_tomato': const PurchaseCellEntry(weightKg: 10, costPaise: 30000), // ₹30/kg
            'ing_oil': const PurchaseCellEntry(weightKg: 5, costPaise: 70000), // L (excluded from kg sum)
          },
        ),
        PurchaseDayRow(
          date: '2027-01-02',
          entries: {
            'ing_paneer': const PurchaseCellEntry(weightKg: 2, costPaise: 60000), // ₹300/kg
            'ing_tomato': const PurchaseCellEntry(weightKg: 5, costPaise: 25000), // ₹50/kg (+67% spike!)
          },
        ),
      ];

      expect(rows.first.dayTotalKg(cfg.columns), 14.0);
      expect(rows.first.dayTotalCostPaise(cfg.columns), 220000);

      final summary = PurchaseSheetSummary.compute(config: cfg, rows: rows);
      expect(summary.dayCount, 2);
      expect(summary.totalCostPaise, 305000);
      expect(summary.totalKg, 21.0); // 4+10+2+5 kg (excludes 5 L oil)
      expect(summary.topSpendItem?.name, 'Paneer');
      expect(summary.biggestRateSpike?.name, 'Tomato');
      expect(summary.biggestRateSpike!.latestSpikePercent!.round(), 67);

      final fcPct = PurchaseSheetSummary.computeFoodCostPercent(
        purchaseCostPaise: 85000,
        netSalesPaise: 250000,
      );
      expect(fcPct, closeTo(34.0, 0.01));
    });

    test('exports RFC-4180 CSV with UTF-8 BOM and round-trips JSON safely', () {
      final cfg = PurchaseSheetConfig.defaultIndianRestaurant();
      final row = PurchaseDayRow(
        date: '2027-01-02',
        entries: {
          'ing_paneer': const PurchaseCellEntry(weightKg: 3.5, costPaise: 105000),
        },
        note: 'Morning mandi',
      );
      final restored = PurchaseDayRow.fromJson(row.toJson());
      expect(restored.date, '2027-01-02');
      expect(restored.entries['ing_paneer']?.weightKg, 3.5);
      expect(restored.entries['ing_paneer']?.costPaise, 105000);
      expect(restored.note, 'Morning mandi');

      final csv = exportPurchasesToCsv(config: cfg, rows: [row]);
      expect(csv.startsWith('\uFEFFdate,'), isTrue);
      expect(csv.contains('Paneer_kg,Paneer_inr'), isTrue);
      expect(csv.contains('3.5,1050'), isTrue);
      expect(csv.contains('Morning mandi'), isTrue);
    });

    test('restaurant register tracks dine-in, takeaway, and delivery channel mix', () {
      final cfg = RegisterSheetConfig.defaultForCategory('restaurant');
      final rows = [
        RegisterRow(
          id: 'r1',
          time: '13:15',
          orderChannel: 'dine_in',
          itemQty: {'itm_thali': 2}, // ₹500
          staffWorked: {'stf_1': 1},
        ),
        RegisterRow(
          id: 'r2',
          time: '13:45',
          orderChannel: 'delivery',
          itemQty: {'itm_paneer': 1}, // ₹220
          staffWorked: {'stf_2': 1},
        ),
        RegisterRow(
          id: 'r3',
          time: '20:10',
          orderChannel: 'takeaway',
          itemQty: {'itm_dal': 1}, // ₹160
          staffWorked: {'stf_1': 1},
        ),
      ];
      final summary = RegisterDaySummary.compute(config: cfg, rows: rows);
      expect(summary.topChannel, 'dine_in');
      expect(summary.channelMixPaise['dine_in'], 50000);
      expect(summary.channelMixPaise['delivery'], 220000 ~/ 10);
      expect(summary.channelMixPaise['takeaway'], 16000);
      expect(
        exportRegisterDayToCsv(
          isoDate: '2027-01-02',
          config: cfg,
          rows: rows,
          includeChannel: true,
        ).contains('Channel'),
        isTrue,
      );
    });
  });
}
