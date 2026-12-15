// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DataImportModelImpl _$$DataImportModelImplFromJson(
        Map<String, dynamic> json) =>
    _$DataImportModelImpl(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      uploadedBy: json['uploaded_by'] as String,
      fileName: json['file_name'] as String,
      filePath: json['file_path'] as String,
      importType: json['import_type'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      rowCount: (json['row_count'] as num?)?.toInt() ?? 0,
      successCount: (json['success_count'] as num?)?.toInt() ?? 0,
      errorCount: (json['error_count'] as num?)?.toInt() ?? 0,
      warningCount: (json['warning_count'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'pending',
      importMetadata: json['import_metadata'] as Map<String, dynamic>?,
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String),
    );

Map<String, dynamic> _$$DataImportModelImplToJson(
        _$DataImportModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'business_id': instance.businessId,
      'uploaded_by': instance.uploadedBy,
      'file_name': instance.fileName,
      'file_path': instance.filePath,
      'import_type': instance.importType,
      'created_at': instance.createdAt.toIso8601String(),
      'row_count': instance.rowCount,
      'success_count': instance.successCount,
      'error_count': instance.errorCount,
      'warning_count': instance.warningCount,
      'status': instance.status,
      'import_metadata': instance.importMetadata,
      'completed_at': instance.completedAt?.toIso8601String(),
    };

_$ImportPreviewModelImpl _$$ImportPreviewModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ImportPreviewModelImpl(
      headers:
          (json['headers'] as List<dynamic>).map((e) => e as String).toList(),
      rows: (json['rows'] as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .toList(),
      totalRows: (json['total_rows'] as num).toInt(),
      suggestedMapping:
          Map<String, String>.from(json['suggested_mapping'] as Map),
      errors: (json['errors'] as List<dynamic>)
          .map((e) => ValidationErrorModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      warnings: (json['warnings'] as List<dynamic>)
          .map(
              (e) => ValidationWarningModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$ImportPreviewModelImplToJson(
        _$ImportPreviewModelImpl instance) =>
    <String, dynamic>{
      'headers': instance.headers,
      'rows': instance.rows,
      'total_rows': instance.totalRows,
      'suggested_mapping': instance.suggestedMapping,
      'errors': instance.errors,
      'warnings': instance.warnings,
    };

_$ValidationErrorModelImpl _$$ValidationErrorModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ValidationErrorModelImpl(
      rowIndex: (json['row_index'] as num).toInt(),
      field: json['field'] as String,
      message: json['message'] as String,
      value: json['value'],
    );

Map<String, dynamic> _$$ValidationErrorModelImplToJson(
        _$ValidationErrorModelImpl instance) =>
    <String, dynamic>{
      'row_index': instance.rowIndex,
      'field': instance.field,
      'message': instance.message,
      'value': instance.value,
    };

_$ValidationWarningModelImpl _$$ValidationWarningModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ValidationWarningModelImpl(
      rowIndex: (json['row_index'] as num).toInt(),
      field: json['field'] as String,
      message: json['message'] as String,
      value: json['value'],
    );

Map<String, dynamic> _$$ValidationWarningModelImplToJson(
        _$ValidationWarningModelImpl instance) =>
    <String, dynamic>{
      'row_index': instance.rowIndex,
      'field': instance.field,
      'message': instance.message,
      'value': instance.value,
    };

_$ColumnMappingModelImpl _$$ColumnMappingModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ColumnMappingModelImpl(
      sourceColumn: json['source_column'] as String,
      targetField: json['target_field'] as String,
      targetType: json['target_type'] as String,
      isRequired: json['is_required'] as bool? ?? false,
      defaultValue: json['default_value'] as String?,
      transform: json['transform'] as String?,
    );

Map<String, dynamic> _$$ColumnMappingModelImplToJson(
        _$ColumnMappingModelImpl instance) =>
    <String, dynamic>{
      'source_column': instance.sourceColumn,
      'target_field': instance.targetField,
      'target_type': instance.targetType,
      'is_required': instance.isRequired,
      'default_value': instance.defaultValue,
      'transform': instance.transform,
    };

_$ImportResultModelImpl _$$ImportResultModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ImportResultModelImpl(
      importId: json['import_id'] as String,
      totalRows: (json['total_rows'] as num).toInt(),
      successCount: (json['success_count'] as num).toInt(),
      errorCount: (json['error_count'] as num).toInt(),
      warningCount: (json['warning_count'] as num).toInt(),
      errors: (json['errors'] as List<dynamic>)
          .map((e) => ValidationErrorModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      warnings: (json['warnings'] as List<dynamic>)
          .map(
              (e) => ValidationWarningModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: json['status'] as String,
    );

Map<String, dynamic> _$$ImportResultModelImplToJson(
        _$ImportResultModelImpl instance) =>
    <String, dynamic>{
      'import_id': instance.importId,
      'total_rows': instance.totalRows,
      'success_count': instance.successCount,
      'error_count': instance.errorCount,
      'warning_count': instance.warningCount,
      'errors': instance.errors,
      'warnings': instance.warnings,
      'status': instance.status,
    };
