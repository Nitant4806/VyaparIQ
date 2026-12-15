// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TransactionModelImpl _$$TransactionModelImplFromJson(
        Map<String, dynamic> json) =>
    _$TransactionModelImpl(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      transactionReference: json['transaction_reference'] as String,
      transactionDate: DateTime.parse(json['transaction_date'] as String),
      grossAmountPaise: (json['gross_amount_paise'] as num).toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      transactionTime: json['transaction_time'] == null
          ? null
          : DateTime.parse(json['transaction_time'] as String),
      discountPaise: (json['discount_paise'] as num?)?.toInt() ?? 0,
      refundPaise: (json['refund_paise'] as num?)?.toInt() ?? 0,
      paymentMethod: json['payment_method'] as String?,
      sourceImportId: json['source_import_id'] as String?,
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => TransactionItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$TransactionModelImplToJson(
        _$TransactionModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'business_id': instance.businessId,
      'transaction_reference': instance.transactionReference,
      'transaction_date': instance.transactionDate.toIso8601String(),
      'gross_amount_paise': instance.grossAmountPaise,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'transaction_time': instance.transactionTime?.toIso8601String(),
      'discount_paise': instance.discountPaise,
      'refund_paise': instance.refundPaise,
      'payment_method': instance.paymentMethod,
      'source_import_id': instance.sourceImportId,
      'items': instance.items,
    };

_$TransactionItemModelImpl _$$TransactionItemModelImplFromJson(
        Map<String, dynamic> json) =>
    _$TransactionItemModelImpl(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      transactionId: json['transaction_id'] as String,
      productName: json['product_name'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitPricePaise: (json['unit_price_paise'] as num).toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
      productId: json['product_id'] as String?,
      category: json['category'] as String?,
      discountPaise: (json['discount_paise'] as num?)?.toInt() ?? 0,
      lineTotalPaise: (json['line_total_paise'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$TransactionItemModelImplToJson(
        _$TransactionItemModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'business_id': instance.businessId,
      'transaction_id': instance.transactionId,
      'product_name': instance.productName,
      'quantity': instance.quantity,
      'unit_price_paise': instance.unitPricePaise,
      'created_at': instance.createdAt.toIso8601String(),
      'product_id': instance.productId,
      'category': instance.category,
      'discount_paise': instance.discountPaise,
      'line_total_paise': instance.lineTotalPaise,
    };
