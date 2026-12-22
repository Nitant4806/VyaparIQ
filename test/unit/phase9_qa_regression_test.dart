import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vyapariq/core/constants/app_constants.dart';
import 'package:vyapariq/core/l10n/app_localizations.dart';
import 'package:vyapariq/data/models/report_model.dart';
import 'package:vyapariq/data/services/offline_sync_service.dart';
import 'package:vyapariq/data/services/report_pdf_builder.dart';

void main() {
  group('Phase 9 QA: Active Industry Constants', () {
    test('new onboarding exposes only restaurant, cafe, and salon', () {
      expect(AppConstants.businessCategories, ['restaurant', 'cafe', 'salon']);
      expect(AppConstants.allBusinessCategories, containsAll(['restaurant', 'cafe', 'salon', 'spa', 'gym']));
    });
  });

  group('Phase 9 QA: Localization Coverage (en / hi / gu)', () {
    const phase3Keys = [
      'target_tracker',
      'daily_mode',
      'monthly_mode',
      'offline_banner',
      'missing_yesterday',
      'edit_business',
      'export_my_data',
      'export_my_data_sub',
      'sync_now',
    ];

    test('all Phase 3 keys resolve to non-empty strings across en, hi, and gu', () {
      const en = AppLocalizations(Locale('en'));
      const hi = AppLocalizations(Locale('hi'));
      const gu = AppLocalizations(Locale('gu'));

      for (final key in phase3Keys) {
        expect(en.t(key), isNot(key));
        expect(hi.t(key), isNot(key));
        expect(gu.t(key), isNot(key));
        expect(hi.t(key), isNot(en.t(key)));
        expect(gu.t(key), isNot(en.t(key)));
      }
    });
  });

  group('Phase 9 QA: OfflineSyncService Queue & Tenant Isolation', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('deduplicates by (business_id, date) and isolates tenants', () async {
      await OfflineSyncService.enqueueDailySummary({
        'business_id': 'biz-a',
        'p_summary_date': '2026-12-20',
        'p_total_sales_paise': 100000,
        'p_total_orders': 5,
      });
      await OfflineSyncService.enqueueDailySummary({
        'business_id': 'biz-a',
        'p_summary_date': '2026-12-20',
        'p_total_sales_paise': 150000,
        'p_total_orders': 7,
      });
      await OfflineSyncService.enqueueDailySummary({
        'business_id': 'biz-b',
        'p_summary_date': '2026-12-20',
        'p_total_sales_paise': 80000,
        'p_total_orders': 3,
      });

      final bizA = await OfflineSyncService.getQueuedEntries('biz-a');
      final bizB = await OfflineSyncService.getQueuedEntries('biz-b');

      expect(bizA, hasLength(1));
      expect(bizA.first['p_total_sales_paise'], 150000);
      expect(bizB, hasLength(1));
      expect(bizB.first['p_total_sales_paise'], 80000);
      expect(await OfflineSyncService.getPendingCount('biz-c'), 0);
    });
  });

  group('Phase 9 QA: ReportPdfBuilder', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    test('generates valid non-empty PDF bytes with %PDF- header', () async {
      final report = ReportModel(
        id: 'rep-1',
        businessId: 'biz-1',
        reportName: 'Monthly Performance — Dec 2026',
        reportType: 'monthly',
        periodStart: DateTime(2026, 12, 1),
        periodEnd: DateTime(2026, 12, 31),
        status: 'published',
        currentVersion: 1,
        createdBy: 'admin-1',
        createdAt: DateTime(2026, 12, 31),
        updatedAt: DateTime(2026, 12, 31),
      );
      const content = ReportContentModel(
        executiveSummary: 'Net revenue reached ₹2,75,000 across 300 orders. मासिक आय • માસિક આવક',
        kpis: [
          KpiCardModel(key: 'net', label: 'Net Revenue', value: '₹2,75,000', growthPercent: 8.5),
          KpiCardModel(key: 'aov', label: 'AOV', value: '₹916.67'),
        ],
        charts: [],
        insights: [],
        recommendations: [],
        methodology: 'Computed in integer paise from validated transactions.',
        dataLimitations: 'Cost margins pending recipe upload.',
      );

      final bytes = await ReportPdfBuilder.buildReportPdf(
        businessName: 'Spice Kitchen',
        businessCategory: 'restaurant',
        report: report,
        content: content,
      );

      expect(bytes, isNotEmpty);
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    });
  });
}
