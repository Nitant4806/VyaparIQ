import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/failure.dart';
import '../../data/models/audit_log_model.dart';
import '../../data/models/business_model.dart';
import '../../data/models/import_model.dart';
import '../../data/models/report_model.dart';
import '../../data/models/subscription_model.dart';
import '../../data/repositories/business_repository.dart';
import '../../data/repositories/report_repository.dart';
import '../../data/services/import_service.dart';
import '../../data/services/pdf_service.dart';
import '../../di/injection.dart';
import '../providers/app_providers.dart';

// Admin State Notifiers

class AdminDashboardStateNotifier extends StateNotifier<AsyncValue<AdminDashboardData>> {
  final BusinessRepository _businessRepository;
  final ReportRepository _reportRepository;
  
  AdminDashboardStateNotifier(this._businessRepository, this._reportRepository)
      : super(const AsyncValue.loading());
  
  Future<void> loadDashboardData() async {
    state = const AsyncValue.loading();
    try {
      final businessesResult = await _businessRepository.getAllBusinesses();
      final draftReportsResult = await _reportRepository.getReports(status: 'draft');
      final reviewedReportsResult = await _reportRepository.getReports(status: 'reviewed');
      final publishedReportsResult = await _reportRepository.getReports(status: 'published');

      final businesses = businessesResult.fold((final _) => <BusinessModel>[], (final b) => b);
      final pendingReports = [
        ...draftReportsResult.fold((final _) => <ReportModel>[], (final r) => r),
        ...reviewedReportsResult.fold((final _) => <ReportModel>[], (final r) => r),
      ];
      final publishedReports = publishedReportsResult.fold((final _) => <ReportModel>[], (final r) => r);

      List<DataImportModel> recentImports = [];
      List<AuditLogModel> recentActivity = [];
      var failedImportsCount = 0;
      try {
        final client = Supabase.instance.client;
        final impRows = await client.from('data_imports').select().order('created_at', ascending: false).limit(10);
        recentImports = impRows.map((final r) => DataImportModel.fromJson(r)).toList();
        final failedRes = await client
            .from('data_imports')
            .select('id')
            .eq('status', 'failed')
            .count(CountOption.exact);
        failedImportsCount = failedRes.count;
        final logRows = await client.from('audit_logs').select().order('created_at', ascending: false).limit(10);
        recentActivity = logRows.map((final r) => AuditLogModel.fromJson(r)).toList();
      } on Exception catch (e) {
        debugPrint('AdminDashboard metrics load warning: $e');
        failedImportsCount = recentImports.where((final i) => i.isFailed).length;
      }

      final activeCount = businesses.where((final b) => b.isActive).length;
      final inactiveCount = businesses.where((final b) => !b.isActive).length;
      final categoryBreakdown = <String, int>{};
      for (final b in businesses) {
        categoryBreakdown[b.category] = (categoryBreakdown[b.category] ?? 0) + 1;
      }

      // Compute MRR, churn rate, 7-day compliance & per-business Data Health
      var mrrPaise = 0;
      var churnRatePercent = 0.0;
      var complianceRatePercent = 0.0;
      var dataHealthRows = <BusinessDataHealth>[];
      try {
        final client = Supabase.instance.client;
        final subRows = await client
            .from('subscriptions')
            .select('business_id, price_paise, subscription_status, created_at')
            .order('created_at', ascending: false);
        final latestByBiz = <String, Map<String, dynamic>>{};
        for (final row in subRows) {
          final bid = row['business_id']?.toString();
          if (bid != null && !latestByBiz.containsKey(bid)) {
            latestByBiz[bid] = Map<String, dynamic>.from(row);
          }
        }
        var churned = 0;
        for (final sub in latestByBiz.values) {
          final status = sub['subscription_status']?.toString() ?? '';
          if (status == 'active') {
            mrrPaise += (sub['price_paise'] as num?)?.toInt() ?? 0;
          } else if (status == 'cancelled' || status == 'expired') {
            churned++;
          }
        }
        if (latestByBiz.isNotEmpty) {
          churnRatePercent = (churned / latestByBiz.length) * 100;
        }

        if (activeCount > 0) {
          final cutoff = DateTime.now()
              .subtract(const Duration(days: 7))
              .toIso8601String()
              .split('T')
              .first;
          final sumRows = await client
              .from('daily_summaries')
              .select('business_id, summary_date')
              .gte('summary_date', cutoff);
          final datesByBiz = <String, Set<String>>{};
          final latestDateByBiz = <String, String>{};
          for (final r in sumRows) {
            final bid = r['business_id']?.toString();
            final dt = r['summary_date']?.toString();
            if (bid == null || dt == null) continue;
            datesByBiz.putIfAbsent(bid, () => <String>{}).add(dt);
            final prev = latestDateByBiz[bid];
            if (prev == null || dt.compareTo(prev) > 0) {
              latestDateByBiz[bid] = dt;
            }
          }
          final failedByBiz = <String, int>{};
          for (final imp in recentImports) {
            if (imp.isFailed) {
              failedByBiz[imp.businessId] = (failedByBiz[imp.businessId] ?? 0) + 1;
            }
          }
          final activeBusinesses = businesses.where((final b) => b.isActive).toList();
          final compliantCount = activeBusinesses
              .where((final b) => (datesByBiz[b.id]?.isNotEmpty ?? false))
              .length;
          complianceRatePercent = (compliantCount / activeBusinesses.length) * 100;

          dataHealthRows = activeBusinesses
              .map(
                (final b) => BusinessDataHealth(
                  businessId: b.id,
                  businessName: b.businessName,
                  category: b.category,
                  daysUploaded7d: datesByBiz[b.id]?.length ?? 0,
                  lastSummaryDate: latestDateByBiz[b.id],
                  failedImportsCount: failedByBiz[b.id] ?? 0,
                ),
              )
              .toList()
            ..sort((final a, final b) {
              final byDays = a.daysUploaded7d.compareTo(b.daysUploaded7d);
              if (byDays != 0) return byDays;
              return b.failedImportsCount.compareTo(a.failedImportsCount);
            });
        }
      } on Exception catch (e) {
        debugPrint('AdminDashboard SaaS metrics load warning: $e');
      }

      state = AsyncValue.data(AdminDashboardData(
        totalClients: businesses.length,
        activeClients: activeCount,
        inactiveClients: inactiveCount,
        reportsPublished: publishedReports.length,
        pendingReports: pendingReports.length,
        failedImports: failedImportsCount,
        mrrPaise: mrrPaise,
        churnRatePercent: churnRatePercent,
        complianceRatePercent: complianceRatePercent,
        categoryBreakdown: categoryBreakdown,
        dataHealthRows: dataHealthRows,
        recentBusinesses: businesses.take(5).toList(),
        recentImports: recentImports,
        recentActivity: recentActivity,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

class BusinessDataHealth {
  final String businessId;
  final String businessName;
  final String category;
  final int daysUploaded7d;
  final String? lastSummaryDate;
  final int failedImportsCount;

  const BusinessDataHealth({
    required this.businessId,
    required this.businessName,
    required this.category,
    required this.daysUploaded7d,
    this.lastSummaryDate,
    this.failedImportsCount = 0,
  });
}

class AdminDashboardData {
  final int totalClients;
  final int activeClients;
  final int inactiveClients;
  final int reportsPublished;
  final int pendingReports;
  final int failedImports;
  final int mrrPaise;
  final double churnRatePercent;
  final double complianceRatePercent;
  final Map<String, int> categoryBreakdown;
  final List<BusinessDataHealth> dataHealthRows;
  final List<BusinessModel> recentBusinesses;
  final List<DataImportModel> recentImports;
  final List<AuditLogModel> recentActivity;
  
  AdminDashboardData({
    required this.totalClients,
    required this.activeClients,
    required this.inactiveClients,
    required this.reportsPublished,
    required this.pendingReports,
    this.failedImports = 0,
    this.mrrPaise = 0,
    this.churnRatePercent = 0.0,
    this.complianceRatePercent = 0.0,
    this.categoryBreakdown = const {},
    this.dataHealthRows = const [],
    required this.recentBusinesses,
    required this.recentImports,
    required this.recentActivity,
  });
}

final adminDashboardProvider = StateNotifierProvider<AdminDashboardStateNotifier, AsyncValue<AdminDashboardData>>((final ref) {
  return AdminDashboardStateNotifier(
    ref.watch(businessRepositoryProvider),
    ref.watch(reportRepositoryProvider),
  );
});

class BusinessManagementStateNotifier extends StateNotifier<AsyncValue<List<BusinessModel>>> {
  final BusinessRepository _businessRepository;
  
  BusinessManagementStateNotifier(this._businessRepository) : super(const AsyncValue.loading());
  
  Future<void> loadBusinesses({final String? status}) async {
    state = const AsyncValue.loading();
    final result = await _businessRepository.getAllBusinesses(status: status);
    state = result.fold(
      (final failure) => AsyncValue.error(failure, StackTrace.current),
      AsyncValue.data,
    );
  }
  
  Future<Result<BusinessModel>> createBusiness(final BusinessModel business) async {
    return _businessRepository.createBusiness(business);
  }
  
  Future<Result<BusinessModel>> updateBusiness(final String id, final Map<String, dynamic> updates) async {
    return _businessRepository.updateBusiness(id, updates);
  }
  
  Future<Result<void>> deleteBusiness(final String id) async {
    return _businessRepository.deleteBusiness(id);
  }
  
  Future<Result<void>> activateBusiness(final String id) async {
    return _businessRepository.activateBusiness(id);
  }
  
  Future<Result<void>> deactivateBusiness(final String id) async {
    return _businessRepository.deactivateBusiness(id);
  }

  Future<Result<SubscriptionModel>> updateSubscription(final String businessId, final Map<String, dynamic> updates) async {
    return _businessRepository.updateSubscription(businessId, updates);
  }
}

final businessManagementProvider = StateNotifierProvider<BusinessManagementStateNotifier, AsyncValue<List<BusinessModel>>>((final ref) {
  return BusinessManagementStateNotifier(ref.watch(businessRepositoryProvider));
});

class DataUploadStateNotifier extends StateNotifier<AsyncValue<DataUploadState>> {
  final ImportService _importService;
  
  DataUploadStateNotifier(this._importService) : super(AsyncValue.data(DataUploadState()));
  
  Future<Result<PlatformFile>> pickFile() async {
    return _importService.pickFile();
  }
  
  Future<Result<String>> uploadFile(final PlatformFile file, final String businessId, final String importType) async {
    return _importService.uploadFile(file, businessId, importType);
  }
  
  Future<Result<DataImportModel>> createImportRecord({
    required final String businessId,
    required final String fileName,
    required final String filePath,
    required final String importType,
    final Map<String, dynamic>? metadata,
  }) async {
    return _importService.createImportRecord(
      businessId: businessId,
      fileName: fileName,
      filePath: filePath,
      importType: importType,
      metadata: metadata,
    );
  }
  
  Future<Result<Map<String, dynamic>>> previewFile(final String filePath, {final int rows = 20}) async {
    return _importService.previewFile(filePath, rows: rows);
  }
  
  Future<Result<List<String>>> getColumnHeaders(final String filePath) async {
    return _importService.getColumnHeaders(filePath);
  }
  
  Future<Result<DataImportModel>> startImport(final String importId, final Map<String, String> columnMapping) async {
    return _importService.startImport(importId, columnMapping);
  }
  
  void setStep(final int step) {
    final current = state.valueOrNull ?? DataUploadState();
    state = AsyncValue.data(current.copyWith(currentStep: step));
  }
  
  void setSelectedFile(final PlatformFile? file) {
    final current = state.valueOrNull ?? DataUploadState();
    state = AsyncValue.data(current.copyWith(selectedFile: file));
  }
  
  void setSelectedImportType(final String? type) {
    final current = state.valueOrNull ?? DataUploadState();
    state = AsyncValue.data(current.copyWith(selectedImportType: type));
  }
  
  void setColumnMapping(final Map<String, String> mapping) {
    final current = state.valueOrNull ?? DataUploadState();
    state = AsyncValue.data(current.copyWith(columnMapping: mapping));
  }
  
  void setPreview(final ImportPreviewModel? preview) {
    final current = state.valueOrNull ?? DataUploadState();
    state = AsyncValue.data(current.copyWith(preview: preview));
  }
  
  void setImportRecord(final DataImportModel? record) {
    final current = state.valueOrNull ?? DataUploadState();
    state = AsyncValue.data(current.copyWith(importRecord: record));
  }
  
  void reset() {
    state = AsyncValue.data(DataUploadState());
  }
}

class DataUploadState {
  final int currentStep;
  final PlatformFile? selectedFile;
  final String? selectedImportType;
  final Map<String, String> columnMapping;
  final ImportPreviewModel? preview;
  final DataImportModel? importRecord;
  final bool isUploading;
  final bool isProcessing;
  
  DataUploadState({
    this.currentStep = 0,
    this.selectedFile,
    this.selectedImportType,
    this.columnMapping = const {},
    this.preview,
    this.importRecord,
    this.isUploading = false,
    this.isProcessing = false,
  });
  
  DataUploadState copyWith({
    final int? currentStep,
    final PlatformFile? selectedFile,
    final String? selectedImportType,
    final Map<String, String>? columnMapping,
    final ImportPreviewModel? preview,
    final DataImportModel? importRecord,
    final bool? isUploading,
    final bool? isProcessing,
  }) {
    return DataUploadState(
      currentStep: currentStep ?? this.currentStep,
      selectedFile: selectedFile ?? this.selectedFile,
      selectedImportType: selectedImportType ?? this.selectedImportType,
      columnMapping: columnMapping ?? this.columnMapping,
      preview: preview ?? this.preview,
      importRecord: importRecord ?? this.importRecord,
      isUploading: isUploading ?? this.isUploading,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }
}

final dataUploadProvider = StateNotifierProvider<DataUploadStateNotifier, AsyncValue<DataUploadState>>((final ref) {
  return DataUploadStateNotifier(ref.watch(importServiceProvider));
});

class ImportHistoryStateNotifier extends StateNotifier<AsyncValue<List<DataImportModel>>> {
  final ImportService _importService;
  
  ImportHistoryStateNotifier(this._importService) : super(const AsyncValue.loading());
  
  Future<void> loadHistory(final String businessId, {final int? limit}) async {
    state = const AsyncValue.loading();
    final result = await _importService.getImportHistory(businessId, limit: limit);
    state = result.fold(
      (final failure) => AsyncValue.error(failure, StackTrace.current),
      AsyncValue.data,
    );
  }
}

final importHistoryProvider = StateNotifierProvider.family<ImportHistoryStateNotifier, AsyncValue<List<DataImportModel>>, String>((final ref, final businessId) {
  return ImportHistoryStateNotifier(ref.watch(importServiceProvider));
});

class ReportEditorStateNotifier extends StateNotifier<AsyncValue<ReportEditorState>> {
  final ReportRepository _reportRepository;
  final PdfService _pdfService;
  
  ReportEditorStateNotifier(this._reportRepository, this._pdfService)
      : super(AsyncValue.data(ReportEditorState()));
  
  Future<Result<ReportModel>> createReport(final ReportModel report) async {
    return _reportRepository.createReport(report);
  }
  
  Future<Result<ReportModel>> updateReport(final String id, final Map<String, dynamic> updates) async {
    return _reportRepository.updateReport(id, updates);
  }
  
  Future<Result<ReportModel>> publishReport(final String id) async {
    return _reportRepository.publishReport(id);
  }
  
  Future<Result<ReportModel>> archiveReport(final String id) async {
    return _reportRepository.archiveReport(id);
  }
  
  Future<Result<ReportVersionModel>> createVersion(final ReportVersionModel version) async {
    return _reportRepository.createVersion(version);
  }
  
  Future<Result<List<ReportVersionModel>>> getVersions(final String reportId) async {
    return _reportRepository.getVersions(reportId);
  }
  
  Future<Result<String>> generatePdf({
    required final String reportId,
    required final String businessId,
    required final String businessName,
    required final String reportName,
    required final String periodStart,
    required final String periodEnd,
    required final Map<String, dynamic> reportContent,
    final String? logoPath,
  }) async {
    return _pdfService.generateReportPdf(
      reportId: reportId,
      businessId: businessId,
      businessName: businessName,
      reportName: reportName,
      periodStart: periodStart,
      periodEnd: periodEnd,
      reportContent: reportContent,
      logoPath: logoPath,
    );
  }
  
  void setReport(final ReportModel? report) {
    final current = state.valueOrNull ?? ReportEditorState();
    state = AsyncValue.data(current.copyWith(report: report));
  }
  
  void setContent(final ReportContentModel? content) {
    final current = state.valueOrNull ?? ReportEditorState();
    state = AsyncValue.data(current.copyWith(content: content));
  }
  
  void setLoading(final bool loading) {
    final current = state.valueOrNull ?? ReportEditorState();
    state = AsyncValue.data(current.copyWith(isLoading: loading));
  }
  
  void setSaving(final bool saving) {
    final current = state.valueOrNull ?? ReportEditorState();
    state = AsyncValue.data(current.copyWith(isSaving: saving));
  }
  
  void setGeneratingPdf(final bool generating) {
    final current = state.valueOrNull ?? ReportEditorState();
    state = AsyncValue.data(current.copyWith(isGeneratingPdf: generating));
  }
}

class ReportEditorState {
  final ReportModel? report;
  final ReportContentModel? content;
  final bool isLoading;
  final bool isSaving;
  final bool isGeneratingPdf;
  final String? error;
  
  ReportEditorState({
    this.report,
    this.content,
    this.isLoading = false,
    this.isSaving = false,
    this.isGeneratingPdf = false,
    this.error,
  });
  
  ReportEditorState copyWith({
    final ReportModel? report,
    final ReportContentModel? content,
    final bool? isLoading,
    final bool? isSaving,
    final bool? isGeneratingPdf,
    final String? error,
  }) {
    return ReportEditorState(
      report: report ?? this.report,
      content: content ?? this.content,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isGeneratingPdf: isGeneratingPdf ?? this.isGeneratingPdf,
      error: error,
    );
  }
}

final reportEditorProvider = StateNotifierProvider<ReportEditorStateNotifier, AsyncValue<ReportEditorState>>((final ref) {
  return ReportEditorStateNotifier(
    ref.watch(reportRepositoryProvider),
    ref.watch(pdfServiceProvider),
  );
});

class AuditLogsStateNotifier extends StateNotifier<AsyncValue<List<AuditLogModel>>> {
  final SupabaseClient _client;
  
  AuditLogsStateNotifier(this._client) : super(const AsyncValue.loading());
  
  Future<void> loadLogs(final String businessId, {final int? limit}) async {
    state = const AsyncValue.loading();
    try {
      var query = _client
          .from('audit_logs')
          .select()
          .eq('business_id', businessId)
          .order('created_at', ascending: false);
      
      if (limit != null) {
        query = query.limit(limit);
      }
      
      final response = await query;
      final logs = response.map(AuditLogModel.fromJson).toList();
      state = AsyncValue.data(logs);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final auditLogsProvider = StateNotifierProvider.family<AuditLogsStateNotifier, AsyncValue<List<AuditLogModel>>, String>((final ref, final businessId) {
  return AuditLogsStateNotifier(ref.watch(supabaseClientProvider));
});

final supabaseClientProvider = Provider<SupabaseClient>((final ref) => getIt<SupabaseClient>());