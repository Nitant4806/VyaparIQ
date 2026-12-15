// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BusinessModelImpl _$$BusinessModelImplFromJson(Map<String, dynamic> json) =>
    _$BusinessModelImpl(
      id: json['id'] as String,
      businessName: json['business_name'] as String,
      category: json['category'] as String,
      ownerId: json['owner_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      address: json['address'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      country: json['country'] as String? ?? 'India',
      logoUrl: json['logo_url'] as String?,
      currency: json['currency'] as String? ?? AppConstants.defaultCurrency,
      timezone: json['timezone'] as String? ?? AppConstants.defaultTimezone,
      status: json['status'] as String? ?? 'active',
      ownerName: json['owner_name'] as String?,
      subscriptionPlan: json['subscription_plan'] as String?,
      subscriptionEndDate: json['subscription_end_date'] == null
          ? null
          : DateTime.parse(json['subscription_end_date'] as String),
      subscriptionActive: json['subscription_active'] as bool?,
      lastDataUpload: json['last_data_upload'] == null
          ? null
          : DateTime.parse(json['last_data_upload'] as String),
      lastReportDate: json['last_report_date'] == null
          ? null
          : DateTime.parse(json['last_report_date'] as String),
    );

Map<String, dynamic> _$$BusinessModelImplToJson(_$BusinessModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'business_name': instance.businessName,
      'category': instance.category,
      'owner_id': instance.ownerId,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'address': instance.address,
      'city': instance.city,
      'state': instance.state,
      'country': instance.country,
      'logo_url': instance.logoUrl,
      'currency': instance.currency,
      'timezone': instance.timezone,
      'status': instance.status,
      'owner_name': instance.ownerName,
      'subscription_plan': instance.subscriptionPlan,
      'subscription_end_date': instance.subscriptionEndDate?.toIso8601String(),
      'subscription_active': instance.subscriptionActive,
      'last_data_upload': instance.lastDataUpload?.toIso8601String(),
      'last_report_date': instance.lastReportDate?.toIso8601String(),
    };
