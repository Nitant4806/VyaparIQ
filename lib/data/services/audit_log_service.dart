import 'package:supabase_flutter/supabase_flutter.dart';

/// Best-effort audit logger for admin actions.
/// Never throws so primary operations are never blocked if logging fails.
class AuditLogService {
  AuditLogService._();

  static Future<void> record({
    required final String action,
    required final String entityType,
    final String? businessId,
    final String? entityId,
    final Map<String, dynamic>? oldValues,
    final Map<String, dynamic>? newValues,
    final String? reason,
  }) async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) return;

      await client.from('audit_logs').insert({
        'actor_id': user.id,
        if (businessId != null && businessId.isNotEmpty) 'business_id': businessId,
        'action': action,
        'entity_type': entityType,
        if (entityId != null && entityId.isNotEmpty) 'entity_id': entityId,
        if (oldValues != null) 'old_values': oldValues,
        if (newValues != null) 'new_values': newValues,
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      });
    } on Exception catch (_) {
      // Best-effort audit logging
    }
  }
}
