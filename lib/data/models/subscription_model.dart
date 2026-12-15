import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/utils/extensions.dart';

part 'subscription_model.freezed.dart';
part 'subscription_model.g.dart';

@freezed
class SubscriptionModel with _$SubscriptionModel {
  const factory SubscriptionModel({
    required final String id,
    required final String businessId,
    required final String planName,
    required final DateTime startDate,
    required final DateTime endDate,
    required final int pricePaise,
    required final DateTime createdAt, required final DateTime updatedAt, @Default('pending') final String paymentStatus,
    @Default('active') final String subscriptionStatus,
  }) = _SubscriptionModel;
  
  factory SubscriptionModel.fromJson(final Map<String, dynamic> json) => _$SubscriptionModelFromJson(json);
}

extension SubscriptionModelX on SubscriptionModel {
  bool get isActive => subscriptionStatus == 'active';
  bool get isPaused => subscriptionStatus == 'paused';
  bool get isCancelled => subscriptionStatus == 'cancelled';
  bool get isExpired => subscriptionStatus == 'expired' || DateTime.now().isAfter(endDate);
  
  bool get isPaymentPaid => paymentStatus == 'paid';
  bool get isPaymentPending => paymentStatus == 'pending';
  bool get isPaymentFailed => paymentStatus == 'failed';
  
  int get daysRemaining {
    final now = DateTime.now();
    if (now.isAfter(endDate)) return 0;
    return endDate.difference(now).inDays;
  }
  
  double get progressPercent {
    final total = endDate.difference(startDate).inDays;
    final elapsed = DateTime.now().difference(startDate).inDays;
    if (total <= 0) return 100;
    return ((elapsed / total) * 100).clamp(0.0, 100.0).toDouble();
  }
  
  String get planDisplay => planName.capitalize;
  String get statusDisplay => subscriptionStatus.capitalize;
  String get paymentStatusDisplay => paymentStatus.capitalize;
  
  double get priceRupees => pricePaise / 100;
  String get formattedPrice => '₹${priceRupees.toStringAsFixed(0)}';
}