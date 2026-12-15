// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProductModelImpl _$$ProductModelImplFromJson(Map<String, dynamic> json) =>
    _$ProductModelImpl(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      productName: json['product_name'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      category: json['category'] as String?,
      sellingPricePaise: (json['selling_price_paise'] as num?)?.toInt(),
      unitCostPaise: (json['unit_cost_paise'] as num?)?.toInt(),
      status: json['status'] as String? ?? 'active',
    );

Map<String, dynamic> _$$ProductModelImplToJson(_$ProductModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'business_id': instance.businessId,
      'product_name': instance.productName,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'category': instance.category,
      'selling_price_paise': instance.sellingPricePaise,
      'unit_cost_paise': instance.unitCostPaise,
      'status': instance.status,
    };
