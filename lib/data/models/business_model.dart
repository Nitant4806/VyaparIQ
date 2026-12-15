import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/extensions.dart';

part 'business_model.freezed.dart';
part 'business_model.g.dart';

@freezed
class BusinessModel with _$BusinessModel {
  const factory BusinessModel({
    required final String id,
    required final String businessName,
    required final String category,
    required final String ownerId,
    required final DateTime createdAt,
    required final DateTime updatedAt,
    final String? address,
    final String? city,
    final String? state,
    @Default('India') final String country,
    final String? logoUrl,
    @Default(AppConstants.defaultCurrency) final String currency,
    @Default(AppConstants.defaultTimezone) final String timezone,
    @Default('active') final String status,
    // Computed fields (auto snake_case from freezed)
    final String? ownerName,
    final String? subscriptionPlan,
    final DateTime? subscriptionEndDate,
    final bool? subscriptionActive,
    final DateTime? lastDataUpload,
    final DateTime? lastReportDate,
  }) = _BusinessModel;
  
  factory BusinessModel.fromJson(final Map<String, dynamic> json) => _$BusinessModelFromJson(json);
}

extension BusinessModelX on BusinessModel {
  bool get isActive => status == 'active';
  bool get isInactive => status == 'inactive';
  bool get isSuspended => status == 'suspended';
  
  String get displayAddress {
    final parts = <String>[];
    if (address != null && address!.isNotEmpty) parts.add(address!);
    if (city != null && city!.isNotEmpty) parts.add(city!);
    if (state != null && state!.isNotEmpty) parts.add(state!);
    if (country.isNotEmpty) parts.add(country);
    return parts.join(', ');
  }
  
  String get categoryDisplay {
    return category.capitalize;
  }
  
  String get statusDisplay {
    return status.capitalize;
  }
}