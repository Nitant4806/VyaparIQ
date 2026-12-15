// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_log_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AuditLogModelImpl _$$AuditLogModelImplFromJson(Map<String, dynamic> json) =>
    _$AuditLogModelImpl(
      id: json['id'] as String,
      actorId: json['actor_id'] as String,
      action: json['action'] as String,
      entityType: json['entity_type'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      businessId: json['business_id'] as String?,
      entityId: json['entity_id'] as String?,
      oldValues: json['old_values'] as Map<String, dynamic>?,
      newValues: json['new_values'] as Map<String, dynamic>?,
      reason: json['reason'] as String?,
      actorName: json['actor_name'] as String?,
      businessName: json['business_name'] as String?,
    );

Map<String, dynamic> _$$AuditLogModelImplToJson(_$AuditLogModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'actor_id': instance.actorId,
      'action': instance.action,
      'entity_type': instance.entityType,
      'created_at': instance.createdAt.toIso8601String(),
      'business_id': instance.businessId,
      'entity_id': instance.entityId,
      'old_values': instance.oldValues,
      'new_values': instance.newValues,
      'reason': instance.reason,
      'actor_name': instance.actorName,
      'business_name': instance.businessName,
    };
