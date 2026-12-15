import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/utils/extensions.dart';

part 'insight_model.freezed.dart';
part 'insight_model.g.dart';

@freezed
class InsightModel with _$InsightModel {
  const factory InsightModel({
    required final String id,
    required final String businessId,
    required final String title, required final String description, required final DateTime createdAt, final String? reportId,
    final Map<String, dynamic>? evidence,
    final String? confidence,
    @Default('pending') final String status,
    final String? createdBy,
    final DateTime? updatedAt,
  }) = _InsightModel;
  
  factory InsightModel.fromJson(final Map<String, dynamic> json) => _$InsightModelFromJson(json);
}

@freezed
class RecommendationModel with _$RecommendationModel {
  const factory RecommendationModel({
    required final String id,
    required final String businessId,
    required final String title, required final String description, required final DateTime createdAt, required final DateTime updatedAt, final String? reportId,
    final String? businessProblem,
    final String? proposedAction,
    final String? expectedOutcome,
    final String? priority,
    final String? successMetric,
    final DateTime? startDate,
    final DateTime? endDate,
    @Default('proposed') final String status,
    final String? outcome,
    final String? createdBy,
  }) = _RecommendationModel;
  
  factory RecommendationModel.fromJson(final Map<String, dynamic> json) => _$RecommendationModelFromJson(json);
}

extension InsightModelX on InsightModel {
  bool get isPending => status == 'pending';
  bool get isReviewed => status == 'reviewed';
  bool get isPublished => status == 'published';
  bool get isArchived => status == 'archived';
  
  String get confidenceDisplay => (confidence ?? 'medium').capitalize;
  String get statusDisplay => status.capitalize;
}

extension RecommendationModelX on RecommendationModel {
  bool get isProposed => status == 'proposed';
  bool get isApproved => status == 'approved';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isEvaluated => status == 'evaluated';
  bool get isCancelled => status == 'cancelled';
  
  String get priorityDisplay => (priority ?? 'medium').capitalize;
  String get statusDisplay => status.replaceAll('_', ' ').titleCase;
  
  bool get isActive => isApproved || isInProgress;
  bool get isFinished => isCompleted || isEvaluated || isCancelled;
  
  int get daysRemaining {
    if (endDate == null) return -1;
    final now = DateTime.now();
    if (now.isAfter(endDate!)) return 0;
    return endDate!.difference(now).inDays;
  }
  
  double get progressPercent {
    if (startDate == null || endDate == null) return 0;
    final now = DateTime.now();
    if (now.isBefore(startDate!)) return 0;
    if (now.isAfter(endDate!)) return 100;
    final total = endDate!.difference(startDate!).inDays;
    if (total <= 0) return 100;
    final elapsed = now.difference(startDate!).inDays;
    return ((elapsed / total) * 100).clamp(0.0, 100.0).toDouble();
  }
}