import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/utils/extensions.dart';

part 'audit_log_model.freezed.dart';
part 'audit_log_model.g.dart';

@freezed
class AuditLogModel with _$AuditLogModel {
  const factory AuditLogModel({
    required final String id,
    required final String actorId,
    required final String action, required final String entityType, required final DateTime createdAt, final String? businessId,
    final String? entityId,
    final Map<String, dynamic>? oldValues,
    final Map<String, dynamic>? newValues,
    final String? reason,
    // Computed
    final String? actorName,
    final String? businessName,
  }) = _AuditLogModel;
  
  factory AuditLogModel.fromJson(final Map<String, dynamic> json) => _$AuditLogModelFromJson(json);
}

extension AuditLogModelX on AuditLogModel {
  String get actionDisplay {
    switch (action) {
      case 'create':
        return 'Created';
      case 'update':
        return 'Updated';
      case 'delete':
        return 'Deleted';
      case 'import':
        return 'Imported';
      case 'publish':
        return 'Published';
      case 'archive':
        return 'Archived';
      case 'activate':
        return 'Activated';
      case 'deactivate':
        return 'Deactivated';
      case 'login':
        return 'Logged In';
      case 'logout':
        return 'Logged Out';
      default:
        return action.capitalize;
    }
  }
  
  String get entityDisplay {
    switch (entityType) {
      case 'business':
        return 'Business';
      case 'transaction':
        return 'Transaction';
      case 'product':
        return 'Product';
      case 'report':
        return 'Report';
      case 'insight':
        return 'Insight';
      case 'recommendation':
        return 'Recommendation';
      case 'user':
        return 'User';
      case 'subscription':
        return 'Subscription';
      case 'import':
        return 'Data Import';
      default:
        return entityType.capitalize;
    }
  }
  
  String get description {
    final entity = entityDisplay;
    final action = actionDisplay.toLowerCase();
    final name = businessName ?? entityId ?? 'Unknown';
    return '$action $entity: $name';
  }
  
  bool get hasChanges => oldValues != null && newValues != null;
  
  Map<String, dynamic> get changedFields {
    if (oldValues == null || newValues == null) return {};
    final changes = <String, dynamic>{};
    for (final key in newValues!.keys) {
      if (oldValues![key] != newValues![key]) {
        changes[key] = {
          'old': oldValues![key],
          'new': newValues![key],
        };
      }
    }
    return changes;
  }
}