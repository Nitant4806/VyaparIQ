import 'package:flutter_test/flutter_test.dart';
import 'package:vyapariq/core/utils/custom_register_model.dart';

void main() {
  group('Custom Register Engine (Salon / Café / Restaurant)', () {
    test('calculates row total, best service, staff workload & hourly rush', () {
      final config = RegisterSheetConfig(
        setupCompleted: true,
        items: [
          RegisterColumn(id: 'cut', name: 'Hair Cut', pricePaise: 30000),
          RegisterColumn(id: 'wash', name: 'Hair Wash', pricePaise: 10000),
          RegisterColumn(id: 'color', name: 'Hair Color', pricePaise: 120000),
        ],
        staff: [
          RegisterStaff(id: 's1', name: 'Kanubhai'),
          RegisterStaff(id: 's2', name: 'Jayeshbhai'),
        ],
      );

      final rows = [
        RegisterRow(
          id: 'r1',
          time: '10:15',
          itemQty: {'cut': 1, 'wash': 1},
          discountPaise: 0,
          staffWorked: {'s1': 1},
        ),
        RegisterRow(
          id: 'r2',
          time: '11:30',
          itemQty: {'color': 1},
          discountPaise: 10000,
          staffWorked: {'s2': 1},
          paymentMethod: 'card',
        ),
        RegisterRow(
          id: 'r3',
          time: '11:50',
          itemQty: {'cut': 1},
          discountPaise: 0,
          staffWorked: {'s2': 1},
        ),
      ];

      expect(rows[0].netPaise(config.items), 40000);
      expect(rows[1].netPaise(config.items), 110000);
      expect(rows[2].netPaise(config.items), 30000);

      final summary = RegisterDaySummary.compute(config: config, rows: rows);
      expect(summary.billCount, 3);
      expect(summary.grossPaise, 190000);
      expect(summary.discountPaise, 10000);
      expect(summary.netPaise, 180000);
      expect(summary.aovPaise, 60000);
      expect(summary.topItem?.name, 'Hair Color');
      expect(summary.topStaff?.name, 'Jayeshbhai');
      expect(summary.topStaff?.billsServed, 2);
      expect(summary.lowestStaff?.name, 'Kanubhai');
      expect(summary.lowestStaff?.billsServed, 1);
      expect(summary.peakHour, 11);
      expect(summary.hourlyBills[11], 2);

      final csv = exportRegisterDayToCsv(
        isoDate: '2027-01-02',
        config: config,
        rows: rows,
      );
      expect(csv, contains('Hair Cut (300)'));
      expect(csv, contains('Kanubhai'));
      expect(csv, contains('Jayeshbhai'));
      expect(csv, contains('1100'));
    });

    test('JSON round-trips config and rows cleanly', () {
      final cfg = RegisterSheetConfig.defaultForCategory('salon');
      final decoded = RegisterSheetConfig.fromJson(cfg.toJson());
      expect(decoded.items.length, cfg.items.length);
      expect(decoded.staff.first.name, 'Kanubhai');
    });

    test('detects New, Returning (phone/name), and Guest accurately', () {
      final config = RegisterSheetConfig(
        setupCompleted: true,
        items: [RegisterColumn(id: 'cut', name: 'Hair Cut', pricePaise: 30000)],
        staff: [RegisterStaff(id: 's1', name: 'Kanubhai')],
      );
      final summary = RegisterDaySummary.compute(
        config: config,
        previouslySeenCustomerKeys: {'9876543210'},
        rows: [
          RegisterRow(id: '1', time: '10:00', customerRef: '+91 98765-43210', itemQty: {'cut': 1}),
          RegisterRow(id: '2', time: '11:00', customerRef: 'Meet Patel', itemQty: {'cut': 1}),
          RegisterRow(id: '3', time: '12:00', customerRef: '', itemQty: {'cut': 1}),
        ],
      );
      expect(summary.returningCustomers, 1);
      expect(summary.newCustomers, 1);
      expect(summary.guestBills, 1);
      expect(summary.repeatRatePercent, closeTo(50.0, 0.1));
    });
  });
}
