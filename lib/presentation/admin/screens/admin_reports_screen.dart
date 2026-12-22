import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/analytics_model.dart';
import '../../../../data/models/report_model.dart';
import '../../../../data/services/audit_log_service.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/shared/widgets/error_states.dart';

class AdminReportsScreen extends ConsumerStatefulWidget {
  final String businessId;

  const AdminReportsScreen({super.key, required this.businessId});

  @override
  ConsumerState<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends ConsumerState<AdminReportsScreen> {
  List<ReportModel> _reports = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final res = await ref.read(reportRepositoryProvider).getReports(businessId: widget.businessId);
    if (!mounted) return;
    res.fold(
      (final f) => setState(() {
        _errorMessage = f.message;
        _isLoading = false;
      }),
      (final list) => setState(() {
        _reports = list;
        _isLoading = false;
      }),
    );
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Reports & Insights'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin/businesses'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file),
            tooltip: 'Upload PDF Report',
            onPressed: _showUploadPdfReportDialog,
          ),
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            tooltip: 'Send Notification to Owner',
            onPressed: _showSendNotificationDialog,
          ),
          IconButton(
            icon: const Icon(Icons.recommend_outlined),
            tooltip: 'Add Recommendation',
            onPressed: _showAddRecommendationDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReports,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? ErrorBanner(message: _errorMessage!, onRetry: _loadReports)
              : _reports.isEmpty
                  ? EmptyState(
                      title: 'No Reports Yet',
                      message: 'Generate a report from verified business analytics to review and publish.',
                      icon: Icons.assessment_outlined,
                      action: FilledButton.icon(
                        onPressed: _showCreateReportDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Create Report'),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppDimensions.spacingMd),
                      itemCount: _reports.length,
                      separatorBuilder: (final _, final __) => const SizedBox(height: AppDimensions.spacingSm),
                      itemBuilder: (final ctx, final i) {
                        final report = _reports[i];
                        final statusColor = report.isPublished
                            ? AppColors.success
                            : (report.isDraft ? AppColors.warning : AppColors.textTertiaryLight);
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: statusColor.withValues(alpha: 0.12),
                              child: Icon(Icons.description, color: statusColor),
                            ),
                            title: Text(report.reportName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                            subtitle: Text('${report.periodLabel} • ${report.reportType.toUpperCase()} • v${report.currentVersion}'),
                            trailing: Chip(
                              label: Text(report.statusDisplay, style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w600)),
                              backgroundColor: statusColor.withValues(alpha: 0.1),
                            ),
                            onTap: () => context.go('/admin/businesses/${widget.businessId}/reports/${report.id}/edit'),
                          ),
                        );
                      },
                    ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'upload_pdf_fab',
            onPressed: _showUploadPdfReportDialog,
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Upload PDF Report'),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'create_report_fab',
            onPressed: _showCreateReportDialog,
            icon: const Icon(Icons.add),
            label: const Text('Create Report'),
          ),
        ],
      ),
    );
  }

  Future<void> _showUploadPdfReportDialog() async {
    final now = DateTime.now();
    var periodStart = DateTime(now.year, now.month, 1);
    var periodEnd = DateTime(now.year, now.month, now.day);
    var reportType = 'monthly';
    final nameController = TextEditingController(
      text: 'Uploaded Report — ${_monthYear(now)}',
    );
    final summaryController = TextEditingController();
    PlatformFile? selectedPdf;
    var isUploading = false;
    String? dialogError;

    await showDialog<void>(
      context: context,
      builder: (final dialogCtx) => StatefulBuilder(
        builder: (final ctx, final setDialogState) => AlertDialog(
          title: const Text('Upload PDF Report'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Report Title *'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: reportType,
                  decoration: const InputDecoration(labelText: 'Report Type'),
                  items: const [
                    DropdownMenuItem(value: 'daily', child: Text('Daily')),
                    DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                    DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                    DropdownMenuItem(value: 'quarterly', child: Text('Quarterly')),
                    DropdownMenuItem(value: 'custom', child: Text('Custom')),
                  ],
                  onChanged: (final v) {
                    if (v != null) setDialogState(() => reportType = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: summaryController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Executive Summary / Note for Shopkeeper',
                    hintText: 'Key highlights from this PDF report...',
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: isUploading
                      ? null
                      : () async {
                          final picked = await FilePicker.platform.pickFiles(
                            type: FileType.custom,
                            allowedExtensions: ['pdf'],
                            withData: true,
                          );
                          if (picked != null && picked.files.isNotEmpty) {
                            setDialogState(() {
                              selectedPdf = picked.files.first;
                              dialogError = null;
                            });
                          }
                        },
                  icon: const Icon(Icons.picture_as_pdf),
                  label: Text(
                    selectedPdf == null ? 'Select PDF File *' : selectedPdf!.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (dialogError != null) ...[
                  const SizedBox(height: 8),
                  Text(dialogError!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isUploading ? null : () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: isUploading
                  ? null
                  : () async {
                      if (nameController.text.trim().isEmpty) {
                        setDialogState(() => dialogError = 'Report title is required.');
                        return;
                      }
                      if (selectedPdf == null || selectedPdf!.bytes == null) {
                        setDialogState(() => dialogError = 'Please select a PDF file.');
                        return;
                      }
                      setDialogState(() {
                        isUploading = true;
                        dialogError = null;
                      });
                      try {
                        final client = Supabase.instance.client;
                        final user = client.auth.currentUser;
                        if (user == null) throw Exception('Session expired');

                        final storagePath =
                            '${widget.businessId}/pdf_${DateTime.now().millisecondsSinceEpoch}_${selectedPdf!.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_')}';
                        await client.storage.from('reports').uploadBinary(
                              storagePath,
                              selectedPdf!.bytes!,
                              fileOptions: const FileOptions(contentType: 'application/pdf', upsert: true),
                            );

                        final nowIso = DateTime.now().toIso8601String();
                        final reportRow = await client.from('reports').insert({
                          'business_id': widget.businessId,
                          'report_name': nameController.text.trim(),
                          'report_type': reportType,
                          'period_start': periodStart.toIso8601String().split('T').first,
                          'period_end': periodEnd.toIso8601String().split('T').first,
                          'status': 'published',
                          'current_version': 1,
                          'published_at': nowIso,
                          'created_by': user.id,
                        }).select().single();

                        await client.from('report_versions').insert({
                          'report_id': reportRow['id'],
                          'version_number': 1,
                          'pdf_file_path': storagePath,
                          'created_by': user.id,
                          'report_content': {
                            'executive_summary': summaryController.text.trim().isNotEmpty
                                ? summaryController.text.trim()
                                : 'Uploaded PDF report: ${selectedPdf!.name}',
                            'kpis': <dynamic>[],
                            'charts': <dynamic>[],
                            'insights': <dynamic>[],
                            'recommendations': <dynamic>[],
                            'metadata': {
                              'uploaded_pdf_path': storagePath,
                              'uploaded_pdf_name': selectedPdf!.name,
                            },
                          },
                        });

                        await AuditLogService.record(
                          businessId: widget.businessId,
                          action: 'publish',
                          entityType: 'report',
                          entityId: reportRow['id']?.toString(),
                          newValues: {'report_name': nameController.text.trim(), 'pdf': selectedPdf!.name},
                          reason: 'Uploaded & published PDF report',
                        );

                        if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                        await _loadReports();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('PDF Report uploaded and published to Shopkeeper!'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      } on Exception catch (e) {
                        setDialogState(() {
                          dialogError = e.toString().replaceFirst('Exception: ', '');
                          isUploading = false;
                        });
                      }
                    },
              icon: isUploading
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.cloud_upload),
              label: Text(isUploading ? 'Uploading...' : 'Upload & Publish'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreateReportDialog() async {
    final now = DateTime.now();
    var periodStart = DateTime(now.year, now.month - 1);
    var periodEnd = DateTime(now.year, now.month, 0);
    var reportType = 'monthly';
    var industryTemplate = 'restaurant';
    final nameController = TextEditingController(
      text: 'Business Performance — ${_monthYear(periodStart)}',
    );
    var isCreating = false;

    const templateFocus = {
      'restaurant': 'Template focus: Menu engineering (stars vs slow-movers), food cost %, channel profitability (dine-in vs delivery), lunch vs dinner rush.',
      'cafe': 'Template focus: Beverage vs food margin, cup-size/add-on mix, repeat QR scans, happy-hour & combo lift.',
      'salon': 'Template focus: Appointment utilization, stylist revenue/hour, no-show rate, retail product attach rate, client retention.',
    };

    await showDialog<void>(
      context: context,
      builder: (final dialogCtx) => StatefulBuilder(
        builder: (final ctx, final setDialogState) => AlertDialog(
          title: const Text('Generate Report Draft'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Report Name'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: reportType,
                  decoration: const InputDecoration(labelText: 'Report Type'),
                  items: const [
                    DropdownMenuItem(value: 'daily', child: Text('Daily')),
                    DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                    DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                    DropdownMenuItem(value: 'quarterly', child: Text('Quarterly')),
                    DropdownMenuItem(value: 'custom', child: Text('Custom')),
                  ],
                  onChanged: (final v) {
                    if (v != null) setDialogState(() => reportType = v);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: industryTemplate,
                  decoration: const InputDecoration(labelText: 'Industry Template'),
                  items: const [
                    DropdownMenuItem(value: 'restaurant', child: Text('Restaurant Template')),
                    DropdownMenuItem(value: 'cafe', child: Text('Café Template')),
                    DropdownMenuItem(value: 'salon', child: Text('Salon Template')),
                  ],
                  onChanged: (final v) {
                    if (v != null) setDialogState(() => industryTemplate = v);
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDateRangePicker(
                      context: ctx,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                      initialDateRange: DateTimeRange(start: periodStart, end: periodEnd),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        periodStart = picked.start;
                        periodEnd = picked.end;
                      });
                    }
                  },
                  icon: const Icon(Icons.date_range, size: 18),
                  label: Text(
                    '${periodStart.day}/${periodStart.month}/${periodStart.year} - ${periodEnd.day}/${periodEnd.month}/${periodEnd.year}',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('Cancel')),
            FilledButton(
              onPressed: isCreating
                  ? null
                  : () async {
                      setDialogState(() => isCreating = true);
                      final userId = Supabase.instance.client.auth.currentUser?.id;
                      if (userId == null) return;

                      // Calculate real metrics from AnalyticsRepository
                      final prevDuration = periodEnd.difference(periodStart);
                      final prevEnd = periodStart.subtract(const Duration(days: 1));
                      final prevStart = prevEnd.subtract(prevDuration);

                      final salesRes = await ref.read(analyticsRepositoryProvider).getSalesAnalytics(
                        businessId: widget.businessId,
                        startDate: periodStart,
                        endDate: periodEnd,
                        previousStartDate: prevStart,
                        previousEndDate: prevEnd,
                      );

                      final sales = salesRes.fold((final _) => null, (final s) => s);
                      final kpis = <KpiCardModel>[
                        if (sales != null) ...[
                          KpiCardModel(
                            key: 'net_sales',
                            label: 'Net Sales',
                            value: CurrencyFormatter.formatPaise(sales.netSalesPaise, showDecimals: false),
                            growthPercent: sales.revenueGrowthPercent,
                            trend: sales.growthTrend,
                          ),
                          KpiCardModel(
                            key: 'orders',
                            label: 'Total Orders',
                            value: sales.totalOrders.toString(),
                          ),
                          KpiCardModel(
                            key: 'aov',
                            label: 'Average Order Value',
                            value: CurrencyFormatter.formatPaise(sales.averageOrderValuePaise),
                          ),
                          KpiCardModel(
                            key: 'discounts',
                            label: 'Total Discounts',
                            value: CurrencyFormatter.formatPaise(sales.totalDiscountsPaise, showDecimals: false),
                          ),
                        ],
                      ];

                      final charts = <ChartDataModel>[
                        if (sales != null && sales.dailyTrend.isNotEmpty)
                          ChartDataModel(
                            id: 'daily_revenue',
                            title: 'Daily Net Sales',
                            type: 'line',
                            series: [
                              ChartSeriesModel(
                                name: 'Net Sales (Paise)',
                                data: sales.dailyTrend.entries
                                    .map((final e) => ChartPointModel(x: e.key, y: e.value / 100))
                                    .toList(),
                              ),
                            ],
                          ),
                      ];

                      final content = ReportContentModel(
                        executiveSummary: sales != null && sales.totalOrders > 0
                            ? 'Recorded ${sales.totalOrders} orders generating ${CurrencyFormatter.formatPaise(sales.netSalesPaise, showDecimals: false)} in net sales (AOV ${CurrencyFormatter.formatPaise(sales.averageOrderValuePaise)}). ${templateFocus[industryTemplate] ?? ''}'
                            : 'No transaction records found for the selected period. ${templateFocus[industryTemplate] ?? ''}',
                        kpis: kpis,
                        charts: charts,
                        insights: const [],
                        recommendations: const [],
                        methodology: 'Calculated deterministically in integer paise from validated sales_transactions ($industryTemplate template).',
                        dataLimitations: sales == null || sales.totalOrders == 0
                            ? 'Insufficient source records for this period.'
                            : 'Profitability metrics require product unit costs and expense entries.',
                      );

                      final createRes = await ref.read(reportRepositoryProvider).createReport(
                        ReportModel(
                          id: '',
                          businessId: widget.businessId,
                          reportName: nameController.text.trim().isEmpty ? 'Business Report' : nameController.text.trim(),
                          reportType: reportType,
                          periodStart: periodStart,
                          periodEnd: periodEnd,
                          createdBy: userId,
                          createdAt: DateTime.now(),
                          updatedAt: DateTime.now(),
                          content: content,
                        ),
                      );

                      await createRes.fold(
                        (final failure) async {
                          setDialogState(() => isCreating = false);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed: ${failure.message}'), backgroundColor: AppColors.danger),
                            );
                          }
                        },
                        (final created) async {
                          await ref.read(reportRepositoryProvider).createVersion(
                            ReportVersionModel(
                              id: '',
                              reportId: created.id,
                              versionNumber: 1,
                              reportContent: content,
                              revisionReason: 'Initial generated draft',
                              createdBy: userId,
                              createdAt: DateTime.now(),
                            ),
                          );
                          if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                          if (mounted) {
                            context.go('/admin/businesses/${widget.businessId}/reports/${created.id}/edit');
                          }
                        },
                      );
                    },
              child: Text(isCreating ? 'Generating...' : 'Generate Draft'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddRecommendationDialog() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final metricCtrl = TextEditingController();
    var priority = 'medium';

    await showDialog<void>(
      context: context,
      builder: (final dialogCtx) => StatefulBuilder(
        builder: (final ctx, final setDialogState) => AlertDialog(
          title: const Text('Add Recommendation'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title *')),
                const SizedBox(height: 12),
                TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Evidence & Proposed Action *')),
                const SizedBox(height: 12),
                TextField(controller: metricCtrl, decoration: const InputDecoration(labelText: 'Success Metric (e.g., Weekday AOV)')),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: priority,
                  decoration: const InputDecoration(labelText: 'Priority'),
                  items: const [
                    DropdownMenuItem(value: 'low', child: Text('Low')),
                    DropdownMenuItem(value: 'medium', child: Text('Medium')),
                    DropdownMenuItem(value: 'high', child: Text('High')),
                    DropdownMenuItem(value: 'critical', child: Text('Critical')),
                  ],
                  onChanged: (final v) {
                    if (v != null) setDialogState(() => priority = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty || descCtrl.text.trim().isEmpty) return;
                final userId = Supabase.instance.client.auth.currentUser?.id;
                await Supabase.instance.client.from('recommendations').insert({
                  'business_id': widget.businessId,
                  'title': titleCtrl.text.trim(),
                  'description': descCtrl.text.trim(),
                  'proposed_action': descCtrl.text.trim(),
                  'success_metric': metricCtrl.text.trim().isEmpty ? null : metricCtrl.text.trim(),
                  'priority': priority,
                  'status': 'approved',
                  'created_by': userId,
                });
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Recommendation added!'), backgroundColor: AppColors.success),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSendNotificationDialog() async {
    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (final dialogCtx) => AlertDialog(
        title: const Text('Send In-App Notification'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title *')),
            const SizedBox(height: 12),
            TextField(controller: msgCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Message *')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (titleCtrl.text.trim().isEmpty || msgCtrl.text.trim().isEmpty) return;
              final biz = await Supabase.instance.client
                  .from('businesses')
                  .select('owner_id')
                  .eq('id', widget.businessId)
                  .maybeSingle();
              final ownerId = biz?['owner_id'] as String?;
              if (ownerId == null) return;
              await Supabase.instance.client.from('notifications').insert({
                'user_id': ownerId,
                'business_id': widget.businessId,
                'title': titleCtrl.text.trim(),
                'message': msgCtrl.text.trim(),
                'notification_type': 'insight_available',
              });
              if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Notification sent to owner!'), backgroundColor: AppColors.success),
                );
              }
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  String _monthYear(final DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[d.month - 1]} ${d.year}';
  }
}
