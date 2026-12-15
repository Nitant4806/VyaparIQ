// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'business_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

BusinessModel _$BusinessModelFromJson(Map<String, dynamic> json) {
  return _BusinessModel.fromJson(json);
}

/// @nodoc
mixin _$BusinessModel {
  String get id => throw _privateConstructorUsedError;
  String get businessName => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  String get ownerId => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  String? get city => throw _privateConstructorUsedError;
  String? get state => throw _privateConstructorUsedError;
  String get country => throw _privateConstructorUsedError;
  String? get logoUrl => throw _privateConstructorUsedError;
  String get currency => throw _privateConstructorUsedError;
  String get timezone => throw _privateConstructorUsedError;
  String get status =>
      throw _privateConstructorUsedError; // Computed fields (auto snake_case from freezed)
  String? get ownerName => throw _privateConstructorUsedError;
  String? get subscriptionPlan => throw _privateConstructorUsedError;
  DateTime? get subscriptionEndDate => throw _privateConstructorUsedError;
  bool? get subscriptionActive => throw _privateConstructorUsedError;
  DateTime? get lastDataUpload => throw _privateConstructorUsedError;
  DateTime? get lastReportDate => throw _privateConstructorUsedError;

  /// Serializes this BusinessModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BusinessModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BusinessModelCopyWith<BusinessModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BusinessModelCopyWith<$Res> {
  factory $BusinessModelCopyWith(
          BusinessModel value, $Res Function(BusinessModel) then) =
      _$BusinessModelCopyWithImpl<$Res, BusinessModel>;
  @useResult
  $Res call(
      {String id,
      String businessName,
      String category,
      String ownerId,
      DateTime createdAt,
      DateTime updatedAt,
      String? address,
      String? city,
      String? state,
      String country,
      String? logoUrl,
      String currency,
      String timezone,
      String status,
      String? ownerName,
      String? subscriptionPlan,
      DateTime? subscriptionEndDate,
      bool? subscriptionActive,
      DateTime? lastDataUpload,
      DateTime? lastReportDate});
}

/// @nodoc
class _$BusinessModelCopyWithImpl<$Res, $Val extends BusinessModel>
    implements $BusinessModelCopyWith<$Res> {
  _$BusinessModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BusinessModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessName = null,
    Object? category = null,
    Object? ownerId = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? address = freezed,
    Object? city = freezed,
    Object? state = freezed,
    Object? country = null,
    Object? logoUrl = freezed,
    Object? currency = null,
    Object? timezone = null,
    Object? status = null,
    Object? ownerName = freezed,
    Object? subscriptionPlan = freezed,
    Object? subscriptionEndDate = freezed,
    Object? subscriptionActive = freezed,
    Object? lastDataUpload = freezed,
    Object? lastReportDate = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      businessName: null == businessName
          ? _value.businessName
          : businessName // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      ownerId: null == ownerId
          ? _value.ownerId
          : ownerId // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      city: freezed == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String?,
      state: freezed == state
          ? _value.state
          : state // ignore: cast_nullable_to_non_nullable
              as String?,
      country: null == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String,
      logoUrl: freezed == logoUrl
          ? _value.logoUrl
          : logoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      currency: null == currency
          ? _value.currency
          : currency // ignore: cast_nullable_to_non_nullable
              as String,
      timezone: null == timezone
          ? _value.timezone
          : timezone // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      ownerName: freezed == ownerName
          ? _value.ownerName
          : ownerName // ignore: cast_nullable_to_non_nullable
              as String?,
      subscriptionPlan: freezed == subscriptionPlan
          ? _value.subscriptionPlan
          : subscriptionPlan // ignore: cast_nullable_to_non_nullable
              as String?,
      subscriptionEndDate: freezed == subscriptionEndDate
          ? _value.subscriptionEndDate
          : subscriptionEndDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      subscriptionActive: freezed == subscriptionActive
          ? _value.subscriptionActive
          : subscriptionActive // ignore: cast_nullable_to_non_nullable
              as bool?,
      lastDataUpload: freezed == lastDataUpload
          ? _value.lastDataUpload
          : lastDataUpload // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastReportDate: freezed == lastReportDate
          ? _value.lastReportDate
          : lastReportDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BusinessModelImplCopyWith<$Res>
    implements $BusinessModelCopyWith<$Res> {
  factory _$$BusinessModelImplCopyWith(
          _$BusinessModelImpl value, $Res Function(_$BusinessModelImpl) then) =
      __$$BusinessModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String businessName,
      String category,
      String ownerId,
      DateTime createdAt,
      DateTime updatedAt,
      String? address,
      String? city,
      String? state,
      String country,
      String? logoUrl,
      String currency,
      String timezone,
      String status,
      String? ownerName,
      String? subscriptionPlan,
      DateTime? subscriptionEndDate,
      bool? subscriptionActive,
      DateTime? lastDataUpload,
      DateTime? lastReportDate});
}

/// @nodoc
class __$$BusinessModelImplCopyWithImpl<$Res>
    extends _$BusinessModelCopyWithImpl<$Res, _$BusinessModelImpl>
    implements _$$BusinessModelImplCopyWith<$Res> {
  __$$BusinessModelImplCopyWithImpl(
      _$BusinessModelImpl _value, $Res Function(_$BusinessModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of BusinessModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessName = null,
    Object? category = null,
    Object? ownerId = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? address = freezed,
    Object? city = freezed,
    Object? state = freezed,
    Object? country = null,
    Object? logoUrl = freezed,
    Object? currency = null,
    Object? timezone = null,
    Object? status = null,
    Object? ownerName = freezed,
    Object? subscriptionPlan = freezed,
    Object? subscriptionEndDate = freezed,
    Object? subscriptionActive = freezed,
    Object? lastDataUpload = freezed,
    Object? lastReportDate = freezed,
  }) {
    return _then(_$BusinessModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      businessName: null == businessName
          ? _value.businessName
          : businessName // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      ownerId: null == ownerId
          ? _value.ownerId
          : ownerId // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      city: freezed == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String?,
      state: freezed == state
          ? _value.state
          : state // ignore: cast_nullable_to_non_nullable
              as String?,
      country: null == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String,
      logoUrl: freezed == logoUrl
          ? _value.logoUrl
          : logoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      currency: null == currency
          ? _value.currency
          : currency // ignore: cast_nullable_to_non_nullable
              as String,
      timezone: null == timezone
          ? _value.timezone
          : timezone // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      ownerName: freezed == ownerName
          ? _value.ownerName
          : ownerName // ignore: cast_nullable_to_non_nullable
              as String?,
      subscriptionPlan: freezed == subscriptionPlan
          ? _value.subscriptionPlan
          : subscriptionPlan // ignore: cast_nullable_to_non_nullable
              as String?,
      subscriptionEndDate: freezed == subscriptionEndDate
          ? _value.subscriptionEndDate
          : subscriptionEndDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      subscriptionActive: freezed == subscriptionActive
          ? _value.subscriptionActive
          : subscriptionActive // ignore: cast_nullable_to_non_nullable
              as bool?,
      lastDataUpload: freezed == lastDataUpload
          ? _value.lastDataUpload
          : lastDataUpload // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastReportDate: freezed == lastReportDate
          ? _value.lastReportDate
          : lastReportDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$BusinessModelImpl implements _BusinessModel {
  const _$BusinessModelImpl(
      {required this.id,
      required this.businessName,
      required this.category,
      required this.ownerId,
      required this.createdAt,
      required this.updatedAt,
      this.address,
      this.city,
      this.state,
      this.country = 'India',
      this.logoUrl,
      this.currency = AppConstants.defaultCurrency,
      this.timezone = AppConstants.defaultTimezone,
      this.status = 'active',
      this.ownerName,
      this.subscriptionPlan,
      this.subscriptionEndDate,
      this.subscriptionActive,
      this.lastDataUpload,
      this.lastReportDate});

  factory _$BusinessModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$BusinessModelImplFromJson(json);

  @override
  final String id;
  @override
  final String businessName;
  @override
  final String category;
  @override
  final String ownerId;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final String? address;
  @override
  final String? city;
  @override
  final String? state;
  @override
  @JsonKey()
  final String country;
  @override
  final String? logoUrl;
  @override
  @JsonKey()
  final String currency;
  @override
  @JsonKey()
  final String timezone;
  @override
  @JsonKey()
  final String status;
// Computed fields (auto snake_case from freezed)
  @override
  final String? ownerName;
  @override
  final String? subscriptionPlan;
  @override
  final DateTime? subscriptionEndDate;
  @override
  final bool? subscriptionActive;
  @override
  final DateTime? lastDataUpload;
  @override
  final DateTime? lastReportDate;

  @override
  String toString() {
    return 'BusinessModel(id: $id, businessName: $businessName, category: $category, ownerId: $ownerId, createdAt: $createdAt, updatedAt: $updatedAt, address: $address, city: $city, state: $state, country: $country, logoUrl: $logoUrl, currency: $currency, timezone: $timezone, status: $status, ownerName: $ownerName, subscriptionPlan: $subscriptionPlan, subscriptionEndDate: $subscriptionEndDate, subscriptionActive: $subscriptionActive, lastDataUpload: $lastDataUpload, lastReportDate: $lastReportDate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BusinessModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.businessName, businessName) ||
                other.businessName == businessName) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.ownerId, ownerId) || other.ownerId == ownerId) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.state, state) || other.state == state) &&
            (identical(other.country, country) || other.country == country) &&
            (identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl) &&
            (identical(other.currency, currency) ||
                other.currency == currency) &&
            (identical(other.timezone, timezone) ||
                other.timezone == timezone) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.ownerName, ownerName) ||
                other.ownerName == ownerName) &&
            (identical(other.subscriptionPlan, subscriptionPlan) ||
                other.subscriptionPlan == subscriptionPlan) &&
            (identical(other.subscriptionEndDate, subscriptionEndDate) ||
                other.subscriptionEndDate == subscriptionEndDate) &&
            (identical(other.subscriptionActive, subscriptionActive) ||
                other.subscriptionActive == subscriptionActive) &&
            (identical(other.lastDataUpload, lastDataUpload) ||
                other.lastDataUpload == lastDataUpload) &&
            (identical(other.lastReportDate, lastReportDate) ||
                other.lastReportDate == lastReportDate));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        businessName,
        category,
        ownerId,
        createdAt,
        updatedAt,
        address,
        city,
        state,
        country,
        logoUrl,
        currency,
        timezone,
        status,
        ownerName,
        subscriptionPlan,
        subscriptionEndDate,
        subscriptionActive,
        lastDataUpload,
        lastReportDate
      ]);

  /// Create a copy of BusinessModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BusinessModelImplCopyWith<_$BusinessModelImpl> get copyWith =>
      __$$BusinessModelImplCopyWithImpl<_$BusinessModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BusinessModelImplToJson(
      this,
    );
  }
}

abstract class _BusinessModel implements BusinessModel {
  const factory _BusinessModel(
      {required final String id,
      required final String businessName,
      required final String category,
      required final String ownerId,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final String? address,
      final String? city,
      final String? state,
      final String country,
      final String? logoUrl,
      final String currency,
      final String timezone,
      final String status,
      final String? ownerName,
      final String? subscriptionPlan,
      final DateTime? subscriptionEndDate,
      final bool? subscriptionActive,
      final DateTime? lastDataUpload,
      final DateTime? lastReportDate}) = _$BusinessModelImpl;

  factory _BusinessModel.fromJson(Map<String, dynamic> json) =
      _$BusinessModelImpl.fromJson;

  @override
  String get id;
  @override
  String get businessName;
  @override
  String get category;
  @override
  String get ownerId;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  String? get address;
  @override
  String? get city;
  @override
  String? get state;
  @override
  String get country;
  @override
  String? get logoUrl;
  @override
  String get currency;
  @override
  String get timezone;
  @override
  String get status; // Computed fields (auto snake_case from freezed)
  @override
  String? get ownerName;
  @override
  String? get subscriptionPlan;
  @override
  DateTime? get subscriptionEndDate;
  @override
  bool? get subscriptionActive;
  @override
  DateTime? get lastDataUpload;
  @override
  DateTime? get lastReportDate;

  /// Create a copy of BusinessModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BusinessModelImplCopyWith<_$BusinessModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
