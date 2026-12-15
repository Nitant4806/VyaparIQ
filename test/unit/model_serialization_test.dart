import 'package:flutter_test/flutter_test.dart';
import 'package:vyapariq/core/utils/extensions.dart';
import 'package:vyapariq/data/models/analytics_model.dart';
import 'package:vyapariq/data/models/import_model.dart';
import 'package:vyapariq/data/models/insight_model.dart';
import 'package:vyapariq/data/models/report_model.dart';
import 'package:vyapariq/data/models/transaction_model.dart';

void main() {
  group('Snake-case model serialization regression tests', () {
    test('ReportModel parses snake_case Supabase row and nested versions/content', () {
      final json = <String, dynamic>{
        'id': 'rep-1',
        'business_id': 'biz-1',
        'report_name': 'October Business Performance',
        'report_type': 'monthly',
        'period_start': '2026-10-01',
        'period_end': '2026-10-31',
        'status': 'published',
        'current_version': 2,
        'published_at': '2026-11-01T10:00:00Z',
        'created_by': 'admin-1',
        'created_at': '2026-10-31T18:00:00Z',
        'updated_at': '2026-11-01T10:00:00Z',
        'content': {
          'executive_summary': 'Strong festive season demand.',
          'methodology': 'Calculated in integer paise.',
          'data_limitations': 'Cost data absent.',
          'kpis': [
            {
              'key': 'net_revenue',
              'label': 'Net Revenue',
              'value': '₹2,65,000',
              'growth_percent': 14.5,
              'trend': 'up',
            }
          ],
          'charts': <dynamic>[],
          'insights': <dynamic>[],
          'recommendations': <dynamic>[],
        },
        'versions': [
          {
            'id': 'ver-2',
            'report_id': 'rep-1',
            'version_number': 2,
            'created_by': 'admin-1',
            'created_at': '2026-11-01T10:00:00Z',
            'revision_reason': 'Fixed tax row',
            'report_content': {
              'executive_summary': 'Strong festive season demand.',
              'kpis': <dynamic>[],
              'charts': <dynamic>[],
              'insights': <dynamic>[],
              'recommendations': <dynamic>[],
            },
          }
        ],
      };

      final report = ReportModel.fromJson(json);
      expect(report.id, 'rep-1');
      expect(report.reportName, 'October Business Performance');
      expect(report.currentVersion, 2);
      expect(report.content?.executiveSummary, 'Strong festive season demand.');
      expect(report.content?.dataLimitations, 'Cost data absent.');
      expect(report.content?.kpis.first.growthPercent, 14.5);
      expect(report.versions?.length, 1);
      expect(report.versions?.first.revisionReason, 'Fixed tax row');
    });

    test('TransactionModel parses snake_case row and normalized timestamp', () {
      const txDate = '2026-10-15';
      const rawTime = '13:45:00';
      final normalizedJson = <String, dynamic>{
        'id': 'tx-1',
        'business_id': 'biz-1',
        'transaction_reference': 'INV-1001',
        'transaction_date': txDate,
        'transaction_time': '${txDate}T$rawTime',
        'gross_amount_paise': 25000,
        'discount_paise': 2500,
        'refund_paise': 0,
        'payment_method': 'upi',
        'created_at': '2026-10-15T13:45:05Z',
        'updated_at': '2026-10-15T13:45:05Z',
        'items': [
          {
            'id': 'item-1',
            'business_id': 'biz-1',
            'transaction_id': 'tx-1',
            'product_name': 'Gujarati Thali',
            'quantity': 1,
            'unit_price_paise': 25000,
            'discount_paise': 2500,
            'line_total_paise': 22500,
            'created_at': '2026-10-15T13:45:05Z',
          }
        ],
      };

      final tx = TransactionModel.fromJson(normalizedJson);
      expect(tx.transactionReference, 'INV-1001');
      expect(tx.transactionTime?.hour, 13);
      expect(tx.netAmountPaise, 22500);
      expect(tx.items?.first.productName, 'Gujarati Thali');
    });

    test('InsightModel, RecommendationModel, DailySummaryModel, ImportPreviewModel parse snake_case JSON', () {
      final insight = InsightModel.fromJson({
        'id': 'ins-1',
        'business_id': 'biz-1',
        'title': 'Weekend Peak',
        'description': 'Saturday generates 40% higher revenue.',
        'confidence': 'high',
        'status': 'published',
        'created_at': '2026-10-20T09:00:00Z',
      });
      expect(insight.isPublished, isTrue);

      final today = DateTime.now();
      final rec = RecommendationModel.fromJson({
        'id': 'rec-1',
        'business_id': 'biz-1',
        'title': 'Weekday Combo Offer',
        'description': 'Bundle thali + chaas on Tuesday afternoons.',
        'priority': 'high',
        'status': 'approved',
        'success_metric': 'Weekday AOV',
        'start_date': today.toIso8601String(),
        'end_date': today.toIso8601String(),
        'created_at': '2026-10-20T09:00:00Z',
        'updated_at': '2026-10-20T09:00:00Z',
      });
      expect(rec.isApproved, isTrue);
      expect(rec.progressPercent.isNaN, isFalse);

      final summary = DailySummaryModel.fromJson({
        'id': 'sum-1',
        'business_id': 'biz-1',
        'summary_date': '2026-10-20',
        'total_sales_paise': 50000,
        'total_orders': 2,
        'net_sales_paise': 45000,
        'calculated_at': '2026-10-20T22:00:00Z',
      });
      expect(summary.netSalesPaise, 45000);

      final preview = ImportPreviewModel.fromJson({
        'headers': ['Bill No', 'Date', 'Total'],
        'rows': [
          {'Bill No': 'B-1', 'Date': '2026-10-20', 'Total': '250'}
        ],
        'total_rows': 1,
        'suggested_mapping': {'Bill No': 'transaction_reference'},
        'errors': <dynamic>[],
        'warnings': <dynamic>[],
      });
      expect(preview.totalRows, 1);
      expect(preview.suggestedMapping['Bill No'], 'transaction_reference');
    });
  });

  group('StringExtensions edge-case safety', () {
    test('truncate handles small maxLength without RangeError', () {
      expect('HelloWorld'.truncate(2), '..');
      expect('HelloWorld'.truncate(0), '');
      expect('Hi'.truncate(5), 'Hi');
    });

    test('maskedEmail handles empty local part safely', () {
      expect('@example.com'.maskedEmail, '@example.com');
      expect('ab@example.com'.maskedEmail, 'a***@example.com');
      expect('keshav@example.com'.maskedEmail, 'ke***@example.com');
    });
  });
}
