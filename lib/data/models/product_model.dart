import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/utils/extensions.dart';

part 'product_model.freezed.dart';
part 'product_model.g.dart';

@freezed
class ProductModel with _$ProductModel {
  const factory ProductModel({
    required final String id,
    required final String businessId,
    required final String productName,
    required final DateTime createdAt, required final DateTime updatedAt, final String? category,
    final int? sellingPricePaise,
    final int? unitCostPaise,
    @Default('active') final String status,
  }) = _ProductModel;
  
  factory ProductModel.fromJson(final Map<String, dynamic> json) => _$ProductModelFromJson(json);
}

extension ProductModelX on ProductModel {
  bool get isActive => status == 'active';
  
  double get sellingPriceRupees => (sellingPricePaise ?? 0) / 100;
  double get unitCostRupees => (unitCostPaise ?? 0) / 100;
  
  String get formattedSellingPrice => sellingPricePaise != null 
      ? '₹${sellingPriceRupees.toStringAsFixed(2)}' 
      : 'N/A';
  String get formattedUnitCost => unitCostPaise != null 
      ? '₹${unitCostRupees.toStringAsFixed(2)}' 
      : 'N/A';
  
  int? get contributionMarginPaise {
    if (sellingPricePaise == null || unitCostPaise == null) return null;
    return sellingPricePaise! - unitCostPaise!;
  }
  
  double? get contributionMarginPercent {
    if (sellingPricePaise == null || unitCostPaise == null || sellingPricePaise! == 0) return null;
    return contributionMarginPaise! / sellingPricePaise! * 100;
  }
  
  String get statusDisplay => status.capitalize;
}