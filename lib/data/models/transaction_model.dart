import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/utils/currency_formatter.dart';

part 'transaction_model.freezed.dart';
part 'transaction_model.g.dart';

@freezed
class TransactionModel with _$TransactionModel {
  const factory TransactionModel({
    required final String id,
    required final String businessId,
    required final String transactionReference,
    required final DateTime transactionDate,
    required final int grossAmountPaise, required final DateTime createdAt, required final DateTime updatedAt, final DateTime? transactionTime,
    @Default(0) final int discountPaise,
    @Default(0) final int refundPaise,
    final String? paymentMethod,
    final String? sourceImportId,
    // Computed
    final List<TransactionItemModel>? items,
  }) = _TransactionModel;
  
  factory TransactionModel.fromJson(final Map<String, dynamic> json) => _$TransactionModelFromJson(json);
}

@freezed
class TransactionItemModel with _$TransactionItemModel {
  const factory TransactionItemModel({
    required final String id,
    required final String businessId,
    required final String transactionId,
    required final String productName, required final int quantity, required final int unitPricePaise, required final DateTime createdAt, final String? productId,
    final String? category,
    @Default(0) final int discountPaise,
    @Default(0) final int lineTotalPaise,
  }) = _TransactionItemModel;
  
  factory TransactionItemModel.fromJson(final Map<String, dynamic> json) => _$TransactionItemModelFromJson(json);
}

extension TransactionModelX on TransactionModel {
  int get netAmountPaise => grossAmountPaise - discountPaise - refundPaise;
  
  double get grossAmountRupees => grossAmountPaise / 100;
  double get netAmountRupees => netAmountPaise / 100;
  double get discountRupees => discountPaise / 100;
  double get refundRupees => refundPaise / 100;
  
  String get formattedGrossAmount => CurrencyFormatter.formatPaise(grossAmountPaise);
  String get formattedNetAmount => CurrencyFormatter.formatPaise(netAmountPaise);
  
  DateTime get dateOnly => DateTime(transactionDate.year, transactionDate.month, transactionDate.day);
  
  bool get hasDiscount => discountPaise > 0;
  bool get hasRefund => refundPaise > 0;
  bool get hasItems => items != null && items!.isNotEmpty;
  
  int get totalQuantity => items?.fold<int>(0, (final sum, final item) => sum + item.quantity) ?? 0;
}

extension TransactionItemModelX on TransactionItemModel {
  int get computedLineTotalPaise => lineTotalPaise > 0 ? lineTotalPaise : quantity * unitPricePaise - discountPaise;
  double get lineTotalRupees => computedLineTotalPaise / 100;
  double get unitPriceRupees => unitPricePaise / 100;

  String get formattedUnitPrice => CurrencyFormatter.formatPaise(unitPricePaise);
  String get formattedLineTotal => CurrencyFormatter.formatPaise(computedLineTotalPaise);
}