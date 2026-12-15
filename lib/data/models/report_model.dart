import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/utils/extensions.dart';

part 'report_model.freezed.dart';
part 'report_model.g.dart';

@freezed
class ReportModel with _$ReportModel {
  const factory ReportModel({
    required final String id,
    required final String businessId,
    required final String reportName,
    required final String reportType,
    required final DateTime periodStart,
    required final DateTime periodEnd,
    required final String createdBy, required final DateTime createdAt, required final DateTime updatedAt, @Default('draft') final String status,
    @Default(1) final int currentVersion,
    final DateTime? publishedAt,
    // Computed
    final String? businessName,
    final ReportContentModel? content,
    final List<ReportVersionModel>? versions,
  }) = _ReportModel;
  
  factory ReportModel.fromJson(final Map<String, dynamic> json) => _$ReportModelFromJson(json);
}

@freezed
class ReportContentModel with _$ReportContentModel {
  const factory ReportContentModel({
    required final List<KpiCardModel> kpis, required final List<ChartDataModel> charts, required final List<InsightSummaryModel> insights, required final List<RecommendationSummaryModel> recommendations, final String? executiveSummary,
    final String? methodology,
    final String? dataLimitations,
    final Map<String, dynamic>? metadata,
  }) = _ReportContentModel;
  
  factory ReportContentModel.fromJson(final Map<String, dynamic> json) => _$ReportContentModelFromJson(json);
}

@freezed
class KpiCardModel with _$KpiCardModel {
  const factory KpiCardModel({
    required final String key,
    required final String label,
    required final String value,
    final String? comparisonValue,
    final String? comparisonLabel,
    final double? growthPercent,
    final String? trend, // up, down, neutral
    final String? format, // currency, number, percentage
    final int? sortOrder,
  }) = _KpiCardModel;
  
  factory KpiCardModel.fromJson(final Map<String, dynamic> json) => _$KpiCardModelFromJson(json);
}

@freezed
class ChartDataModel with _$ChartDataModel {
  const factory ChartDataModel({
    required final String id,
    required final String title,
    required final String type, // line, bar, pie, area
    required final List<ChartSeriesModel> series,
    final ChartConfigModel? config,
    final String? description,
  }) = _ChartDataModel;
  
  factory ChartDataModel.fromJson(final Map<String, dynamic> json) => _$ChartDataModelFromJson(json);
}

@freezed
class ChartSeriesModel with _$ChartSeriesModel {
  const factory ChartSeriesModel({
    required final String name,
    required final List<ChartPointModel> data,
    final String? color,
    final String? type, // line, bar, area
  }) = _ChartSeriesModel;
  
  factory ChartSeriesModel.fromJson(final Map<String, dynamic> json) => _$ChartSeriesModelFromJson(json);
}

@freezed
class ChartPointModel with _$ChartPointModel {
  const factory ChartPointModel({
    required final String x,
    required final double y,
    final String? label,
    final Map<String, dynamic>? metadata,
  }) = _ChartPointModel;
  
  factory ChartPointModel.fromJson(final Map<String, dynamic> json) => _$ChartPointModelFromJson(json);
}

@freezed
class ChartConfigModel with _$ChartConfigModel {
  const factory ChartConfigModel({
    final String? xAxisLabel,
    final String? yAxisLabel,
    final bool? showLegend,
    final bool? showGrid,
    final bool? animate,
    final String? dateFormat,
    final double? minY,
    final double? maxY,
  }) = _ChartConfigModel;
  
  factory ChartConfigModel.fromJson(final Map<String, dynamic> json) => _$ChartConfigModelFromJson(json);
}

@freezed
class InsightSummaryModel with _$InsightSummaryModel {
  const factory InsightSummaryModel({
    required final String id,
    required final String title,
    required final String description,
    final String? evidence,
    final String? confidence,
    final String? period,
  }) = _InsightSummaryModel;
  
  factory InsightSummaryModel.fromJson(final Map<String, dynamic> json) => _$InsightSummaryModelFromJson(json);
}

@freezed
class RecommendationSummaryModel with _$RecommendationSummaryModel {
  const factory RecommendationSummaryModel({
    required final String id,
    required final String title,
    required final String description,
    required final String priority,
    final String? successMetric,
    final DateTime? startDate,
    final DateTime? endDate,
    final String? status,
  }) = _RecommendationSummaryModel;
  
  factory RecommendationSummaryModel.fromJson(final Map<String, dynamic> json) => _$RecommendationSummaryModelFromJson(json);
}

@freezed
class ReportVersionModel with _$ReportVersionModel {
  const factory ReportVersionModel({
    required final String id,
    required final String reportId,
    required final int versionNumber,
    required final ReportContentModel reportContent,
    required final String createdBy, required final DateTime createdAt, final String? pdfFilePath,
    final String? revisionReason,
  }) = _ReportVersionModel;
  
  factory ReportVersionModel.fromJson(final Map<String, dynamic> json) => _$ReportVersionModelFromJson(json);
}

extension ReportModelX on ReportModel {
  bool get isDraft => status == 'draft';
  bool get isPublished => status == 'published';
  bool get isArchived => status == 'archived';
  
  String get periodLabel {
    final start = periodStart;
    final end = periodEnd;
    if (start.year == end.year && start.month == end.month && start.day == end.day) {
      return '${start.day} ${start.monthName} ${start.year}';
    }
    if (start.year == end.year && start.month == end.month) {
      return '${start.monthName} ${start.year}';
    }
    if (start.year == end.year) {
      return '${start.shortMonthName} - ${end.monthName} ${end.year}';
    }
    return '${start.day} ${start.shortMonthName} ${start.year} - ${end.day} ${end.shortMonthName} ${end.year}';
  }
  
  String get statusDisplay => status.capitalize;
}