import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/errors/app_exceptions.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../data/models/report_model.dart';
import '../../../../data/services/audit_log_service.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';

class ReportEditorScreen extends ConsumerStatefulWidget {
  final String businessId;
  final String reportId;

  const ReportEditorScreen({
    super.key,
    required this.businessId,
    required this.reportId,
  });

  @override
  ConsumerState<ReportEditorScreen> createState() => _ReportEditorScreenState();
}

class _ReportEditorScreenState extends ConsumerState<ReportEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _executiveSummaryController = TextEditingController();
  final _methodologyController = TextEditingController();
  final _limitationsController = TextEditingController();
  
  ReportModel? _report;
  ReportContentModel? _content;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isGeneratingPdf = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _executiveSummaryController.dispose();
    _methodologyController.dispose();
    _limitationsController.dispose();
    super.dispose();
  }

  Future<void> _loadReport() async {
    setState(() => _isLoading = true);
    try {
      final result = await ref.read(reportRepositoryProvider).getReportById(widget.reportId);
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
            _content = report.content ??
                const ReportContentModel(kpis: [], charts: [], insights: [], recommendations: []);
            _nameController.text = report.reportName;
            _executiveSummaryController.text = report.content?.executiveSummary ?? '';
            _methodologyController.text = report.content?.methodology ?? '';
            _limitationsController.text = report.content?.dataLimitations ?? '';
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
        title: const Text('Report Editor'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin/businesses'),
        ),
        actions: [
          if (_report != null && _report!.isPublished)
            IconButton(
              icon: const Icon(Icons.visibility),
              onPressed: _previewReport,
              tooltip: 'Preview Report',
            ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _isGeneratingPdf ? null : _generatePdf,
            tooltip: 'Generate PDF',
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (final context) => [
              PopupMenuItem(
                value: 'save_draft',
                enabled: !_isSaving,
                child: const Row(children: [Icon(Icons.save), SizedBox(width: 8), Text('Save Draft')]),
              ),
              if (_report != null && _report!.isDraft)
                PopupMenuItem(
                  value: 'publish',
                  enabled: !_isSaving,
                  child: const Row(children: [Icon(Icons.publish), SizedBox(width: 8), Text('Publish')]),
                ),
              if (_report != null && _report!.isPublished)
                PopupMenuItem(
                  value: 'archive',
                  enabled: !_isSaving,
                  child: const Row(children: [Icon(Icons.archive), SizedBox(width: 8), Text('Archive')]),
                ),
              const PopupMenuItem(
                value: 'create_version',
                child: Row(children: [Icon(Icons.history), SizedBox(width: 8), Text('Create Version')]),
              ),
            ],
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
              : Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppDimensions.spacingMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Report Header
                        _buildReportHeader(),
                        const SizedBox(height: AppDimensions.spacingLg),
                        
                        // Executive Summary
                        _buildSection(
                          'Executive Summary',
                          Icons.description,
                          child: TextFormField(
                            controller: _executiveSummaryController,
                            decoration: const InputDecoration(
                              hintText: 'Write a brief executive summary...',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 5,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingLg),
                        
                        // KPIs
                        _buildSection(
                          'Key Performance Indicators',
                          Icons.analytics,
                          child: _buildKPIEditor(),
                        ),
                        const SizedBox(height: AppDimensions.spacingLg),
                        
                        // Charts
                        _buildSection(
                          'Charts & Visualizations',
                          Icons.bar_chart,
                          child: _buildChartsEditor(),
                        ),
                        const SizedBox(height: AppDimensions.spacingLg),
                        
                        // Insights
                        _buildSection(
                          'Insights',
                          Icons.lightbulb,
                          child: _buildInsightsEditor(),
                        ),
                        const SizedBox(height: AppDimensions.spacingLg),
                        
                        // Recommendations
                        _buildSection(
                          'Recommendations',
                          Icons.recommend,
                          child: _buildRecommendationsEditor(),
                        ),
                        const SizedBox(height: AppDimensions.spacingLg),
                        
                        // Methodology & Limitations
                        _buildSection(
                          'Methodology',
                          Icons.science,
                          child: TextFormField(
                            controller: _methodologyController,
                            decoration: const InputDecoration(
                              hintText: 'Describe the methodology used...',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 3,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingMd),
                        _buildSection(
                          'Data Limitations',
                          Icons.warning,
                          child: TextFormField(
                            controller: _limitationsController,
                            decoration: const InputDecoration(
                              hintText: 'Note any data limitations or assumptions...',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 3,
                          ),
                        ),
                        
                        const SizedBox(height: AppDimensions.spacingXl),
                        
                        // Action Buttons
                        _buildActionButtons(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      children: const [
        SkeletonLoader(width: double.infinity, height: 100),
        SizedBox(height: AppDimensions.spacingMd),
        SkeletonLoader(width: double.infinity, height: 150),
        SizedBox(height: AppDimensions.spacingMd),
        SkeletonLoader(width: double.infinity, height: 200),
      ],
    );
  }

  Widget _buildReportHeader() {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Report Name *',
                      border: InputBorder.none,
                    ),
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    validator: (final v) => v?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
                if (_report != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor().withValues( alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    ),
                    child: Text(
                      _report!.statusDisplay,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _getStatusColor(),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            if (_report != null) ...[
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Text(
                    'Period: ${_report!.periodLabel}',
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(width: 24),
                  Icon(Icons.tag, size: 16, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Text(
                    'Type: ${_report!.reportType.capitalize}',
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
              if (_report!.publishedAt != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.publish, size: 16, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Text(
                      'Published: ${_formatDateTime(_report!.publishedAt!)}',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSection(final String title, final IconData icon, {required final Widget child}) {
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

  Widget _buildKPIEditor() {
    final theme = Theme.of(context);
    final kpis = _content?.kpis ?? [];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('KPI Cards', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            TextButton.icon(
              onPressed: _addKPI,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add KPI'),
            ),
          ],
        ),
        if (kpis.isEmpty)
          EmptyState(
            title: 'No KPIs Added',
            message: 'Add key metrics to display on the report',
            action: FilledButton.icon(
              onPressed: _addKPI,
              icon: const Icon(Icons.add),
              label: const Text('Add KPI'),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: kpis.length,
            separatorBuilder: (final _, final __) => const SizedBox(height: 8),
            itemBuilder: (final context, final index) => _KPIEditorTile(
              index: index,
              kpi: kpis[index],
              onDelete: () => _deleteKPI(index),
              onUpdate: (final updated) => _updateKPI(index, updated),
            ),
          ),
      ],
    );
  }

  Widget _buildChartsEditor() {
    final theme = Theme.of(context);
    final charts = _content?.charts ?? [];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Charts', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            TextButton.icon(
              onPressed: _addChart,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Chart'),
            ),
          ],
        ),
        if (charts.isEmpty)
          EmptyState(
            title: 'No Charts Added',
            message: 'Add visualizations to the report',
            action: FilledButton.icon(
              onPressed: _addChart,
              icon: const Icon(Icons.add),
              label: const Text('Add Chart'),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: charts.length,
            separatorBuilder: (final _, final __) => const SizedBox(height: 8),
            itemBuilder: (final context, final index) => _ChartEditorTile(
              index: index,
              chart: charts[index],
              onDelete: () => _deleteChart(index),
              onUpdate: (final updated) => _updateChart(index, updated),
            ),
          ),
      ],
    );
  }

  Widget _buildInsightsEditor() {
    final theme = Theme.of(context);
    final insights = _content?.insights ?? [];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Insights', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            TextButton.icon(
              onPressed: _addInsight,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Insight'),
            ),
          ],
        ),
        if (insights.isEmpty)
          EmptyState(
            title: 'No Insights Added',
            message: 'Add data-driven insights for the business owner',
            action: FilledButton.icon(
              onPressed: _addInsight,
              icon: const Icon(Icons.add),
              label: const Text('Add Insight'),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: insights.length,
            separatorBuilder: (final _, final __) => const SizedBox(height: 8),
            itemBuilder: (final context, final index) => _InsightEditorTile(
              index: index,
              insight: insights[index],
              onDelete: () => _deleteInsight(index),
              onUpdate: (final updated) => _updateInsight(index, updated),
            ),
          ),
      ],
    );
  }

  Widget _buildRecommendationsEditor() {
    final theme = Theme.of(context);
    final recommendations = _content?.recommendations ?? [];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recommendations', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            TextButton.icon(
              onPressed: _addRecommendation,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Recommendation'),
            ),
          ],
        ),
        if (recommendations.isEmpty)
          EmptyState(
            title: 'No Recommendations Added',
            message: 'Add actionable recommendations for the business owner',
            action: FilledButton.icon(
              onPressed: _addRecommendation,
              icon: const Icon(Icons.add),
              label: const Text('Add Recommendation'),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recommendations.length,
            separatorBuilder: (final _, final __) => const SizedBox(height: 8),
            itemBuilder: (final context, final index) => _RecommendationEditorTile(
              index: index,
              recommendation: recommendations[index],
              onDelete: () => _deleteRecommendation(index),
              onUpdate: (final updated) => _updateRecommendation(index, updated),
            ),
          ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isSaving ? null : () => context.go('/admin/businesses'),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: AppDimensions.spacingMd),
        Expanded(
          child: FilledButton(
            onPressed: _isSaving ? null : _saveDraft,
            child: _isSaving
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Save Draft'),
          ),
        ),
        const SizedBox(width: AppDimensions.spacingMd),
        if (_report != null && _report!.isDraft)
          Expanded(
            child: FilledButton(
              onPressed: _isSaving ? null : _publishReport,
              style: FilledButton.styleFrom(backgroundColor: AppColors.success),
              child: _isSaving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Publish'),
            ),
          ),
      ],
    );
  }

  // Editor tile widgets
  void _addKPI() {
    final newKpi = KpiCardModel(
      key: 'kpi_${DateTime.now().millisecondsSinceEpoch}',
      label: '',
      value: '',
      format: 'currency',
    );
    setState(() {
      _content = _content?.copyWith(kpis: [...(_content?.kpis ?? []), newKpi]);
    });
  }

  void _updateKPI(final int index, final KpiCardModel updated) {
    final kpis = List<KpiCardModel>.from(_content?.kpis ?? []);
    if (index < kpis.length) {
      kpis[index] = updated;
      setState(() {
        _content = _content?.copyWith(kpis: kpis);
      });
    }
  }

  void _deleteKPI(final int index) {
    final kpis = List<KpiCardModel>.from(_content?.kpis ?? []);
    if (index < kpis.length) {
      kpis.removeAt(index);
      setState(() {
        _content = _content?.copyWith(kpis: kpis);
      });
    }
  }

  void _addChart() {
    final base = _content ?? const ReportContentModel(kpis: [], charts: [], insights: [], recommendations: []);
    final newChart = ChartDataModel(
      id: 'chart_${DateTime.now().millisecondsSinceEpoch}',
      title: '',
      type: 'line',
      series: [],
    );
    setState(() {
      _content = base.copyWith(charts: [...base.charts, newChart]);
    });
  }

  void _updateChart(final int index, final ChartDataModel updated) {
    final base = _content ?? const ReportContentModel(kpis: [], charts: [], insights: [], recommendations: []);
    final charts = List<ChartDataModel>.from(base.charts);
    if (index < charts.length) {
      charts[index] = updated;
      setState(() {
        _content = base.copyWith(charts: charts);
      });
    }
  }

  void _deleteChart(final int index) {
    final charts = List<ChartDataModel>.from(_content?.charts ?? []);
    if (index < charts.length) {
      charts.removeAt(index);
      setState(() {
        _content = _content?.copyWith(charts: charts);
      });
    }
  }

  void _addInsight() {
    final base = _content ?? const ReportContentModel(kpis: [], charts: [], insights: [], recommendations: []);
    final newInsight = InsightSummaryModel(
      id: 'insight_${DateTime.now().millisecondsSinceEpoch}',
      title: '',
      description: '',
    );
    setState(() {
      _content = base.copyWith(insights: [...base.insights, newInsight]);
    });
  }

  void _updateInsight(final int index, final InsightSummaryModel updated) {
    final base = _content ?? const ReportContentModel(kpis: [], charts: [], insights: [], recommendations: []);
    final insights = List<InsightSummaryModel>.from(base.insights);
    if (index < insights.length) {
      insights[index] = updated;
      setState(() {
        _content = base.copyWith(insights: insights);
      });
    }
  }

  void _deleteInsight(final int index) {
    final insights = List<InsightSummaryModel>.from(_content?.insights ?? []);
    if (index < insights.length) {
      insights.removeAt(index);
      setState(() {
        _content = _content?.copyWith(insights: insights);
      });
    }
  }

  void _addRecommendation() {
    final base = _content ?? const ReportContentModel(kpis: [], charts: [], insights: [], recommendations: []);
    final newRec = RecommendationSummaryModel(
      id: 'rec_${DateTime.now().millisecondsSinceEpoch}',
      title: '',
      description: '',
      priority: 'medium',
    );
    setState(() {
      _content = base.copyWith(recommendations: [...base.recommendations, newRec]);
    });
  }

  void _updateRecommendation(final int index, final RecommendationSummaryModel updated) {
    final base = _content ?? const ReportContentModel(kpis: [], charts: [], insights: [], recommendations: []);
    final recs = List<RecommendationSummaryModel>.from(base.recommendations);
    if (index < recs.length) {
      recs[index] = updated;
      setState(() {
        _content = base.copyWith(recommendations: recs);
      });
    }
  }

  void _deleteRecommendation(final int index) {
    final recs = List<RecommendationSummaryModel>.from(_content?.recommendations ?? []);
    if (index < recs.length) {
      recs.removeAt(index);
      setState(() {
        _content = _content?.copyWith(recommendations: recs);
      });
    }
  }

  ReportContentModel _buildUpdatedContent() {
    final base = _content ?? const ReportContentModel(kpis: [], charts: [], insights: [], recommendations: []);
    return base.copyWith(
      executiveSummary: _executiveSummaryController.text.trim(),
      methodology: _methodologyController.text.trim(),
      dataLimitations: _limitationsController.text.trim(),
    );
  }

  Future<bool> _persistDraftEdits() async {
    final updatedContent = _buildUpdatedContent();
    _content = updatedContent;

    final repo = ref.read(reportRepositoryProvider);
    final updateMetaRes = await repo.updateReport(widget.reportId, {
      'report_name': _nameController.text.trim(),
    });
    String? errorMsg;
    updateMetaRes.fold(
      (final failure) => errorMsg = failure.message,
      (final _) {},
    );
    if (errorMsg != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save report details: $errorMsg'), backgroundColor: AppColors.danger),
        );
      }
      return false;
    }

    final versionRes = await repo.saveDraftContent(
      reportId: widget.reportId,
      content: updatedContent,
    );
    versionRes.fold(
      (final failure) => errorMsg = failure.message,
      (final _) {},
    );
    if (errorMsg != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save report content: $errorMsg'), backgroundColor: AppColors.danger),
        );
      }
      return false;
    }

    return true;
  }

  Future<void> _saveDraft() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final saved = await _persistDraftEdits();
      if (saved && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report saved as draft'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _publishReport() async {
    if (!_formKey.currentState!.validate()) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (final dialogCtx) => AlertDialog(
        title: const Text('Publish Report'),
        content: const Text('Are you sure you want to publish this report? The shopkeeper will be notified.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogCtx, true), child: const Text('Publish')),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSaving = true);

    try {
      final saved = await _persistDraftEdits();
      if (!saved) return;

      final pubRes = await ref.read(reportRepositoryProvider).publishReport(widget.reportId);
      pubRes.fold(
        (final failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to publish: ${failure.message}'), backgroundColor: AppColors.danger),
            );
          }
        },
        (final _) {
          AuditLogService.record(
            businessId: widget.businessId,
            action: 'publish',
            entityType: 'report',
            entityId: widget.reportId,
            newValues: {'title': _nameController.text.trim()},
            reason: 'Published report to shopkeeper',
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Report published successfully'), backgroundColor: AppColors.success),
            );
            context.go('/admin/businesses/${widget.businessId}/reports');
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to publish: $e'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _generatePdf() async {
    if (_report == null) return;

    setState(() => _isGeneratingPdf = true);

    try {
      final pdfPath = await ref.read(pdfServiceProvider).generateReportPdf(
        reportId: _report!.id,
        businessId: widget.businessId,
        businessName: _report!.businessName ?? '',
        reportName: _nameController.text.trim().isEmpty ? _report!.reportName : _nameController.text.trim(),
        periodStart: _report!.periodStart.toIso8601String().split('T').first,
        periodEnd: _report!.periodEnd.toIso8601String().split('T').first,
        reportContent: _buildUpdatedContent().toJson(),
        logoPath: _report!.businessName != null ? 'business-logos/${widget.businessId}/logo.png' : null,
      );

      pdfPath.fold(
        (final failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('PDF generation failed: ${failure.message}'), backgroundColor: AppColors.danger),
            );
          }
        },
        (final path) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('PDF generated: $path'), backgroundColor: AppColors.success),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF generation failed: $e'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  void _previewReport() {
    showDialog<void>(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        title: Text(_nameController.text.trim().isEmpty ? 'Report Preview' : _nameController.text.trim()),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_report != null)
                  Text(
                    'Period: ${_report!.periodLabel} • Status: ${_report!.statusDisplay} (v${_report!.currentVersion})',
                    style: Theme.of(dialogContext).textTheme.bodySmall,
                  ),
                const Divider(height: 20),
                const Text('Executive Summary', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(_executiveSummaryController.text.trim().isEmpty
                    ? 'No executive summary added yet.'
                    : _executiveSummaryController.text.trim()),
                if (_content != null && _content!.kpis.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('KPIs', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  ..._content!.kpis.map((final k) => Text('• ${k.label}: ${k.value}')),
                ],
                if (_content != null && _content!.insights.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Insights', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  ..._content!.insights.map((final i) => Text('• ${i.title}: ${i.description}')),
                ],
                if (_content != null && _content!.recommendations.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Recommendations', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  ..._content!.recommendations.map((final r) => Text('• [${r.priority}] ${r.title}: ${r.description}')),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(final String action) {
    switch (action) {
      case 'save_draft':
        _saveDraft();
      case 'publish':
        _publishReport();
      case 'archive':
        _archiveReport();
      case 'create_version':
        _createVersion();
    }
  }

  Future<void> _archiveReport() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (final context) => AlertDialog(
        title: const Text('Archive Report'),
        content: const Text('Are you sure you want to archive this report?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Archive')),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final archRes = await ref.read(reportRepositoryProvider).archiveReport(widget.reportId);
        archRes.fold(
          (final failure) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to archive: ${failure.message}'), backgroundColor: AppColors.danger),
              );
            }
          },
          (final _) {
            AuditLogService.record(
              businessId: widget.businessId,
              action: 'archive',
              entityType: 'report',
              entityId: widget.reportId,
              newValues: {'title': _nameController.text.trim()},
              reason: 'Archived report',
            );
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report archived'), backgroundColor: AppColors.success),
              );
              context.go('/admin/businesses/${widget.businessId}/reports');
            }
          },
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to archive: $e'), backgroundColor: AppColors.danger),
          );
        }
      }
    }
  }

  Future<void> _createVersion() async {
    final reasonController = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (final dialogCtx) => AlertDialog(
        title: const Text('Create New Version'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(labelText: 'Revision Reason'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, reasonController.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    reasonController.dispose();

    if (reason != null && reason.isNotEmpty) {
      try {
        final currentUser = Supabase.instance.client.auth.currentUser;
        if (currentUser == null) throw const SessionExpiredException();

        final version = ReportVersionModel(
          id: '', // Will be generated by database
          reportId: widget.reportId,
          versionNumber: (_report?.currentVersion ?? 0) + 1,
          reportContent: _buildUpdatedContent(),
          revisionReason: reason,
          createdBy: currentUser.id,
          createdAt: DateTime.now(),
        );
        final verRes = await ref.read(reportRepositoryProvider).createVersion(version);
        verRes.fold(
          (final failure) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to create version: ${failure.message}'), backgroundColor: AppColors.danger),
              );
            }
          },
          (final createdVer) {
            if (mounted) {
              setState(() {
                _report = _report?.copyWith(currentVersion: createdVer.versionNumber);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Version v${createdVer.versionNumber} created'), backgroundColor: AppColors.success),
              );
            }
          },
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to create version: $e'), backgroundColor: AppColors.danger),
          );
        }
      }
    }
  }

  Color _getStatusColor() {
    switch (_report?.status) {
      case 'published': return AppColors.success;
      case 'draft': return AppColors.warning;
      case 'archived': return AppColors.textTertiaryLight;
      default: return AppColors.primaryTeal;
    }
  }

  String _formatDateTime(final DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _KPIEditorTile extends StatefulWidget {
  final int index;
  final KpiCardModel kpi;
  final VoidCallback onDelete;
  final Function(KpiCardModel) onUpdate;

  const _KPIEditorTile({
    required this.index,
    required this.kpi,
    required this.onDelete,
    required this.onUpdate,
  });

  @override
  State<_KPIEditorTile> createState() => _KPIEditorTileState();
}

class _KPIEditorTileState extends State<_KPIEditorTile> {
  late final TextEditingController _labelController;
  late final TextEditingController _valueController;
  late final TextEditingController _comparisonController;
  late final TextEditingController _growthController;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.kpi.label);
    _valueController = TextEditingController(text: widget.kpi.value);
    _comparisonController = TextEditingController(text: widget.kpi.comparisonValue ?? '');
    _growthController = TextEditingController(text: widget.kpi.growthPercent?.toStringAsFixed(1) ?? '');
  }

  @override
  void didUpdateWidget(covariant final _KPIEditorTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kpi.key != widget.kpi.key) {
      _labelController.text = widget.kpi.label;
      _valueController.text = widget.kpi.value;
      _comparisonController.text = widget.kpi.comparisonValue ?? '';
      _growthController.text = widget.kpi.growthPercent?.toStringAsFixed(1) ?? '';
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    _valueController.dispose();
    _comparisonController.dispose();
    _growthController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          children: [
            Row(
              children: [
                Text('#${widget.index + 1}', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.danger),
                  onPressed: widget.onDelete,
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _labelController,
              decoration: const InputDecoration(labelText: 'Label', isDense: true),
              onChanged: (final v) => widget.onUpdate(widget.kpi.copyWith(label: v)),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _valueController,
              decoration: const InputDecoration(labelText: 'Value', isDense: true),
              onChanged: (final v) => widget.onUpdate(widget.kpi.copyWith(value: v)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _comparisonController,
                    decoration: const InputDecoration(labelText: 'Comparison Value', isDense: true),
                    onChanged: (final v) => widget.onUpdate(widget.kpi.copyWith(comparisonValue: v.isEmpty ? null : v)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _growthController,
                    decoration: const InputDecoration(labelText: 'Growth %', isDense: true),
                    keyboardType: TextInputType.number,
                    onChanged: (final v) => widget.onUpdate(widget.kpi.copyWith(growthPercent: double.tryParse(v))),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartEditorTile extends StatefulWidget {
  final int index;
  final ChartDataModel chart;
  final VoidCallback onDelete;
  final ValueChanged<ChartDataModel> onUpdate;

  const _ChartEditorTile({
    required this.index,
    required this.chart,
    required this.onDelete,
    required this.onUpdate,
  });

  @override
  State<_ChartEditorTile> createState() => _ChartEditorTileState();
}

class _ChartEditorTileState extends State<_ChartEditorTile> {
  late final TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.chart.title);
  }

  @override
  void didUpdateWidget(covariant final _ChartEditorTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chart.id != widget.chart.id) {
      _titleController.text = widget.chart.title;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          children: [
            Row(
              children: [
                Text('#${widget.index + 1}', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.danger),
                  onPressed: widget.onDelete,
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Chart Title'),
              onChanged: (final v) => widget.onUpdate(widget.chart.copyWith(title: v)),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: widget.chart.type,
              decoration: const InputDecoration(labelText: 'Chart Type'),
              items: const [
                DropdownMenuItem(value: 'line', child: Text('Line')),
                DropdownMenuItem(value: 'bar', child: Text('Bar')),
                DropdownMenuItem(value: 'pie', child: Text('Pie')),
                DropdownMenuItem(value: 'area', child: Text('Area')),
              ],
              onChanged: (final v) {
                if (v != null) widget.onUpdate(widget.chart.copyWith(type: v));
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightEditorTile extends StatefulWidget {
  final int index;
  final InsightSummaryModel insight;
  final VoidCallback onDelete;
  final ValueChanged<InsightSummaryModel> onUpdate;

  const _InsightEditorTile({
    required this.index,
    required this.insight,
    required this.onDelete,
    required this.onUpdate,
  });

  @override
  State<_InsightEditorTile> createState() => _InsightEditorTileState();
}

class _InsightEditorTileState extends State<_InsightEditorTile> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _evidenceController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.insight.title);
    _descController = TextEditingController(text: widget.insight.description);
    _evidenceController = TextEditingController(text: widget.insight.evidence ?? '');
  }

  @override
  void didUpdateWidget(covariant final _InsightEditorTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.insight.id != widget.insight.id) {
      _titleController.text = widget.insight.title;
      _descController.text = widget.insight.description;
      _evidenceController.text = widget.insight.evidence ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _evidenceController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          children: [
            Row(
              children: [
                Text('#${widget.index + 1}', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.danger),
                  onPressed: widget.onDelete,
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
              onChanged: (final v) => widget.onUpdate(widget.insight.copyWith(title: v)),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
              onChanged: (final v) => widget.onUpdate(widget.insight.copyWith(description: v)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _evidenceController,
                    decoration: const InputDecoration(labelText: 'Evidence'),
                    onChanged: (final v) => widget.onUpdate(widget.insight.copyWith(evidence: v.isEmpty ? null : v)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: widget.insight.confidence,
                    decoration: const InputDecoration(labelText: 'Confidence'),
                    items: const [
                      DropdownMenuItem(value: 'low', child: Text('Low')),
                      DropdownMenuItem(value: 'medium', child: Text('Medium')),
                      DropdownMenuItem(value: 'high', child: Text('High')),
                    ],
                    onChanged: (final v) => widget.onUpdate(widget.insight.copyWith(confidence: v)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationEditorTile extends StatefulWidget {
  final int index;
  final RecommendationSummaryModel recommendation;
  final VoidCallback onDelete;
  final ValueChanged<RecommendationSummaryModel> onUpdate;

  const _RecommendationEditorTile({
    required this.index,
    required this.recommendation,
    required this.onDelete,
    required this.onUpdate,
  });

  @override
  State<_RecommendationEditorTile> createState() => _RecommendationEditorTileState();
}

class _RecommendationEditorTileState extends State<_RecommendationEditorTile> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.recommendation.title);
    _descController = TextEditingController(text: widget.recommendation.description);
  }

  @override
  void didUpdateWidget(covariant final _RecommendationEditorTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recommendation.id != widget.recommendation.id) {
      _titleController.text = widget.recommendation.title;
      _descController.text = widget.recommendation.description;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          children: [
            Row(
              children: [
                Text('#${widget.index + 1}', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.danger),
                  onPressed: widget.onDelete,
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
              onChanged: (final v) => widget.onUpdate(widget.recommendation.copyWith(title: v)),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
              onChanged: (final v) => widget.onUpdate(widget.recommendation.copyWith(description: v)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: widget.recommendation.priority,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: const [
                      DropdownMenuItem(value: 'low', child: Text('Low')),
                      DropdownMenuItem(value: 'medium', child: Text('Medium')),
                      DropdownMenuItem(value: 'high', child: Text('High')),
                      DropdownMenuItem(value: 'critical', child: Text('Critical')),
                    ],
                    onChanged: (final v) {
                      if (v != null) widget.onUpdate(widget.recommendation.copyWith(priority: v));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: widget.recommendation.status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(value: 'proposed', child: Text('Proposed')),
                      DropdownMenuItem(value: 'approved', child: Text('Approved')),
                      DropdownMenuItem(value: 'in_progress', child: Text('In Progress')),
                      DropdownMenuItem(value: 'completed', child: Text('Completed')),
                    ],
                    onChanged: (final v) => widget.onUpdate(widget.recommendation.copyWith(status: v)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}