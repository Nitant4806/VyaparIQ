import 'package:flutter_test/flutter_test.dart';
import 'package:vyapariq/core/utils/data_sheet_csv.dart';

void main() {
  group('DataSheetCsv formulas & validation', () {
    test('computes net sales, AOV, and item margin accurately in paise', () {
      final net = DataSheetCsv.computeNetSalesPaise(
        grossPaise: 150000,
        discountsPaise: 12000,
        refundsPaise: 8000,
      );
      expect(net, 130000);
      expect(DataSheetCsv.computeAovPaise(netSalesPaise: net, orders: 10), 13000);
      expect(DataSheetCsv.computeAovPaise(netSalesPaise: net, orders: 0), 0);

      expect(
        DataSheetCsv.computeUnitMarginPaise(sellingPricePaise: 25000, unitCostPaise: 8000),
        17000,
      );
      expect(
        DataSheetCsv.computeUnitMarginPercent(sellingPricePaise: 25000, unitCostPaise: 8000),
        closeTo(68.0, 0.01),
      );
      expect(
        DataSheetCsv.computeUnitMarginPercent(sellingPricePaise: 25000, unitCostPaise: null),
        isNull,
      );
    });

    test('validates future dates, negative numbers, and excess discounts', () {
      final today = DateTime(2027, 1, 2);
      expect(
        DataSheetCsv.validateDailyRow(
          isoDate: '2027-01-01',
          grossPaise: 50000,
          orders: 5,
          discountsPaise: 2000,
          refundsPaise: 0,
          referenceToday: today,
        ),
        isNull,
      );
      expect(
        DataSheetCsv.validateDailyRow(
          isoDate: '2027-01-05',
          grossPaise: 50000,
          orders: 5,
          discountsPaise: 0,
          refundsPaise: 0,
          referenceToday: today,
        ),
        contains('Future date'),
      );
      expect(
        DataSheetCsv.validateDailyRow(
          isoDate: '2027-01-01',
          grossPaise: 5000,
          orders: 1,
          discountsPaise: 4000,
          refundsPaise: 2000,
          referenceToday: today,
        ),
        contains('exceed gross'),
      );
    });

    test('encodes and decodes Excel-safe CSV with BOM, quotes, and ₹ values', () {
      final csv = DataSheetCsv.encode(
        ['Date', 'Category', 'Amount'],
        [
          ['2027-01-01', 'Raw Materials, Dairy', '1,250.50'],
          ['2027-01-02', 'He said "fresh"', '₹900'],
        ],
      );
      expect(csv.startsWith('\uFEFF'), isTrue);

      final parsed = DataSheetCsv.decode(csv);
      expect(parsed.length, 3);
      expect(parsed[1][1], 'Raw Materials, Dairy');
      expect(parsed[2][1], 'He said "fresh"');
      expect(DataSheetCsv.parseRupeesToPaise(parsed[1][2]), 125050);
      expect(DataSheetCsv.parseRupeesToPaise(parsed[2][2]), 90000);
    });

    test('finds missing dates in a range', () {
      final missing = DataSheetCsv.findMissingDates(
        startDate: DateTime(2027, 1, 1),
        endDate: DateTime(2027, 1, 4),
        existingIsoDates: {'2027-01-01', '2027-01-03'},
      );
      expect(missing, ['2027-01-02', '2027-01-04']);
    });
  });
}
