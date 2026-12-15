import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../data/models/report_model.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/providers/shopkeeper_providers.dart';
import '../../../../presentation/shared/widgets/chart_widgets.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/kpi_card.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';

class ReportDetailScreen extends ConsumerStatefulWidget {
  final String reportId;

  const ReportDetailScreen({super.key, required this.reportId});

  @override
  ConsumerState<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends ConsumerState<ReportDetailScreen> {
  ReportModel? _report;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() => _isLoading = true);
    try {
      final result = await ref.read(reportsProvider.notifier).getReportDetail(widget.reportId);
      result.fold(
        (final failure) {
          setState(() {
            _errorMessage = failure.message;
            _isLoading = false;
          });
        },
        (final report) {
          setState(() {
            _report = report;
            _isLoading = false;
          });
        },
      );
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(final BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Detail'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/shopkeeper/reports'),
        ),
        actions: [
          if (_report != null)
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: _downloadReport,
              tooltip: 'Download PDF',
            ),
        ],
      ),
      body: _isLoading
          ? _buildLoadingState()
          : _errorMessage != null
              ? ErrorBanner(
                  message: _errorMessage!,
                  onRetry: _loadReport,
                )
              : _report == null
                  ? const EmptyState(title: 'Report Not Found', message: 'The requested report could not be found')
                  : _buildReportDetail(context, _report!),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      children: [
        SkeletonLoader(width: double.infinity, height: 150, borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
        const SizedBox(height: AppDimensions.spacingMd),
        SkeletonLoader(width: double.infinity, height: 200, borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
        const SizedBox(height: AppDimensions.spacingMd),
        SkeletonLoader(width: double.infinity, height: 150, borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
      ],
    );
  }

  Widget _buildReportDetail(final BuildContext context, final ReportModel report) {
    final theme = Theme.of(context);
    final content = report.content;

    return RefreshIndicator(
      onRefresh: _loadReport,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Report Header
            _buildReportHeader(context, report),
            
            const SizedBox(height: AppDimensions.spacingLg),
            
            // Executive Summary
            if (content?.executiveSummary != null && content!.executiveSummary!.isNotEmpty) ...[
              _buildSection(
                context,
                'Executive Summary',
                Icons.description,
                child: Text(content.executiveSummary!, style: theme.textTheme.bodyLarge),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
            ],
            
            // KPIs
            if (content?.kpis != null && content!.kpis.isNotEmpty) ...[
              _buildSection(
                context,
                'Key Performance Indicators',
                Icons.analytics,
                child: KPICardGrid(
                  kpis: content.kpis
                      .map((final kpi) => KPICardModel(
                            key: kpi.key,
                            label: kpi.label,
                            value: kpi.value,
                            comparisonValue: kpi.comparisonValue,
                            comparisonLabel: kpi.comparisonLabel,
                            growthPercent: kpi.growthPercent,
                            trend: kpi.trend,
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
            ],
            
            // Charts
            if (content?.charts != null && content!.charts.isNotEmpty) ...[
              _buildSection(
                context,
                'Charts & Visualizations',
                Icons.bar_chart,
                child: Column(
                  children: content.charts.map((final chart) => Padding(
                    padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
                    child: _buildChartWidget(context, chart),
                  )).toList(),
                ),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
            ],
            
            // Insights
            if (content?.insights != null && content!.insights.isNotEmpty) ...[
              _buildSection(
                context,
                'Insights',
                Icons.lightbulb,
                child: Column(
                  children: content.insights.map((final insight) => Padding(
                    padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
                    child: _InsightDetailTile(insight: insight),
                  )).toList(),
                ),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
            ],
            
            // Recommendations
            if (content?.recommendations != null && content!.recommendations.isNotEmpty) ...[
              _buildSection(
                context,
                'Recommendations',
                Icons.recommend,
                child: Column(
                  children: content.recommendations.map((final rec) => Padding(
                    padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
                    child: _RecommendationDetailTile(recommendation: rec),
                  )).toList(),
                ),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
            ],
            
            // Methodology
            if (content?.methodology != null && content!.methodology!.isNotEmpty) ...[
              _buildSection(
                context,
                'Methodology',
                Icons.science,
                child: Text(content.methodology!, style: theme.textTheme.bodyLarge),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
            ],
            
            // Data Limitations
            if (content?.dataLimitations != null && content!.dataLimitations!.isNotEmpty) ...[
              _buildSection(
                context,
                'Data Limitations',
                Icons.warning,
                child: Text(content.dataLimitations!, style: theme.textTheme.bodyLarge),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReportHeader(final BuildContext context, final ReportModel report) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getReportStatusColor().withValues( alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                  child: Icon(
                    _getReportTypeIcon(report.reportType),
                    size: 28,
                    color: _getReportStatusColor(),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.reportName,
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _buildStatusChip(report.status),
                          const SizedBox(width: 8),
                          Text(
                            report.reportType.capitalize,
                            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Text(
                  report.periodLabel,
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 24),
                if (report.publishedAt != null) ...[
                  Icon(Icons.publish, size: 16, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Text(
                    'Published ${_formatDate(report.publishedAt!)}',
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(final BuildContext context, final String title, final IconData icon, {required final Widget child}) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildChartWidget(final BuildContext context, final ChartDataModel chart) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (chart.title.isNotEmpty) ...[
              Text(chart.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: AppDimensions.spacingSm),
            ],
            if (chart.description != null && chart.description!.isNotEmpty) ...[
              Text(chart.description!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: AppDimensions.spacingSm),
            ],
            _renderChart(chart),
          ],
        ),
      ),
    );
  }

  Widget _renderChart(final ChartDataModel chart) {
    switch (chart.type) {
      case 'line':
        return LineChartWidget(
          data: {for (final s in chart.series) for (final p in s.data) p.x: p.y.toInt()},
          title: '',
          height: 200,
        );
      case 'bar':
        return BarChartWidget(
          data: {for (final s in chart.series) for (final p in s.data) p.x: p.y.toInt()},
          title: '',
          height: 200,
        );
      case 'pie':
        return PieChartWidget(
          data: {for (final s in chart.series) for (final p in s.data) p.x: p.y.toInt()},
          title: '',
          height: 200,
        );
      case 'area':
        return LineChartWidget(
          data: {for (final s in chart.series) for (final p in s.data) p.x: p.y.toInt()},
          title: '',
          height: 200,
        );
      default:
        return SizedBox(
          height: 200,
          child: Center(child: Text('Chart type "${chart.type}" not supported')),
        );
    }
  }

  Widget _InsightDetailTile({required final InsightSummaryModel insight}) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.info.withValues( alpha: 0.05),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.info.withValues( alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues( alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: const Icon(Icons.analytics, color: AppColors.info, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  insight.title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (insight.confidence != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getConfidenceColor(insight.confidence!).withValues( alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                  child: Text(
                    insight.confidence!.capitalize,
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: _getConfidenceColor(insight.confidence!)),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(insight.description, style: theme.textTheme.bodyMedium),
          if (insight.evidence != null)
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingSm),
              margin: const EdgeInsets.only(top: AppDimensions.spacingSm),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 14, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Evidence: ${insight.evidence}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _RecommendationDetailTile({required final RecommendationSummaryModel recommendation}) {
    final theme = Theme.of(context);
    final priorityColor = _getPriorityColor(recommendation.priority);

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: priorityColor.withValues( alpha: 0.05),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border(
          left: BorderSide(color: priorityColor, width: 4),
          top: BorderSide(color: priorityColor.withValues( alpha: 0.2)),
          right: BorderSide(color: priorityColor.withValues( alpha: 0.2)),
          bottom: BorderSide(color: priorityColor.withValues( alpha: 0.2)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: priorityColor.withValues( alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: Text(
                  recommendation.priority.toUpperCase(),
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: priorityColor),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  recommendation.title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (recommendation.status != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getStatusColor(recommendation.status!).withValues( alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                  child: Text(
                    recommendation.status!.capitalize.replaceAll('_', ' '),
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: _getStatusColor(recommendation.status!)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(recommendation.description, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppDimensions.spacingSm),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              if (recommendation.successMetric != null)
                _InfoChip(icon: Icons.flag, label: 'Metric: ${recommendation.successMetric}'),
              if (recommendation.startDate != null)
                _InfoChip(icon: Icons.play_arrow, label: 'Start: ${_formatDate(recommendation.startDate!)}'),
              if (recommendation.endDate != null)
                _InfoChip(icon: Icons.stop, label: 'End: ${_formatDate(recommendation.endDate!)}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(final String status) {
    Color color;
    switch (status) {
      case 'published': color = AppColors.success;
      case 'draft': color = AppColors.warning;
      case 'archived': color = AppColors.textTertiaryLight;
      default: color = AppColors.primaryTeal;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues( alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      ),
      child: Text(
        status.capitalize,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Color _getStatusColor(final String status) {
    switch (status) {
      case 'proposed': return AppColors.info;
      case 'approved': return AppColors.success;
      case 'in_progress': return AppColors.warning;
      case 'completed': return AppColors.primaryTeal;
      case 'evaluated': return AppColors.success;
      case 'cancelled': return AppColors.danger;
      default: return AppColors.textTertiaryLight;
    }
  }

  Color _getPriorityColor(final String priority) {
    switch (priority) {
      case 'critical': return AppColors.danger;
      case 'high': return AppColors.warning;
      case 'medium': return AppColors.primaryTeal;
      case 'low': return AppColors.success;
      default: return AppColors.primaryTeal;
    }
  }

  Color _getConfidenceColor(final String confidence) {
    switch (confidence) {
      case 'high': return AppColors.success;
      case 'medium': return AppColors.warning;
      case 'low': return AppColors.danger;
      default: return AppColors.textTertiaryLight;
    }
  }

  Color _getReportStatusColor() {
    switch (_report?.status) {
      case 'published': return AppColors.success;
      case 'draft': return AppColors.warning;
      case 'archived': return AppColors.textTertiaryLight;
      default: return AppColors.primaryTeal;
    }
  }

  IconData _getReportTypeIcon(final String type) {
    switch (type) {
      case 'daily': return Icons.calendar_view_day;
      case 'weekly': return Icons.calendar_view_week;
      case 'monthly': return Icons.calendar_month;
      case 'quarterly': return Icons.event;
      case 'custom': return Icons.description;
      case 'special': return Icons.star;
      default: return Icons.description;
    }
  }

  String _formatDate(final DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _downloadReport() async {
    final business = ref.read(selectedBusinessProvider);
    if (business == null || _report == null) return;

    // If Admin uploaded a PDF file for this report, download and open/share it directly
    final uploadedPdfPath = _report!.versions?.lastOrNull?.pdfFilePath ??
        _report!.content?.metadata?['uploaded_pdf_path']?.toString();
    if (uploadedPdfPath != null && uploadedPdfPath.isNotEmpty) {
      try {
        final pdfBytes = await Supabase.instance.client.storage.from('reports').download(uploadedPdfPath);
        await Printing.sharePdf(
          bytes: pdfBytes,
          filename: '${_report!.reportName.replaceAll(' ', '_')}.pdf',
        );
        return;
      } on Exception catch (_) {
        // Fall through to standard report download/local PDF generation
      }
    }

    final content = _report!.content?.toJson() ?? {};

    final result = await ref.read(reportsProvider.notifier).downloadPdf(
      reportId: _report!.id,
      businessId: business.id,
      businessName: business.businessName,
      reportName: _report!.reportName,
      periodStart: _report!.periodStart.toIso8601String().split('T').first,
      periodEnd: _report!.periodEnd.toIso8601String().split('T').first,
      reportContent: content,
      logoPath: business.logoUrl,
    );

    await result.fold(
      (final _) async {
        // Zero-cost local PDF fallback using package:pdf + package:printing
        await _generateLocalPdf(business.businessName, _report!);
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
          if (content?.methodology != null && content!.methodology!.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text('Methodology & Limitations', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
            pw.Text(content.methodology!),
            if (content.dataLimitations != null) pw.Text(content.dataLimitations!),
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

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}