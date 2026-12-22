import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../data/models/report_model.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/providers/shopkeeper_providers.dart';
import '../../../../presentation/shared/widgets/common_components.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';
import '../../../../presentation/shared/widgets/vyapar_components.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) => _initData());
  }

  Future<void> _initData() async {
    var business = ref.read(selectedBusinessProvider);
    if (business == null) {
      final res = await ref.read(businessRepositoryProvider).getCurrentUserBusiness();
      res.fold((final _) {}, (final b) {
        business = b;
        ref.read(selectedBusinessProvider.notifier).state = b;
      });
    }
    if (business != null && mounted) {
      await ref.read(reportsProvider.notifier).loadReports(business!.id);
    }
  }

  @override
  Widget build(final BuildContext context) {
    final business = ref.watch(selectedBusinessProvider);
    final reportsState = ref.watch(reportsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).t('reports')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/shopkeeper/home'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (business != null) {
                ref.read(reportsProvider.notifier).loadReports(business.id);
              }
            },
          ),
        ],
      ),
      body: business == null
          ? const EmptyState(title: 'No Business Selected', message: 'Please select a business')
          : reportsState.when(
              data: (final state) => _buildReportsList(context, state),
              loading: _buildLoadingState,
              error: (final error, final stack) => ErrorBanner(
                message: 'Failed to load reports: $error',
                onRetry: () {
                  ref.read(reportsProvider.notifier).loadReports(business.id);
                },
              ),
            ),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      children: List.generate(10, (final _) => Padding(
        padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
        child: SkeletonLoader(
          width: double.infinity,
          height: 150,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        ),
      )),
    );
  }

  Widget _buildReportsList(final BuildContext context, final ReportsState state) {
    final reports = state.reports;

    if (reports.isEmpty) {
      return const EmptyState(
        title: 'No Reports Available',
        message: 'Published reports will appear here when your admin creates them',
        icon: Icons.description_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final business = ref.read(selectedBusinessProvider);
        if (business != null) {
          await ref.read(reportsProvider.notifier).loadReports(business.id);
        }
      },
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppDimensions.spacingMd),
            itemCount: reports.length + 1,
            itemBuilder: (final context, final index) {
              if (index == 0) {
                return const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: VyaparSectionHeader(
                    kicker: 'Archive & Downloads',
                    title: 'Published Business Reports',
                    subtitle: 'Verified reports prepared by your VyaparIQ Analyst',
                  ),
                );
              }
              final report = reports[index - 1];
              return ReportCard(
                report: report,
                onTap: () => context.go('/shopkeeper/reports/${report.id}'),
                onDownload: () => _downloadReport(report),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _downloadReport(final ReportModel report) async {
    final business = ref.read(selectedBusinessProvider);
    if (business == null) return;

    final content = report.content?.toJson() ?? {};
    
    final result = await ref.read(reportsProvider.notifier).downloadPdf(
      reportId: report.id,
      businessId: business.id,
      businessName: business.businessName,
      reportName: report.reportName,
      periodStart: report.periodStart.toIso8601String().split('T').first,
      periodEnd: report.periodEnd.toIso8601String().split('T').first,
      reportContent: content,
      logoPath: business.logoUrl,
    );

    await result.fold(
      (final _) async {
        // Zero-cost local PDF fallback using package:pdf + package:printing
        await _generateLocalPdf(business.businessName, report);
      },
      (final path) async {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Report downloaded successfully'), backgroundColor: AppColors.success),
          );
        }
      },
    );
  }

  Future<void> _generateLocalPdf(final String businessName, final ReportModel report) async {
    final doc = pw.Document();
    final content = report.content;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (final pw.Context ctx) => [
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('VyaparIQ — Intelligence for Every Business',
                    style: pw.TextStyle(fontSize: 10, color: PdfColors.teal700, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 4),
                pw.Text(businessName, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                pw.Text('${report.reportName} (${report.periodLabel})',
                    style: const pw.TextStyle(fontSize: 13, color: PdfColors.grey700)),
              ],
            ),
          ),
          if (content?.executiveSummary != null && content!.executiveSummary!.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text('Executive Summary', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Text(content.executiveSummary!),
          ],
          if (content != null && content.kpis.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text('Key Performance Indicators', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: ['Metric', 'Value', 'Comparison'],
              data: content.kpis
                  .map((final k) => [k.label, k.value, k.comparisonValue ?? '-'])
                  .toList(),
            ),
          ],
          if (content != null && content.insights.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text('Business Insights', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),
            ...content.insights.map((final i) => pw.Bullet(text: '${i.title}: ${i.description}')),
          ],
          if (content != null && content.recommendations.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text('Recommendations', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),
            ...content.recommendations
                .map((final r) => pw.Bullet(text: '[${r.priority.toUpperCase()}] ${r.title}: ${r.description}')),
          ],
        ],
      ),
    );

    await Printing.layoutPdf(
      name: '${businessName}_${report.reportName}.pdf',
      onLayout: (final format) async => doc.save(),
    );
  }
}