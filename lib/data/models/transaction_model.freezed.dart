// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

TransactionModel _$TransactionModelFromJson(Map<String, dynamic> json) {
  return _TransactionModel.fromJson(json);
}

/// @nodoc
mixin _$TransactionModel {
  String get id => throw _privateConstructorUsedError;
  String get businessId => throw _privateConstructorUsedError;
  String get transactionReference => throw _privateConstructorUsedError;
  DateTime get transactionDate => throw _privateConstructorUsedError;
  int get grossAmountPaise => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  DateTime? get transactionTime => throw _privateConstructorUsedError;
  int get discountPaise => throw _privateConstructorUsedError;
  int get refundPaise => throw _privateConstructorUsedError;
  String? get paymentMethod => throw _privateConstructorUsedError;
  String? get sourceImportId => throw _privateConstructorUsedError; // Computed
  List<TransactionItemModel>? get items => throw _privateConstructorUsedError;

  /// Serializes this TransactionModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TransactionModelCopyWith<TransactionModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TransactionModelCopyWith<$Res> {
  factory $TransactionModelCopyWith(
          TransactionModel value, $Res Function(TransactionModel) then) =
      _$TransactionModelCopyWithImpl<$Res, TransactionModel>;
  @useResult
  $Res call(
      {String id,
      String businessId,
      String transactionReference,
      DateTime transactionDate,
      int grossAmountPaise,
      DateTime createdAt,
      DateTime updatedAt,
      DateTime? transactionTime,
      int discountPaise,
      int refundPaise,
      String? paymentMethod,
      String? sourceImportId,
      List<TransactionItemModel>? items});
}

/// @nodoc
class _$TransactionModelCopyWithImpl<$Res, $Val extends TransactionModel>
    implements $TransactionModelCopyWith<$Res> {
  _$TransactionModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? transactionReference = null,
    Object? transactionDate = null,
    Object? grossAmountPaise = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? transactionTime = freezed,
    Object? discountPaise = null,
    Object? refundPaise = null,
    Object? paymentMethod = freezed,
    Object? sourceImportId = freezed,
    Object? items = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      businessId: null == businessId
          ? _value.businessId
          : businessId // ignore: cast_nullable_to_non_nullable
              as String,
      transactionReference: null == transactionReference
          ? _value.transactionReference
          : transactionReference // ignore: cast_nullable_to_non_nullable
              as String,
      transactionDate: null == transactionDate
          ? _value.transactionDate
          : transactionDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      grossAmountPaise: null == grossAmountPaise
          ? _value.grossAmountPaise
          : grossAmountPaise // ignore: cast_nullable_to_non_nullable
              as int,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      transactionTime: freezed == transactionTime
          ? _value.transactionTime
          : transactionTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      discountPaise: null == discountPaise
          ? _value.discountPaise
          : discountPaise // ignore: cast_nullable_to_non_nullable
              as int,
      refundPaise: null == refundPaise
          ? _value.refundPaise
          : refundPaise // ignore: cast_nullable_to_non_nullable
              as int,
      paymentMethod: freezed == paymentMethod
          ? _value.paymentMethod
          : paymentMethod // ignore: cast_nullable_to_non_nullable
              as String?,
      sourceImportId: freezed == sourceImportId
          ? _value.sourceImportId
          : sourceImportId // ignore: cast_nullable_to_non_nullable
              as String?,
      items: freezed == items
          ? _value.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<TransactionItemModel>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TransactionModelImplCopyWith<$Res>
    implements $TransactionModelCopyWith<$Res> {
  factory _$$TransactionModelImplCopyWith(_$TransactionModelImpl value,
          $Res Function(_$TransactionModelImpl) then) =
      __$$TransactionModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String businessId,
      String transactionReference,
      DateTime transactionDate,
      int grossAmountPaise,
      DateTime createdAt,
      DateTime updatedAt,
      DateTime? transactionTime,
      int discountPaise,
      int refundPaise,
      String? paymentMethod,
      String? sourceImportId,
      List<TransactionItemModel>? items});
}

/// @nodoc
class __$$TransactionModelImplCopyWithImpl<$Res>
    extends _$TransactionModelCopyWithImpl<$Res, _$TransactionModelImpl>
    implements _$$TransactionModelImplCopyWith<$Res> {
  __$$TransactionModelImplCopyWithImpl(_$TransactionModelImpl _value,
      $Res Function(_$TransactionModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of TransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? transactionReference = null,
    Object? transactionDate = null,
    Object? grossAmountPaise = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? transactionTime = freezed,
    Object? discountPaise = null,
    Object? refundPaise = null,
    Object? paymentMethod = freezed,
    Object? sourceImportId = freezed,
    Object? items = freezed,
  }) {
    return _then(_$TransactionModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      businessId: null == businessId
          ? _value.businessId
          : businessId // ignore: cast_nullable_to_non_nullable
              as String,
      transactionReference: null == transactionReference
          ? _value.transactionReference
          : transactionReference // ignore: cast_nullable_to_non_nullable
              as String,
      transactionDate: null == transactionDate
          ? _value.transactionDate
          : transactionDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      grossAmountPaise: null == grossAmountPaise
          ? _value.grossAmountPaise
          : grossAmountPaise // ignore: cast_nullable_to_non_nullable
              as int,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      transactionTime: freezed == transactionTime
          ? _value.transactionTime
          : transactionTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      discountPaise: null == discountPaise
          ? _value.discountPaise
          : discountPaise // ignore: cast_nullable_to_non_nullable
              as int,
      refundPaise: null == refundPaise
          ? _value.refundPaise
          : refundPaise // ignore: cast_nullable_to_non_nullable
              as int,
      paymentMethod: freezed == paymentMethod
          ? _value.paymentMethod
          : paymentMethod // ignore: cast_nullable_to_non_nullable
              as String?,
      sourceImportId: freezed == sourceImportId
          ? _value.sourceImportId
          : sourceImportId // ignore: cast_nullable_to_non_nullable
              as String?,
      items: freezed == items
          ? _value._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<TransactionItemModel>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TransactionModelImpl implements _TransactionModel {
  const _$TransactionModelImpl(
      {required this.id,
      required this.businessId,
      required this.transactionReference,
      required this.transactionDate,
      required this.grossAmountPaise,
      required this.createdAt,
      required this.updatedAt,
      this.transactionTime,
      this.discountPaise = 0,
      this.refundPaise = 0,
      this.paymentMethod,
      this.sourceImportId,
      final List<TransactionItemModel>? items})
      : _items = items;

  factory _$TransactionModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$TransactionModelImplFromJson(json);

  @override
  final String id;
  @override
  final String businessId;
  @override
  final String transactionReference;
  @override
  final DateTime transactionDate;
  @override
  final int grossAmountPaise;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? transactionTime;
  @override
  @JsonKey()
  final int discountPaise;
  @override
  @JsonKey()
  final int refundPaise;
  @override
  final String? paymentMethod;
  @override
  final String? sourceImportId;
// Computed
  final List<TransactionItemModel>? _items;
// Computed
  @override
  List<TransactionItemModel>? get items {
    final value = _items;
    if (value == null) return null;
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'TransactionModel(id: $id, businessId: $businessId, transactionReference: $transactionReference, transactionDate: $transactionDate, grossAmountPaise: $grossAmountPaise, createdAt: $createdAt, updatedAt: $updatedAt, transactionTime: $transactionTime, discountPaise: $discountPaise, refundPaise: $refundPaise, paymentMethod: $paymentMethod, sourceImportId: $sourceImportId, items: $items)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TransactionModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.businessId, businessId) ||
                other.businessId == businessId) &&
            (identical(other.transactionReference, transactionReference) ||
                other.transactionReference == transactionReference) &&
            (identical(other.transactionDate, transactionDate) ||
                other.transactionDate == transactionDate) &&
            (identical(other.grossAmountPaise, grossAmountPaise) ||
                other.grossAmountPaise == grossAmountPaise) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.transactionTime, transactionTime) ||
                other.transactionTime == transactionTime) &&
            (identical(other.discountPaise, discountPaise) ||
                other.discountPaise == discountPaise) &&
            (identical(other.refundPaise, refundPaise) ||
                other.refundPaise == refundPaise) &&
            (identical(other.paymentMethod, paymentMethod) ||
                other.paymentMethod == paymentMethod) &&
            (identical(other.sourceImportId, sourceImportId) ||
                other.sourceImportId == sourceImportId) &&
            const DeepCollectionEquality().equals(other._items, _items));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      businessId,
      transactionReference,
      transactionDate,
      grossAmountPaise,
      createdAt,
      updatedAt,
      transactionTime,
      discountPaise,
      refundPaise,
      paymentMethod,
      sourceImportId,
      const DeepCollectionEquality().hash(_items));

  /// Create a copy of TransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TransactionModelImplCopyWith<_$TransactionModelImpl> get copyWith =>
      __$$TransactionModelImplCopyWithImpl<_$TransactionModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TransactionModelImplToJson(
      this,
    );
  }
}

abstract class _TransactionModel implements TransactionModel {
  const factory _TransactionModel(
      {required final String id,
      required final String businessId,
      required final String transactionReference,
      required final DateTime transactionDate,
      required final int grossAmountPaise,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final DateTime? transactionTime,
      final int discountPaise,
      final int refundPaise,
      final String? paymentMethod,
      final String? sourceImportId,
      final List<TransactionItemModel>? items}) = _$TransactionModelImpl;

  factory _TransactionModel.fromJson(Map<String, dynamic> json) =
      _$TransactionModelImpl.fromJson;

  @override
  String get id;
  @override
  String get businessId;
  @override
  String get transactionReference;
  @override
  DateTime get transactionDate;
  @override
  int get grossAmountPaise;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  DateTime? get transactionTime;
  @override
  int get discountPaise;
  @override
  int get refundPaise;
  @override
  String? get paymentMethod;
  @override
  String? get sourceImportId; // Computed
  @override
  List<TransactionItemModel>? get items;

  /// Create a copy of TransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TransactionModelImplCopyWith<_$TransactionModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TransactionItemModel _$TransactionItemModelFromJson(Map<String, dynamic> json) {
  return _TransactionItemModel.fromJson(json);
}

/// @nodoc
mixin _$TransactionItemModel {
  String get id => throw _privateConstructorUsedError;
  String get businessId => throw _privateConstructorUsedError;
  String get transactionId => throw _privateConstructorUsedError;
  String get productName => throw _privateConstructorUsedError;
  int get quantity => throw _privateConstructorUsedError;
  int get unitPricePaise => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  String? get productId => throw _privateConstructorUsedError;
  String? get category => throw _privateConstructorUsedError;
  int get discountPaise => throw _privateConstructorUsedError;
  int get lineTotalPaise => throw _privateConstructorUsedError;

  /// Serializes this TransactionItemModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TransactionItemModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TransactionItemModelCopyWith<TransactionItemModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TransactionItemModelCopyWith<$Res> {
  factory $TransactionItemModelCopyWith(TransactionItemModel value,
          $Res Function(TransactionItemModel) then) =
      _$TransactionItemModelCopyWithImpl<$Res, TransactionItemModel>;
  @useResult
  $Res call(
      {String id,
      String businessId,
      String transactionId,
      String productName,
      int quantity,
      int unitPricePaise,
      DateTime createdAt,
      String? productId,
      String? category,
      int discountPaise,
      int lineTotalPaise});
}

/// @nodoc
class _$TransactionItemModelCopyWithImpl<$Res,
        $Val extends TransactionItemModel>
    implements $TransactionItemModelCopyWith<$Res> {
  _$TransactionItemModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TransactionItemModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? transactionId = null,
    Object? productName = null,
    Object? quantity = null,
    Object? unitPricePaise = null,
    Object? createdAt = null,
    Object? productId = freezed,
    Object? category = freezed,
    Object? discountPaise = null,
    Object? lineTotalPaise = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      businessId: null == businessId
          ? _value.businessId
          : businessId // ignore: cast_nullable_to_non_nullable
              as String,
      transactionId: null == transactionId
          ? _value.transactionId
          : transactionId // ignore: cast_nullable_to_non_nullable
              as String,
      productName: null == productName
          ? _value.productName
          : productName // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      unitPricePaise: null == unitPricePaise
          ? _value.unitPricePaise
          : unitPricePaise // ignore: cast_nullable_to_non_nullable
              as int,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      productId: freezed == productId
          ? _value.productId
          : productId // ignore: cast_nullable_to_non_nullable
              as String?,
      category: freezed == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      discountPaise: null == discountPaise
          ? _value.discountPaise
          : discountPaise // ignore: cast_nullable_to_non_nullable
              as int,
      lineTotalPaise: null == lineTotalPaise
          ? _value.lineTotalPaise
          : lineTotalPaise // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TransactionItemModelImplCopyWith<$Res>
    implements $TransactionItemModelCopyWith<$Res> {
  factory _$$TransactionItemModelImplCopyWith(_$TransactionItemModelImpl value,
          $Res Function(_$TransactionItemModelImpl) then) =
      __$$TransactionItemModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String businessId,
      String transactionId,
      String productName,
      int quantity,
      int unitPricePaise,
      DateTime createdAt,
      String? productId,
      String? category,
      int discountPaise,
      int lineTotalPaise});
}

/// @nodoc
class __$$TransactionItemModelImplCopyWithImpl<$Res>
    extends _$TransactionItemModelCopyWithImpl<$Res, _$TransactionItemModelImpl>
    implements _$$TransactionItemModelImplCopyWith<$Res> {
  __$$TransactionItemModelImplCopyWithImpl(_$TransactionItemModelImpl _value,
      $Res Function(_$TransactionItemModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of TransactionItemModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? transactionId = null,
    Object? productName = null,
    Object? quantity = null,
    Object? unitPricePaise = null,
    Object? createdAt = null,
    Object? productId = freezed,
    Object? category = freezed,
    Object? discountPaise = null,
    Object? lineTotalPaise = null,
  }) {
    return _then(_$TransactionItemModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      businessId: null == businessId
          ? _value.businessId
          : businessId // ignore: cast_nullable_to_non_nullable
              as String,
      transactionId: null == transactionId
          ? _value.transactionId
          : transactionId // ignore: cast_nullable_to_non_nullable
              as String,
      productName: null == productName
          ? _value.productName
          : productName // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      unitPricePaise: null == unitPricePaise
          ? _value.unitPricePaise
          : unitPricePaise // ignore: cast_nullable_to_non_nullable
              as int,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      productId: freezed == productId
          ? _value.productId
          : productId // ignore: cast_nullable_to_non_nullable
              as String?,
      category: freezed == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      discountPaise: null == discountPaise
          ? _value.discountPaise
          : discountPaise // ignore: cast_nullable_to_non_nullable
              as int,
      lineTotalPaise: null == lineTotalPaise
          ? _value.lineTotalPaise
          : lineTotalPaise // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TransactionItemModelImpl implements _TransactionItemModel {
  const _$TransactionItemModelImpl(
      {required this.id,
      required this.businessId,
      required this.transactionId,
      required this.productName,
      required this.quantity,
      required this.unitPricePaise,
      required this.createdAt,
      this.productId,
      this.category,
      this.discountPaise = 0,
      this.lineTotalPaise = 0});

  factory _$TransactionItemModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$TransactionItemModelImplFromJson(json);

  @override
  final String id;
  @override
  final String businessId;
  @override
  final String transactionId;
  @override
  final String productName;
  @override
  final int quantity;
  @override
  final int unitPricePaise;
  @override
  final DateTime createdAt;
  @override
  final String? productId;
  @override
  final String? category;
  @override
  @JsonKey()
  final int discountPaise;
  @override
  @JsonKey()
  final int lineTotalPaise;

  @override
  String toString() {
    return 'TransactionItemModel(id: $id, businessId: $businessId, transactionId: $transactionId, productName: $productName, quantity: $quantity, unitPricePaise: $unitPricePaise, createdAt: $createdAt, productId: $productId, category: $category, discountPaise: $discountPaise, lineTotalPaise: $lineTotalPaise)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TransactionItemModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.businessId, businessId) ||
                other.businessId == businessId) &&
            (identical(other.transactionId, transactionId) ||
                other.transactionId == transactionId) &&
            (identical(other.productName, productName) ||
                other.productName == productName) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.unitPricePaise, unitPricePaise) ||
                other.unitPricePaise == unitPricePaise) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.productId, productId) ||
                other.productId == productId) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.discountPaise, discountPaise) ||
                other.discountPaise == discountPaise) &&
            (identical(other.lineTotalPaise, lineTotalPaise) ||
                other.lineTotalPaise == lineTotalPaise));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      businessId,
      transactionId,
      productName,
      quantity,
      unitPricePaise,
      createdAt,
      productId,
      category,
      discountPaise,
      lineTotalPaise);

  /// Create a copy of TransactionItemModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TransactionItemModelImplCopyWith<_$TransactionItemModelImpl>
      get copyWith =>
          __$$TransactionItemModelImplCopyWithImpl<_$TransactionItemModelImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TransactionItemModelImplToJson(
      this,
    );
  }
}

abstract class _TransactionItemModel implements TransactionItemModel {
  const factory _TransactionItemModel(
      {required final String id,
      required final String businessId,
      required final String transactionId,
      required final String productName,
      required final int quantity,
      required final int unitPricePaise,
      required final DateTime createdAt,
      final String? productId,
      final String? category,
      final int discountPaise,
      final int lineTotalPaise}) = _$TransactionItemModelImpl;

  factory _TransactionItemModel.fromJson(Map<String, dynamic> json) =
      _$TransactionItemModelImpl.fromJson;

  @override
  String get id;
  @override
  String get businessId;
  @override
  String get transactionId;
  @override
  String get productName;
  @override
  int get quantity;
  @override
  int get unitPricePaise;
  @override
  DateTime get createdAt;
  @override
  String? get productId;
  @override
  String? get category;
  @override
  int get discountPaise;
  @override
  int get lineTotalPaise;

  /// Create a copy of TransactionItemModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TransactionItemModelImplCopyWith<_$TransactionItemModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
