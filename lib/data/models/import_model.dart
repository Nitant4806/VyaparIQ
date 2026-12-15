import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/utils/extensions.dart';

part 'import_model.freezed.dart';
part 'import_model.g.dart';

@freezed
class DataImportModel with _$DataImportModel {
  const factory DataImportModel({
    required final String id,
    required final String businessId,
    required final String uploadedBy,
    required final String fileName,
    required final String filePath,
    required final String importType,
    required final DateTime createdAt, @Default(0) final int rowCount,
    @Default(0) final int successCount,
    @Default(0) final int errorCount,
    @Default(0) final int warningCount,
    @Default('pending') final String status,
    final Map<String, dynamic>? importMetadata,
    final DateTime? completedAt,
  }) = _DataImportModel;
  
  factory DataImportModel.fromJson(final Map<String, dynamic> json) => _$DataImportModelFromJson(json);
}

@freezed
class ImportPreviewModel with _$ImportPreviewModel {
  const factory ImportPreviewModel({
    required final List<String> headers,
    required final List<Map<String, dynamic>> rows,
    required final int totalRows,
    required final Map<String, String> suggestedMapping,
    required final List<ValidationErrorModel> errors,
    required final List<ValidationWarningModel> warnings,
  }) = _ImportPreviewModel;
  
  factory ImportPreviewModel.fromJson(final Map<String, dynamic> json) => _$ImportPreviewModelFromJson(json);
}

@freezed
class ValidationErrorModel with _$ValidationErrorModel {
  const factory ValidationErrorModel({
    required final int rowIndex,
    required final String field,
    required final String message,
    final dynamic value,
  }) = _ValidationErrorModel;
  
  factory ValidationErrorModel.fromJson(final Map<String, dynamic> json) => _$ValidationErrorModelFromJson(json);
}

@freezed
class ValidationWarningModel with _$ValidationWarningModel {
  const factory ValidationWarningModel({
    required final int rowIndex,
    required final String field,
    required final String message,
    final dynamic value,
  }) = _ValidationWarningModel;
  
  factory ValidationWarningModel.fromJson(final Map<String, dynamic> json) => _$ValidationWarningModelFromJson(json);
}

@freezed
class ColumnMappingModel with _$ColumnMappingModel {
  const factory ColumnMappingModel({
    required final String sourceColumn,
    required final String targetField,
    required final String targetType, // string, int, double, date, datetime
    @Default(false) final bool isRequired,
    final String? defaultValue,
    final String? transform, // e.g., 'trim', 'uppercase', 'lowercase', 'currency_to_paise'
  }) = _ColumnMappingModel;
  
  factory ColumnMappingModel.fromJson(final Map<String, dynamic> json) => _$ColumnMappingModelFromJson(json);
}

@freezed
class ImportResultModel with _$ImportResultModel {
  const factory ImportResultModel({
    required final String importId,
    required final int totalRows,
    required final int successCount,
    required final int errorCount,
    required final int warningCount,
    required final List<ValidationErrorModel> errors,
    required final List<ValidationWarningModel> warnings,
    required final String status,
  }) = _ImportResultModel;
  
  factory ImportResultModel.fromJson(final Map<String, dynamic> json) => _$ImportResultModelFromJson(json);
}

extension DataImportModelX on DataImportModel {
  bool get isPending => status == 'pending';
  bool get isProcessing => status == 'processing';
  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';
  bool get isPartial => status == 'partial';
  
  String get statusDisplay => status.capitalize;
  
  double get successRate => rowCount > 0 ? (successCount / rowCount * 100) : 0;
  
  String get importTypeDisplay {
    switch (importType) {
      case 'sales_transactions':
        return 'Sales Transactions';
      case 'daily_summary':
        return 'Daily Summary';
      case 'products':
        return 'Products/Menu';
      case 'expenses':
        return 'Expenses';
      case 'inventory':
        return 'Inventory';
      case 'customers':
        return 'Customers';
      case 'services':
        return 'Services';
      case 'memberships':
        return 'Memberships';
      default:
        return importType.capitalize;
    }
  }
}