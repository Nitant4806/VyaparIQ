// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReportModelImpl _$$ReportModelImplFromJson(Map<String, dynamic> json) =>
    _$ReportModelImpl(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      reportName: json['report_name'] as String,
      reportType: json['report_type'] as String,
      periodStart: DateTime.parse(json['period_start'] as String),
      periodEnd: DateTime.parse(json['period_end'] as String),
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      status: json['status'] as String? ?? 'draft',
      currentVersion: (json['current_version'] as num?)?.toInt() ?? 1,
      publishedAt: json['published_at'] == null
          ? null
          : DateTime.parse(json['published_at'] as String),
      businessName: json['business_name'] as String?,
      content: json['content'] == null
          ? null
          : ReportContentModel.fromJson(
              json['content'] as Map<String, dynamic>),
      versions: (json['versions'] as List<dynamic>?)
          ?.map((e) => ReportVersionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$ReportModelImplToJson(_$ReportModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'business_id': instance.businessId,
      'report_name': instance.reportName,
      'report_type': instance.reportType,
      'period_start': instance.periodStart.toIso8601String(),
      'period_end': instance.periodEnd.toIso8601String(),
      'created_by': instance.createdBy,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'status': instance.status,
      'current_version': instance.currentVersion,
      'published_at': instance.publishedAt?.toIso8601String(),
      'business_name': instance.businessName,
      'content': instance.content,
      'versions': instance.versions,
    };

_$ReportContentModelImpl _$$ReportContentModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ReportContentModelImpl(
      kpis: (json['kpis'] as List<dynamic>)
          .map((e) => KpiCardModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      charts: (json['charts'] as List<dynamic>)
          .map((e) => ChartDataModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      insights: (json['insights'] as List<dynamic>)
          .map((e) => InsightSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      recommendations: (json['recommendations'] as List<dynamic>)
          .map((e) =>
              RecommendationSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      executiveSummary: json['executive_summary'] as String?,
      methodology: json['methodology'] as String?,
      dataLimitations: json['data_limitations'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$$ReportContentModelImplToJson(
        _$ReportContentModelImpl instance) =>
    <String, dynamic>{
      'kpis': instance.kpis,
      'charts': instance.charts,
      'insights': instance.insights,
      'recommendations': instance.recommendations,
      'executive_summary': instance.executiveSummary,
      'methodology': instance.methodology,
      'data_limitations': instance.dataLimitations,
      'metadata': instance.metadata,
    };

_$KpiCardModelImpl _$$KpiCardModelImplFromJson(Map<String, dynamic> json) =>
    _$KpiCardModelImpl(
      key: json['key'] as String,
      label: json['label'] as String,
      value: json['value'] as String,
      comparisonValue: json['comparison_value'] as String?,
      comparisonLabel: json['comparison_label'] as String?,
      growthPercent: (json['growth_percent'] as num?)?.toDouble(),
      trend: json['trend'] as String?,
      format: json['format'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$KpiCardModelImplToJson(_$KpiCardModelImpl instance) =>
    <String, dynamic>{
      'key': instance.key,
      'label': instance.label,
      'value': instance.value,
      'comparison_value': instance.comparisonValue,
      'comparison_label': instance.comparisonLabel,
      'growth_percent': instance.growthPercent,
      'trend': instance.trend,
      'format': instance.format,
      'sort_order': instance.sortOrder,
    };

_$ChartDataModelImpl _$$ChartDataModelImplFromJson(Map<String, dynamic> json) =>
    _$ChartDataModelImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      type: json['type'] as String,
      series: (json['series'] as List<dynamic>)
          .map((e) => ChartSeriesModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      config: json['config'] == null
          ? null
          : ChartConfigModel.fromJson(json['config'] as Map<String, dynamic>),
      description: json['description'] as String?,
    );

Map<String, dynamic> _$$ChartDataModelImplToJson(
        _$ChartDataModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'type': instance.type,
      'series': instance.series,
      'config': instance.config,
      'description': instance.description,
    };

_$ChartSeriesModelImpl _$$ChartSeriesModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ChartSeriesModelImpl(
      name: json['name'] as String,
      data: (json['data'] as List<dynamic>)
          .map((e) => ChartPointModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      color: json['color'] as String?,
      type: json['type'] as String?,
    );

Map<String, dynamic> _$$ChartSeriesModelImplToJson(
        _$ChartSeriesModelImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'data': instance.data,
      'color': instance.color,
      'type': instance.type,
    };

_$ChartPointModelImpl _$$ChartPointModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ChartPointModelImpl(
      x: json['x'] as String,
      y: (json['y'] as num).toDouble(),
      label: json['label'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$$ChartPointModelImplToJson(
        _$ChartPointModelImpl instance) =>
    <String, dynamic>{
      'x': instance.x,
      'y': instance.y,
      'label': instance.label,
      'metadata': instance.metadata,
    };

_$ChartConfigModelImpl _$$ChartConfigModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ChartConfigModelImpl(
      xAxisLabel: json['x_axis_label'] as String?,
      yAxisLabel: json['y_axis_label'] as String?,
      showLegend: json['show_legend'] as bool?,
      showGrid: json['show_grid'] as bool?,
      animate: json['animate'] as bool?,
      dateFormat: json['date_format'] as String?,
      minY: (json['min_y'] as num?)?.toDouble(),
      maxY: (json['max_y'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$$ChartConfigModelImplToJson(
        _$ChartConfigModelImpl instance) =>
    <String, dynamic>{
      'x_axis_label': instance.xAxisLabel,
      'y_axis_label': instance.yAxisLabel,
      'show_legend': instance.showLegend,
      'show_grid': instance.showGrid,
      'animate': instance.animate,
      'date_format': instance.dateFormat,
      'min_y': instance.minY,
      'max_y': instance.maxY,
    };

_$InsightSummaryModelImpl _$$InsightSummaryModelImplFromJson(
        Map<String, dynamic> json) =>
    _$InsightSummaryModelImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      evidence: json['evidence'] as String?,
      confidence: json['confidence'] as String?,
      period: json['period'] as String?,
    );

Map<String, dynamic> _$$InsightSummaryModelImplToJson(
        _$InsightSummaryModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'evidence': instance.evidence,
      'confidence': instance.confidence,
      'period': instance.period,
    };

_$RecommendationSummaryModelImpl _$$RecommendationSummaryModelImplFromJson(
        Map<String, dynamic> json) =>
    _$RecommendationSummaryModelImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      priority: json['priority'] as String,
      successMetric: json['success_metric'] as String?,
      startDate: json['start_date'] == null
          ? null
          : DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] == null
          ? null
          : DateTime.parse(json['end_date'] as String),
      status: json['status'] as String?,
    );

Map<String, dynamic> _$$RecommendationSummaryModelImplToJson(
        _$RecommendationSummaryModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'priority': instance.priority,
      'success_metric': instance.successMetric,
      'start_date': instance.startDate?.toIso8601String(),
      'end_date': instance.endDate?.toIso8601String(),
      'status': instance.status,
    };

_$ReportVersionModelImpl _$$ReportVersionModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ReportVersionModelImpl(
      id: json['id'] as String,
      reportId: json['report_id'] as String,
      versionNumber: (json['version_number'] as num).toInt(),
      reportContent: ReportContentModel.fromJson(
          json['report_content'] as Map<String, dynamic>),
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      pdfFilePath: json['pdf_file_path'] as String?,
      revisionReason: json['revision_reason'] as String?,
    );

Map<String, dynamic> _$$ReportVersionModelImplToJson(
        _$ReportVersionModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'report_id': instance.reportId,
      'version_number': instance.versionNumber,
      'report_content': instance.reportContent,
      'created_by': instance.createdBy,
      'created_at': instance.createdAt.toIso8601String(),
      'pdf_file_path': instance.pdfFilePath,
      'revision_reason': instance.revisionReason,
    };
