// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'insight_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$InsightModelImpl _$$InsightModelImplFromJson(Map<String, dynamic> json) =>
    _$InsightModelImpl(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      reportId: json['report_id'] as String?,
      evidence: json['evidence'] as Map<String, dynamic>?,
      confidence: json['confidence'] as String?,
      status: json['status'] as String? ?? 'pending',
      createdBy: json['created_by'] as String?,
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$InsightModelImplToJson(_$InsightModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'business_id': instance.businessId,
      'title': instance.title,
      'description': instance.description,
      'created_at': instance.createdAt.toIso8601String(),
      'report_id': instance.reportId,
      'evidence': instance.evidence,
      'confidence': instance.confidence,
      'status': instance.status,
      'created_by': instance.createdBy,
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

_$RecommendationModelImpl _$$RecommendationModelImplFromJson(
        Map<String, dynamic> json) =>
    _$RecommendationModelImpl(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      reportId: json['report_id'] as String?,
      businessProblem: json['business_problem'] as String?,
      proposedAction: json['proposed_action'] as String?,
      expectedOutcome: json['expected_outcome'] as String?,
      priority: json['priority'] as String?,
      successMetric: json['success_metric'] as String?,
      startDate: json['start_date'] == null
          ? null
          : DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] == null
          ? null
          : DateTime.parse(json['end_date'] as String),
      status: json['status'] as String? ?? 'proposed',
      outcome: json['outcome'] as String?,
      createdBy: json['created_by'] as String?,
    );

Map<String, dynamic> _$$RecommendationModelImplToJson(
        _$RecommendationModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'business_id': instance.businessId,
      'title': instance.title,
      'description': instance.description,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'report_id': instance.reportId,
      'business_problem': instance.businessProblem,
      'proposed_action': instance.proposedAction,
      'expected_outcome': instance.expectedOutcome,
      'priority': instance.priority,
      'success_metric': instance.successMetric,
      'start_date': instance.startDate?.toIso8601String(),
      'end_date': instance.endDate?.toIso8601String(),
      'status': instance.status,
      'outcome': instance.outcome,
      'created_by': instance.createdBy,
    };
