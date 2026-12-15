import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

@freezed
class NotificationModel with _$NotificationModel {
  const factory NotificationModel({
    required final String id,
    required final String userId,
    required final String title, required final String message, required final String notificationType, required final DateTime createdAt, final String? businessId,
    final DateTime? readAt,
    final Map<String, dynamic>? metadata,
  }) = _NotificationModel;
  
  factory NotificationModel.fromJson(final Map<String, dynamic> json) => _$NotificationModelFromJson(json);
}

extension NotificationModelX on NotificationModel {
  bool get isRead => readAt != null;
  bool get isUnread => readAt == null;
  
  String get timeAgo {
    final now = DateTime.now();
    final diff = now.difference(createdAt);
    
    if (diff.inDays > 365) {
      return '${(diff.inDays / 365).floor()}y ago';
    } else if (diff.inDays > 30) {
      return '${(diff.inDays / 30).floor()}mo ago';
    } else if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
