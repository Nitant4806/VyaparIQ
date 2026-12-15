// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'analytics_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DailySummaryModel _$DailySummaryModelFromJson(Map<String, dynamic> json) {
  return _DailySummaryModel.fromJson(json);
}

/// @nodoc
mixin _$DailySummaryModel {
  String get id => throw _privateConstructorUsedError;
  String get businessId => throw _privateConstructorUsedError;
  DateTime get summaryDate => throw _privateConstructorUsedError;
  int get totalSalesPaise => throw _privateConstructorUsedError;
  int get totalOrders => throw _privateConstructorUsedError;
  int get netSalesPaise => throw _privateConstructorUsedError;
  DateTime get calculatedAt => throw _privateConstructorUsedError;
  int get totalDiscountsPaise => throw _privateConstructorUsedError;
  int get totalRefundsPaise => throw _privateConstructorUsedError;
  int? get totalCustomers => throw _privateConstructorUsedError;
  String get dataCompleteness => throw _privateConstructorUsedError;

  /// Serializes this DailySummaryModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DailySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DailySummaryModelCopyWith<DailySummaryModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DailySummaryModelCopyWith<$Res> {
  factory $DailySummaryModelCopyWith(
          DailySummaryModel value, $Res Function(DailySummaryModel) then) =
      _$DailySummaryModelCopyWithImpl<$Res, DailySummaryModel>;
  @useResult
  $Res call(
      {String id,
      String businessId,
      DateTime summaryDate,
      int totalSalesPaise,
      int totalOrders,
      int netSalesPaise,
      DateTime calculatedAt,
      int totalDiscountsPaise,
      int totalRefundsPaise,
      int? totalCustomers,
      String dataCompleteness});
}

/// @nodoc
class _$DailySummaryModelCopyWithImpl<$Res, $Val extends DailySummaryModel>
    implements $DailySummaryModelCopyWith<$Res> {
  _$DailySummaryModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DailySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? summaryDate = null,
    Object? totalSalesPaise = null,
    Object? totalOrders = null,
    Object? netSalesPaise = null,
    Object? calculatedAt = null,
    Object? totalDiscountsPaise = null,
    Object? totalRefundsPaise = null,
    Object? totalCustomers = freezed,
    Object? dataCompleteness = null,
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
      summaryDate: null == summaryDate
          ? _value.summaryDate
          : summaryDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      totalSalesPaise: null == totalSalesPaise
          ? _value.totalSalesPaise
          : totalSalesPaise // ignore: cast_nullable_to_non_nullable
              as int,
      totalOrders: null == totalOrders
          ? _value.totalOrders
          : totalOrders // ignore: cast_nullable_to_non_nullable
              as int,
      netSalesPaise: null == netSalesPaise
          ? _value.netSalesPaise
          : netSalesPaise // ignore: cast_nullable_to_non_nullable
              as int,
      calculatedAt: null == calculatedAt
          ? _value.calculatedAt
          : calculatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      totalDiscountsPaise: null == totalDiscountsPaise
          ? _value.totalDiscountsPaise
          : totalDiscountsPaise // ignore: cast_nullable_to_non_nullable
              as int,
      totalRefundsPaise: null == totalRefundsPaise
          ? _value.totalRefundsPaise
          : totalRefundsPaise // ignore: cast_nullable_to_non_nullable
              as int,
      totalCustomers: freezed == totalCustomers
          ? _value.totalCustomers
          : totalCustomers // ignore: cast_nullable_to_non_nullable
              as int?,
      dataCompleteness: null == dataCompleteness
          ? _value.dataCompleteness
          : dataCompleteness // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DailySummaryModelImplCopyWith<$Res>
    implements $DailySummaryModelCopyWith<$Res> {
  factory _$$DailySummaryModelImplCopyWith(_$DailySummaryModelImpl value,
          $Res Function(_$DailySummaryModelImpl) then) =
      __$$DailySummaryModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String businessId,
      DateTime summaryDate,
      int totalSalesPaise,
      int totalOrders,
      int netSalesPaise,
      DateTime calculatedAt,
      int totalDiscountsPaise,
      int totalRefundsPaise,
      int? totalCustomers,
      String dataCompleteness});
}

/// @nodoc
class __$$DailySummaryModelImplCopyWithImpl<$Res>
    extends _$DailySummaryModelCopyWithImpl<$Res, _$DailySummaryModelImpl>
    implements _$$DailySummaryModelImplCopyWith<$Res> {
  __$$DailySummaryModelImplCopyWithImpl(_$DailySummaryModelImpl _value,
      $Res Function(_$DailySummaryModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of DailySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? summaryDate = null,
    Object? totalSalesPaise = null,
    Object? totalOrders = null,
    Object? netSalesPaise = null,
    Object? calculatedAt = null,
    Object? totalDiscountsPaise = null,
    Object? totalRefundsPaise = null,
    Object? totalCustomers = freezed,
    Object? dataCompleteness = null,
  }) {
    return _then(_$DailySummaryModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      businessId: null == businessId
          ? _value.businessId
          : businessId // ignore: cast_nullable_to_non_nullable
              as String,
      summaryDate: null == summaryDate
          ? _value.summaryDate
          : summaryDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      totalSalesPaise: null == totalSalesPaise
          ? _value.totalSalesPaise
          : totalSalesPaise // ignore: cast_nullable_to_non_nullable
              as int,
      totalOrders: null == totalOrders
          ? _value.totalOrders
          : totalOrders // ignore: cast_nullable_to_non_nullable
              as int,
      netSalesPaise: null == netSalesPaise
          ? _value.netSalesPaise
          : netSalesPaise // ignore: cast_nullable_to_non_nullable
              as int,
      calculatedAt: null == calculatedAt
          ? _value.calculatedAt
          : calculatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      totalDiscountsPaise: null == totalDiscountsPaise
          ? _value.totalDiscountsPaise
          : totalDiscountsPaise // ignore: cast_nullable_to_non_nullable
              as int,
      totalRefundsPaise: null == totalRefundsPaise
          ? _value.totalRefundsPaise
          : totalRefundsPaise // ignore: cast_nullable_to_non_nullable
              as int,
      totalCustomers: freezed == totalCustomers
          ? _value.totalCustomers
          : totalCustomers // ignore: cast_nullable_to_non_nullable
              as int?,
      dataCompleteness: null == dataCompleteness
          ? _value.dataCompleteness
          : dataCompleteness // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DailySummaryModelImpl implements _DailySummaryModel {
  const _$DailySummaryModelImpl(
      {required this.id,
      required this.businessId,
      required this.summaryDate,
      required this.totalSalesPaise,
      required this.totalOrders,
      required this.netSalesPaise,
      required this.calculatedAt,
      this.totalDiscountsPaise = 0,
      this.totalRefundsPaise = 0,
      this.totalCustomers,
      this.dataCompleteness = 'complete'});

  factory _$DailySummaryModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$DailySummaryModelImplFromJson(json);

  @override
  final String id;
  @override
  final String businessId;
  @override
  final DateTime summaryDate;
  @override
  final int totalSalesPaise;
  @override
  final int totalOrders;
  @override
  final int netSalesPaise;
  @override
  final DateTime calculatedAt;
  @override
  @JsonKey()
  final int totalDiscountsPaise;
  @override
  @JsonKey()
  final int totalRefundsPaise;
  @override
  final int? totalCustomers;
  @override
  @JsonKey()
  final String dataCompleteness;

  @override
  String toString() {
    return 'DailySummaryModel(id: $id, businessId: $businessId, summaryDate: $summaryDate, totalSalesPaise: $totalSalesPaise, totalOrders: $totalOrders, netSalesPaise: $netSalesPaise, calculatedAt: $calculatedAt, totalDiscountsPaise: $totalDiscountsPaise, totalRefundsPaise: $totalRefundsPaise, totalCustomers: $totalCustomers, dataCompleteness: $dataCompleteness)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DailySummaryModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.businessId, businessId) ||
                other.businessId == businessId) &&
            (identical(other.summaryDate, summaryDate) ||
                other.summaryDate == summaryDate) &&
            (identical(other.totalSalesPaise, totalSalesPaise) ||
                other.totalSalesPaise == totalSalesPaise) &&
            (identical(other.totalOrders, totalOrders) ||
                other.totalOrders == totalOrders) &&
            (identical(other.netSalesPaise, netSalesPaise) ||
                other.netSalesPaise == netSalesPaise) &&
            (identical(other.calculatedAt, calculatedAt) ||
                other.calculatedAt == calculatedAt) &&
            (identical(other.totalDiscountsPaise, totalDiscountsPaise) ||
                other.totalDiscountsPaise == totalDiscountsPaise) &&
            (identical(other.totalRefundsPaise, totalRefundsPaise) ||
                other.totalRefundsPaise == totalRefundsPaise) &&
            (identical(other.totalCustomers, totalCustomers) ||
                other.totalCustomers == totalCustomers) &&
            (identical(other.dataCompleteness, dataCompleteness) ||
                other.dataCompleteness == dataCompleteness));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      businessId,
      summaryDate,
      totalSalesPaise,
      totalOrders,
      netSalesPaise,
      calculatedAt,
      totalDiscountsPaise,
      totalRefundsPaise,
      totalCustomers,
      dataCompleteness);

  /// Create a copy of DailySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DailySummaryModelImplCopyWith<_$DailySummaryModelImpl> get copyWith =>
      __$$DailySummaryModelImplCopyWithImpl<_$DailySummaryModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DailySummaryModelImplToJson(
      this,
    );
  }
}

abstract class _DailySummaryModel implements DailySummaryModel {
  const factory _DailySummaryModel(
      {required final String id,
      required final String businessId,
      required final DateTime summaryDate,
      required final int totalSalesPaise,
      required final int totalOrders,
      required final int netSalesPaise,
      required final DateTime calculatedAt,
      final int totalDiscountsPaise,
      final int totalRefundsPaise,
      final int? totalCustomers,
      final String dataCompleteness}) = _$DailySummaryModelImpl;

  factory _DailySummaryModel.fromJson(Map<String, dynamic> json) =
      _$DailySummaryModelImpl.fromJson;

  @override
  String get id;
  @override
  String get businessId;
  @override
  DateTime get summaryDate;
  @override
  int get totalSalesPaise;
  @override
  int get totalOrders;
  @override
  int get netSalesPaise;
  @override
  DateTime get calculatedAt;
  @override
  int get totalDiscountsPaise;
  @override
  int get totalRefundsPaise;
  @override
  int? get totalCustomers;
  @override
  String get dataCompleteness;

  /// Create a copy of DailySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DailySummaryModelImplCopyWith<_$DailySummaryModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SalesAnalyticsModel _$SalesAnalyticsModelFromJson(Map<String, dynamic> json) {
  return _SalesAnalyticsModel.fromJson(json);
}

/// @nodoc
mixin _$SalesAnalyticsModel {
  int get grossSalesPaise => throw _privateConstructorUsedError;
  int get netSalesPaise => throw _privateConstructorUsedError;
  int get totalOrders => throw _privateConstructorUsedError;
  int get averageOrderValuePaise => throw _privateConstructorUsedError;
  int get dailySalesAveragePaise => throw _privateConstructorUsedError;
  int get weeklyRevenuePaise => throw _privateConstructorUsedError;
  int get monthlyRevenuePaise => throw _privateConstructorUsedError;
  double get revenueGrowthPercent => throw _privateConstructorUsedError;
  int get totalDiscountsPaise => throw _privateConstructorUsedError;
  int get totalRefundsPaise => throw _privateConstructorUsedError;
  Map<String, int> get paymentMethodBreakdown =>
      throw _privateConstructorUsedError;
  Map<String, int> get dailyTrend => throw _privateConstructorUsedError;
  Map<String, int> get weekdayComparison => throw _privateConstructorUsedError;

  /// Serializes this SalesAnalyticsModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SalesAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SalesAnalyticsModelCopyWith<SalesAnalyticsModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SalesAnalyticsModelCopyWith<$Res> {
  factory $SalesAnalyticsModelCopyWith(
          SalesAnalyticsModel value, $Res Function(SalesAnalyticsModel) then) =
      _$SalesAnalyticsModelCopyWithImpl<$Res, SalesAnalyticsModel>;
  @useResult
  $Res call(
      {int grossSalesPaise,
      int netSalesPaise,
      int totalOrders,
      int averageOrderValuePaise,
      int dailySalesAveragePaise,
      int weeklyRevenuePaise,
      int monthlyRevenuePaise,
      double revenueGrowthPercent,
      int totalDiscountsPaise,
      int totalRefundsPaise,
      Map<String, int> paymentMethodBreakdown,
      Map<String, int> dailyTrend,
      Map<String, int> weekdayComparison});
}

/// @nodoc
class _$SalesAnalyticsModelCopyWithImpl<$Res, $Val extends SalesAnalyticsModel>
    implements $SalesAnalyticsModelCopyWith<$Res> {
  _$SalesAnalyticsModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SalesAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? grossSalesPaise = null,
    Object? netSalesPaise = null,
    Object? totalOrders = null,
    Object? averageOrderValuePaise = null,
    Object? dailySalesAveragePaise = null,
    Object? weeklyRevenuePaise = null,
    Object? monthlyRevenuePaise = null,
    Object? revenueGrowthPercent = null,
    Object? totalDiscountsPaise = null,
    Object? totalRefundsPaise = null,
    Object? paymentMethodBreakdown = null,
    Object? dailyTrend = null,
    Object? weekdayComparison = null,
  }) {
    return _then(_value.copyWith(
      grossSalesPaise: null == grossSalesPaise
          ? _value.grossSalesPaise
          : grossSalesPaise // ignore: cast_nullable_to_non_nullable
              as int,
      netSalesPaise: null == netSalesPaise
          ? _value.netSalesPaise
          : netSalesPaise // ignore: cast_nullable_to_non_nullable
              as int,
      totalOrders: null == totalOrders
          ? _value.totalOrders
          : totalOrders // ignore: cast_nullable_to_non_nullable
              as int,
      averageOrderValuePaise: null == averageOrderValuePaise
          ? _value.averageOrderValuePaise
          : averageOrderValuePaise // ignore: cast_nullable_to_non_nullable
              as int,
      dailySalesAveragePaise: null == dailySalesAveragePaise
          ? _value.dailySalesAveragePaise
          : dailySalesAveragePaise // ignore: cast_nullable_to_non_nullable
              as int,
      weeklyRevenuePaise: null == weeklyRevenuePaise
          ? _value.weeklyRevenuePaise
          : weeklyRevenuePaise // ignore: cast_nullable_to_non_nullable
              as int,
      monthlyRevenuePaise: null == monthlyRevenuePaise
          ? _value.monthlyRevenuePaise
          : monthlyRevenuePaise // ignore: cast_nullable_to_non_nullable
              as int,
      revenueGrowthPercent: null == revenueGrowthPercent
          ? _value.revenueGrowthPercent
          : revenueGrowthPercent // ignore: cast_nullable_to_non_nullable
              as double,
      totalDiscountsPaise: null == totalDiscountsPaise
          ? _value.totalDiscountsPaise
          : totalDiscountsPaise // ignore: cast_nullable_to_non_nullable
              as int,
      totalRefundsPaise: null == totalRefundsPaise
          ? _value.totalRefundsPaise
          : totalRefundsPaise // ignore: cast_nullable_to_non_nullable
              as int,
      paymentMethodBreakdown: null == paymentMethodBreakdown
          ? _value.paymentMethodBreakdown
          : paymentMethodBreakdown // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      dailyTrend: null == dailyTrend
          ? _value.dailyTrend
          : dailyTrend // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      weekdayComparison: null == weekdayComparison
          ? _value.weekdayComparison
          : weekdayComparison // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SalesAnalyticsModelImplCopyWith<$Res>
    implements $SalesAnalyticsModelCopyWith<$Res> {
  factory _$$SalesAnalyticsModelImplCopyWith(_$SalesAnalyticsModelImpl value,
          $Res Function(_$SalesAnalyticsModelImpl) then) =
      __$$SalesAnalyticsModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int grossSalesPaise,
      int netSalesPaise,
      int totalOrders,
      int averageOrderValuePaise,
      int dailySalesAveragePaise,
      int weeklyRevenuePaise,
      int monthlyRevenuePaise,
      double revenueGrowthPercent,
      int totalDiscountsPaise,
      int totalRefundsPaise,
      Map<String, int> paymentMethodBreakdown,
      Map<String, int> dailyTrend,
      Map<String, int> weekdayComparison});
}

/// @nodoc
class __$$SalesAnalyticsModelImplCopyWithImpl<$Res>
    extends _$SalesAnalyticsModelCopyWithImpl<$Res, _$SalesAnalyticsModelImpl>
    implements _$$SalesAnalyticsModelImplCopyWith<$Res> {
  __$$SalesAnalyticsModelImplCopyWithImpl(_$SalesAnalyticsModelImpl _value,
      $Res Function(_$SalesAnalyticsModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of SalesAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? grossSalesPaise = null,
    Object? netSalesPaise = null,
    Object? totalOrders = null,
    Object? averageOrderValuePaise = null,
    Object? dailySalesAveragePaise = null,
    Object? weeklyRevenuePaise = null,
    Object? monthlyRevenuePaise = null,
    Object? revenueGrowthPercent = null,
    Object? totalDiscountsPaise = null,
    Object? totalRefundsPaise = null,
    Object? paymentMethodBreakdown = null,
    Object? dailyTrend = null,
    Object? weekdayComparison = null,
  }) {
    return _then(_$SalesAnalyticsModelImpl(
      grossSalesPaise: null == grossSalesPaise
          ? _value.grossSalesPaise
          : grossSalesPaise // ignore: cast_nullable_to_non_nullable
              as int,
      netSalesPaise: null == netSalesPaise
          ? _value.netSalesPaise
          : netSalesPaise // ignore: cast_nullable_to_non_nullable
              as int,
      totalOrders: null == totalOrders
          ? _value.totalOrders
          : totalOrders // ignore: cast_nullable_to_non_nullable
              as int,
      averageOrderValuePaise: null == averageOrderValuePaise
          ? _value.averageOrderValuePaise
          : averageOrderValuePaise // ignore: cast_nullable_to_non_nullable
              as int,
      dailySalesAveragePaise: null == dailySalesAveragePaise
          ? _value.dailySalesAveragePaise
          : dailySalesAveragePaise // ignore: cast_nullable_to_non_nullable
              as int,
      weeklyRevenuePaise: null == weeklyRevenuePaise
          ? _value.weeklyRevenuePaise
          : weeklyRevenuePaise // ignore: cast_nullable_to_non_nullable
              as int,
      monthlyRevenuePaise: null == monthlyRevenuePaise
          ? _value.monthlyRevenuePaise
          : monthlyRevenuePaise // ignore: cast_nullable_to_non_nullable
              as int,
      revenueGrowthPercent: null == revenueGrowthPercent
          ? _value.revenueGrowthPercent
          : revenueGrowthPercent // ignore: cast_nullable_to_non_nullable
              as double,
      totalDiscountsPaise: null == totalDiscountsPaise
          ? _value.totalDiscountsPaise
          : totalDiscountsPaise // ignore: cast_nullable_to_non_nullable
              as int,
      totalRefundsPaise: null == totalRefundsPaise
          ? _value.totalRefundsPaise
          : totalRefundsPaise // ignore: cast_nullable_to_non_nullable
              as int,
      paymentMethodBreakdown: null == paymentMethodBreakdown
          ? _value._paymentMethodBreakdown
          : paymentMethodBreakdown // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      dailyTrend: null == dailyTrend
          ? _value._dailyTrend
          : dailyTrend // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      weekdayComparison: null == weekdayComparison
          ? _value._weekdayComparison
          : weekdayComparison // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SalesAnalyticsModelImpl implements _SalesAnalyticsModel {
  const _$SalesAnalyticsModelImpl(
      {required this.grossSalesPaise,
      required this.netSalesPaise,
      required this.totalOrders,
      required this.averageOrderValuePaise,
      required this.dailySalesAveragePaise,
      required this.weeklyRevenuePaise,
      required this.monthlyRevenuePaise,
      required this.revenueGrowthPercent,
      required this.totalDiscountsPaise,
      required this.totalRefundsPaise,
      required final Map<String, int> paymentMethodBreakdown,
      required final Map<String, int> dailyTrend,
      required final Map<String, int> weekdayComparison})
      : _paymentMethodBreakdown = paymentMethodBreakdown,
        _dailyTrend = dailyTrend,
        _weekdayComparison = weekdayComparison;

  factory _$SalesAnalyticsModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$SalesAnalyticsModelImplFromJson(json);

  @override
  final int grossSalesPaise;
  @override
  final int netSalesPaise;
  @override
  final int totalOrders;
  @override
  final int averageOrderValuePaise;
  @override
  final int dailySalesAveragePaise;
  @override
  final int weeklyRevenuePaise;
  @override
  final int monthlyRevenuePaise;
  @override
  final double revenueGrowthPercent;
  @override
  final int totalDiscountsPaise;
  @override
  final int totalRefundsPaise;
  final Map<String, int> _paymentMethodBreakdown;
  @override
  Map<String, int> get paymentMethodBreakdown {
    if (_paymentMethodBreakdown is EqualUnmodifiableMapView)
      return _paymentMethodBreakdown;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_paymentMethodBreakdown);
  }

  final Map<String, int> _dailyTrend;
  @override
  Map<String, int> get dailyTrend {
    if (_dailyTrend is EqualUnmodifiableMapView) return _dailyTrend;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_dailyTrend);
  }

  final Map<String, int> _weekdayComparison;
  @override
  Map<String, int> get weekdayComparison {
    if (_weekdayComparison is EqualUnmodifiableMapView)
      return _weekdayComparison;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_weekdayComparison);
  }

  @override
  String toString() {
    return 'SalesAnalyticsModel(grossSalesPaise: $grossSalesPaise, netSalesPaise: $netSalesPaise, totalOrders: $totalOrders, averageOrderValuePaise: $averageOrderValuePaise, dailySalesAveragePaise: $dailySalesAveragePaise, weeklyRevenuePaise: $weeklyRevenuePaise, monthlyRevenuePaise: $monthlyRevenuePaise, revenueGrowthPercent: $revenueGrowthPercent, totalDiscountsPaise: $totalDiscountsPaise, totalRefundsPaise: $totalRefundsPaise, paymentMethodBreakdown: $paymentMethodBreakdown, dailyTrend: $dailyTrend, weekdayComparison: $weekdayComparison)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SalesAnalyticsModelImpl &&
            (identical(other.grossSalesPaise, grossSalesPaise) ||
                other.grossSalesPaise == grossSalesPaise) &&
            (identical(other.netSalesPaise, netSalesPaise) ||
                other.netSalesPaise == netSalesPaise) &&
            (identical(other.totalOrders, totalOrders) ||
                other.totalOrders == totalOrders) &&
            (identical(other.averageOrderValuePaise, averageOrderValuePaise) ||
                other.averageOrderValuePaise == averageOrderValuePaise) &&
            (identical(other.dailySalesAveragePaise, dailySalesAveragePaise) ||
                other.dailySalesAveragePaise == dailySalesAveragePaise) &&
            (identical(other.weeklyRevenuePaise, weeklyRevenuePaise) ||
                other.weeklyRevenuePaise == weeklyRevenuePaise) &&
            (identical(other.monthlyRevenuePaise, monthlyRevenuePaise) ||
                other.monthlyRevenuePaise == monthlyRevenuePaise) &&
            (identical(other.revenueGrowthPercent, revenueGrowthPercent) ||
                other.revenueGrowthPercent == revenueGrowthPercent) &&
            (identical(other.totalDiscountsPaise, totalDiscountsPaise) ||
                other.totalDiscountsPaise == totalDiscountsPaise) &&
            (identical(other.totalRefundsPaise, totalRefundsPaise) ||
                other.totalRefundsPaise == totalRefundsPaise) &&
            const DeepCollectionEquality().equals(
                other._paymentMethodBreakdown, _paymentMethodBreakdown) &&
            const DeepCollectionEquality()
                .equals(other._dailyTrend, _dailyTrend) &&
            const DeepCollectionEquality()
                .equals(other._weekdayComparison, _weekdayComparison));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      grossSalesPaise,
      netSalesPaise,
      totalOrders,
      averageOrderValuePaise,
      dailySalesAveragePaise,
      weeklyRevenuePaise,
      monthlyRevenuePaise,
      revenueGrowthPercent,
      totalDiscountsPaise,
      totalRefundsPaise,
      const DeepCollectionEquality().hash(_paymentMethodBreakdown),
      const DeepCollectionEquality().hash(_dailyTrend),
      const DeepCollectionEquality().hash(_weekdayComparison));

  /// Create a copy of SalesAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SalesAnalyticsModelImplCopyWith<_$SalesAnalyticsModelImpl> get copyWith =>
      __$$SalesAnalyticsModelImplCopyWithImpl<_$SalesAnalyticsModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SalesAnalyticsModelImplToJson(
      this,
    );
  }
}

abstract class _SalesAnalyticsModel implements SalesAnalyticsModel {
  const factory _SalesAnalyticsModel(
          {required final int grossSalesPaise,
          required final int netSalesPaise,
          required final int totalOrders,
          required final int averageOrderValuePaise,
          required final int dailySalesAveragePaise,
          required final int weeklyRevenuePaise,
          required final int monthlyRevenuePaise,
          required final double revenueGrowthPercent,
          required final int totalDiscountsPaise,
          required final int totalRefundsPaise,
          required final Map<String, int> paymentMethodBreakdown,
          required final Map<String, int> dailyTrend,
          required final Map<String, int> weekdayComparison}) =
      _$SalesAnalyticsModelImpl;

  factory _SalesAnalyticsModel.fromJson(Map<String, dynamic> json) =
      _$SalesAnalyticsModelImpl.fromJson;

  @override
  int get grossSalesPaise;
  @override
  int get netSalesPaise;
  @override
  int get totalOrders;
  @override
  int get averageOrderValuePaise;
  @override
  int get dailySalesAveragePaise;
  @override
  int get weeklyRevenuePaise;
  @override
  int get monthlyRevenuePaise;
  @override
  double get revenueGrowthPercent;
  @override
  int get totalDiscountsPaise;
  @override
  int get totalRefundsPaise;
  @override
  Map<String, int> get paymentMethodBreakdown;
  @override
  Map<String, int> get dailyTrend;
  @override
  Map<String, int> get weekdayComparison;

  /// Create a copy of SalesAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SalesAnalyticsModelImplCopyWith<_$SalesAnalyticsModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ProductAnalyticsModel _$ProductAnalyticsModelFromJson(
    Map<String, dynamic> json) {
  return _ProductAnalyticsModel.fromJson(json);
}

/// @nodoc
mixin _$ProductAnalyticsModel {
  List<ProductPerformanceModel> get topProducts =>
      throw _privateConstructorUsedError;
  List<ProductPerformanceModel> get bottomProducts =>
      throw _privateConstructorUsedError;
  int get totalProductsSold => throw _privateConstructorUsedError;
  int get totalRevenuePaise => throw _privateConstructorUsedError;
  double get averageSellingPricePaise => throw _privateConstructorUsedError;
  Map<String, int> get categoryBreakdown => throw _privateConstructorUsedError;

  /// Serializes this ProductAnalyticsModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ProductAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProductAnalyticsModelCopyWith<ProductAnalyticsModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProductAnalyticsModelCopyWith<$Res> {
  factory $ProductAnalyticsModelCopyWith(ProductAnalyticsModel value,
          $Res Function(ProductAnalyticsModel) then) =
      _$ProductAnalyticsModelCopyWithImpl<$Res, ProductAnalyticsModel>;
  @useResult
  $Res call(
      {List<ProductPerformanceModel> topProducts,
      List<ProductPerformanceModel> bottomProducts,
      int totalProductsSold,
      int totalRevenuePaise,
      double averageSellingPricePaise,
      Map<String, int> categoryBreakdown});
}

/// @nodoc
class _$ProductAnalyticsModelCopyWithImpl<$Res,
        $Val extends ProductAnalyticsModel>
    implements $ProductAnalyticsModelCopyWith<$Res> {
  _$ProductAnalyticsModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ProductAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? topProducts = null,
    Object? bottomProducts = null,
    Object? totalProductsSold = null,
    Object? totalRevenuePaise = null,
    Object? averageSellingPricePaise = null,
    Object? categoryBreakdown = null,
  }) {
    return _then(_value.copyWith(
      topProducts: null == topProducts
          ? _value.topProducts
          : topProducts // ignore: cast_nullable_to_non_nullable
              as List<ProductPerformanceModel>,
      bottomProducts: null == bottomProducts
          ? _value.bottomProducts
          : bottomProducts // ignore: cast_nullable_to_non_nullable
              as List<ProductPerformanceModel>,
      totalProductsSold: null == totalProductsSold
          ? _value.totalProductsSold
          : totalProductsSold // ignore: cast_nullable_to_non_nullable
              as int,
      totalRevenuePaise: null == totalRevenuePaise
          ? _value.totalRevenuePaise
          : totalRevenuePaise // ignore: cast_nullable_to_non_nullable
              as int,
      averageSellingPricePaise: null == averageSellingPricePaise
          ? _value.averageSellingPricePaise
          : averageSellingPricePaise // ignore: cast_nullable_to_non_nullable
              as double,
      categoryBreakdown: null == categoryBreakdown
          ? _value.categoryBreakdown
          : categoryBreakdown // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ProductAnalyticsModelImplCopyWith<$Res>
    implements $ProductAnalyticsModelCopyWith<$Res> {
  factory _$$ProductAnalyticsModelImplCopyWith(
          _$ProductAnalyticsModelImpl value,
          $Res Function(_$ProductAnalyticsModelImpl) then) =
      __$$ProductAnalyticsModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<ProductPerformanceModel> topProducts,
      List<ProductPerformanceModel> bottomProducts,
      int totalProductsSold,
      int totalRevenuePaise,
      double averageSellingPricePaise,
      Map<String, int> categoryBreakdown});
}

/// @nodoc
class __$$ProductAnalyticsModelImplCopyWithImpl<$Res>
    extends _$ProductAnalyticsModelCopyWithImpl<$Res,
        _$ProductAnalyticsModelImpl>
    implements _$$ProductAnalyticsModelImplCopyWith<$Res> {
  __$$ProductAnalyticsModelImplCopyWithImpl(_$ProductAnalyticsModelImpl _value,
      $Res Function(_$ProductAnalyticsModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ProductAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? topProducts = null,
    Object? bottomProducts = null,
    Object? totalProductsSold = null,
    Object? totalRevenuePaise = null,
    Object? averageSellingPricePaise = null,
    Object? categoryBreakdown = null,
  }) {
    return _then(_$ProductAnalyticsModelImpl(
      topProducts: null == topProducts
          ? _value._topProducts
          : topProducts // ignore: cast_nullable_to_non_nullable
              as List<ProductPerformanceModel>,
      bottomProducts: null == bottomProducts
          ? _value._bottomProducts
          : bottomProducts // ignore: cast_nullable_to_non_nullable
              as List<ProductPerformanceModel>,
      totalProductsSold: null == totalProductsSold
          ? _value.totalProductsSold
          : totalProductsSold // ignore: cast_nullable_to_non_nullable
              as int,
      totalRevenuePaise: null == totalRevenuePaise
          ? _value.totalRevenuePaise
          : totalRevenuePaise // ignore: cast_nullable_to_non_nullable
              as int,
      averageSellingPricePaise: null == averageSellingPricePaise
          ? _value.averageSellingPricePaise
          : averageSellingPricePaise // ignore: cast_nullable_to_non_nullable
              as double,
      categoryBreakdown: null == categoryBreakdown
          ? _value._categoryBreakdown
          : categoryBreakdown // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ProductAnalyticsModelImpl implements _ProductAnalyticsModel {
  const _$ProductAnalyticsModelImpl(
      {required final List<ProductPerformanceModel> topProducts,
      required final List<ProductPerformanceModel> bottomProducts,
      required this.totalProductsSold,
      required this.totalRevenuePaise,
      required this.averageSellingPricePaise,
      required final Map<String, int> categoryBreakdown})
      : _topProducts = topProducts,
        _bottomProducts = bottomProducts,
        _categoryBreakdown = categoryBreakdown;

  factory _$ProductAnalyticsModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProductAnalyticsModelImplFromJson(json);

  final List<ProductPerformanceModel> _topProducts;
  @override
  List<ProductPerformanceModel> get topProducts {
    if (_topProducts is EqualUnmodifiableListView) return _topProducts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_topProducts);
  }

  final List<ProductPerformanceModel> _bottomProducts;
  @override
  List<ProductPerformanceModel> get bottomProducts {
    if (_bottomProducts is EqualUnmodifiableListView) return _bottomProducts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_bottomProducts);
  }

  @override
  final int totalProductsSold;
  @override
  final int totalRevenuePaise;
  @override
  final double averageSellingPricePaise;
  final Map<String, int> _categoryBreakdown;
  @override
  Map<String, int> get categoryBreakdown {
    if (_categoryBreakdown is EqualUnmodifiableMapView)
      return _categoryBreakdown;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_categoryBreakdown);
  }

  @override
  String toString() {
    return 'ProductAnalyticsModel(topProducts: $topProducts, bottomProducts: $bottomProducts, totalProductsSold: $totalProductsSold, totalRevenuePaise: $totalRevenuePaise, averageSellingPricePaise: $averageSellingPricePaise, categoryBreakdown: $categoryBreakdown)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProductAnalyticsModelImpl &&
            const DeepCollectionEquality()
                .equals(other._topProducts, _topProducts) &&
            const DeepCollectionEquality()
                .equals(other._bottomProducts, _bottomProducts) &&
            (identical(other.totalProductsSold, totalProductsSold) ||
                other.totalProductsSold == totalProductsSold) &&
            (identical(other.totalRevenuePaise, totalRevenuePaise) ||
                other.totalRevenuePaise == totalRevenuePaise) &&
            (identical(
                    other.averageSellingPricePaise, averageSellingPricePaise) ||
                other.averageSellingPricePaise == averageSellingPricePaise) &&
            const DeepCollectionEquality()
                .equals(other._categoryBreakdown, _categoryBreakdown));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_topProducts),
      const DeepCollectionEquality().hash(_bottomProducts),
      totalProductsSold,
      totalRevenuePaise,
      averageSellingPricePaise,
      const DeepCollectionEquality().hash(_categoryBreakdown));

  /// Create a copy of ProductAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProductAnalyticsModelImplCopyWith<_$ProductAnalyticsModelImpl>
      get copyWith => __$$ProductAnalyticsModelImplCopyWithImpl<
          _$ProductAnalyticsModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ProductAnalyticsModelImplToJson(
      this,
    );
  }
}

abstract class _ProductAnalyticsModel implements ProductAnalyticsModel {
  const factory _ProductAnalyticsModel(
          {required final List<ProductPerformanceModel> topProducts,
          required final List<ProductPerformanceModel> bottomProducts,
          required final int totalProductsSold,
          required final int totalRevenuePaise,
          required final double averageSellingPricePaise,
          required final Map<String, int> categoryBreakdown}) =
      _$ProductAnalyticsModelImpl;

  factory _ProductAnalyticsModel.fromJson(Map<String, dynamic> json) =
      _$ProductAnalyticsModelImpl.fromJson;

  @override
  List<ProductPerformanceModel> get topProducts;
  @override
  List<ProductPerformanceModel> get bottomProducts;
  @override
  int get totalProductsSold;
  @override
  int get totalRevenuePaise;
  @override
  double get averageSellingPricePaise;
  @override
  Map<String, int> get categoryBreakdown;

  /// Create a copy of ProductAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProductAnalyticsModelImplCopyWith<_$ProductAnalyticsModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}

ProductPerformanceModel _$ProductPerformanceModelFromJson(
    Map<String, dynamic> json) {
  return _ProductPerformanceModel.fromJson(json);
}

/// @nodoc
mixin _$ProductPerformanceModel {
  String get productId => throw _privateConstructorUsedError;
  String get productName => throw _privateConstructorUsedError;
  int get quantitySold => throw _privateConstructorUsedError;
  int get revenuePaise => throw _privateConstructorUsedError;
  int get averagePricePaise => throw _privateConstructorUsedError;
  String? get category => throw _privateConstructorUsedError;
  int? get discountPaise => throw _privateConstructorUsedError;
  int? get unitCostPaise => throw _privateConstructorUsedError;
  int? get contributionMarginPaise => throw _privateConstructorUsedError;
  double? get contributionMarginPercent => throw _privateConstructorUsedError;

  /// Serializes this ProductPerformanceModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ProductPerformanceModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProductPerformanceModelCopyWith<ProductPerformanceModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProductPerformanceModelCopyWith<$Res> {
  factory $ProductPerformanceModelCopyWith(ProductPerformanceModel value,
          $Res Function(ProductPerformanceModel) then) =
      _$ProductPerformanceModelCopyWithImpl<$Res, ProductPerformanceModel>;
  @useResult
  $Res call(
      {String productId,
      String productName,
      int quantitySold,
      int revenuePaise,
      int averagePricePaise,
      String? category,
      int? discountPaise,
      int? unitCostPaise,
      int? contributionMarginPaise,
      double? contributionMarginPercent});
}

/// @nodoc
class _$ProductPerformanceModelCopyWithImpl<$Res,
        $Val extends ProductPerformanceModel>
    implements $ProductPerformanceModelCopyWith<$Res> {
  _$ProductPerformanceModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ProductPerformanceModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? productId = null,
    Object? productName = null,
    Object? quantitySold = null,
    Object? revenuePaise = null,
    Object? averagePricePaise = null,
    Object? category = freezed,
    Object? discountPaise = freezed,
    Object? unitCostPaise = freezed,
    Object? contributionMarginPaise = freezed,
    Object? contributionMarginPercent = freezed,
  }) {
    return _then(_value.copyWith(
      productId: null == productId
          ? _value.productId
          : productId // ignore: cast_nullable_to_non_nullable
              as String,
      productName: null == productName
          ? _value.productName
          : productName // ignore: cast_nullable_to_non_nullable
              as String,
      quantitySold: null == quantitySold
          ? _value.quantitySold
          : quantitySold // ignore: cast_nullable_to_non_nullable
              as int,
      revenuePaise: null == revenuePaise
          ? _value.revenuePaise
          : revenuePaise // ignore: cast_nullable_to_non_nullable
              as int,
      averagePricePaise: null == averagePricePaise
          ? _value.averagePricePaise
          : averagePricePaise // ignore: cast_nullable_to_non_nullable
              as int,
      category: freezed == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      discountPaise: freezed == discountPaise
          ? _value.discountPaise
          : discountPaise // ignore: cast_nullable_to_non_nullable
              as int?,
      unitCostPaise: freezed == unitCostPaise
          ? _value.unitCostPaise
          : unitCostPaise // ignore: cast_nullable_to_non_nullable
              as int?,
      contributionMarginPaise: freezed == contributionMarginPaise
          ? _value.contributionMarginPaise
          : contributionMarginPaise // ignore: cast_nullable_to_non_nullable
              as int?,
      contributionMarginPercent: freezed == contributionMarginPercent
          ? _value.contributionMarginPercent
          : contributionMarginPercent // ignore: cast_nullable_to_non_nullable
              as double?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ProductPerformanceModelImplCopyWith<$Res>
    implements $ProductPerformanceModelCopyWith<$Res> {
  factory _$$ProductPerformanceModelImplCopyWith(
          _$ProductPerformanceModelImpl value,
          $Res Function(_$ProductPerformanceModelImpl) then) =
      __$$ProductPerformanceModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String productId,
      String productName,
      int quantitySold,
      int revenuePaise,
      int averagePricePaise,
      String? category,
      int? discountPaise,
      int? unitCostPaise,
      int? contributionMarginPaise,
      double? contributionMarginPercent});
}

/// @nodoc
class __$$ProductPerformanceModelImplCopyWithImpl<$Res>
    extends _$ProductPerformanceModelCopyWithImpl<$Res,
        _$ProductPerformanceModelImpl>
    implements _$$ProductPerformanceModelImplCopyWith<$Res> {
  __$$ProductPerformanceModelImplCopyWithImpl(
      _$ProductPerformanceModelImpl _value,
      $Res Function(_$ProductPerformanceModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ProductPerformanceModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? productId = null,
    Object? productName = null,
    Object? quantitySold = null,
    Object? revenuePaise = null,
    Object? averagePricePaise = null,
    Object? category = freezed,
    Object? discountPaise = freezed,
    Object? unitCostPaise = freezed,
    Object? contributionMarginPaise = freezed,
    Object? contributionMarginPercent = freezed,
  }) {
    return _then(_$ProductPerformanceModelImpl(
      productId: null == productId
          ? _value.productId
          : productId // ignore: cast_nullable_to_non_nullable
              as String,
      productName: null == productName
          ? _value.productName
          : productName // ignore: cast_nullable_to_non_nullable
              as String,
      quantitySold: null == quantitySold
          ? _value.quantitySold
          : quantitySold // ignore: cast_nullable_to_non_nullable
              as int,
      revenuePaise: null == revenuePaise
          ? _value.revenuePaise
          : revenuePaise // ignore: cast_nullable_to_non_nullable
              as int,
      averagePricePaise: null == averagePricePaise
          ? _value.averagePricePaise
          : averagePricePaise // ignore: cast_nullable_to_non_nullable
              as int,
      category: freezed == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      discountPaise: freezed == discountPaise
          ? _value.discountPaise
          : discountPaise // ignore: cast_nullable_to_non_nullable
              as int?,
      unitCostPaise: freezed == unitCostPaise
          ? _value.unitCostPaise
          : unitCostPaise // ignore: cast_nullable_to_non_nullable
              as int?,
      contributionMarginPaise: freezed == contributionMarginPaise
          ? _value.contributionMarginPaise
          : contributionMarginPaise // ignore: cast_nullable_to_non_nullable
              as int?,
      contributionMarginPercent: freezed == contributionMarginPercent
          ? _value.contributionMarginPercent
          : contributionMarginPercent // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ProductPerformanceModelImpl implements _ProductPerformanceModel {
  const _$ProductPerformanceModelImpl(
      {required this.productId,
      required this.productName,
      required this.quantitySold,
      required this.revenuePaise,
      required this.averagePricePaise,
      this.category,
      this.discountPaise,
      this.unitCostPaise,
      this.contributionMarginPaise,
      this.contributionMarginPercent});

  factory _$ProductPerformanceModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProductPerformanceModelImplFromJson(json);

  @override
  final String productId;
  @override
  final String productName;
  @override
  final int quantitySold;
  @override
  final int revenuePaise;
  @override
  final int averagePricePaise;
  @override
  final String? category;
  @override
  final int? discountPaise;
  @override
  final int? unitCostPaise;
  @override
  final int? contributionMarginPaise;
  @override
  final double? contributionMarginPercent;

  @override
  String toString() {
    return 'ProductPerformanceModel(productId: $productId, productName: $productName, quantitySold: $quantitySold, revenuePaise: $revenuePaise, averagePricePaise: $averagePricePaise, category: $category, discountPaise: $discountPaise, unitCostPaise: $unitCostPaise, contributionMarginPaise: $contributionMarginPaise, contributionMarginPercent: $contributionMarginPercent)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProductPerformanceModelImpl &&
            (identical(other.productId, productId) ||
                other.productId == productId) &&
            (identical(other.productName, productName) ||
                other.productName == productName) &&
            (identical(other.quantitySold, quantitySold) ||
                other.quantitySold == quantitySold) &&
            (identical(other.revenuePaise, revenuePaise) ||
                other.revenuePaise == revenuePaise) &&
            (identical(other.averagePricePaise, averagePricePaise) ||
                other.averagePricePaise == averagePricePaise) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.discountPaise, discountPaise) ||
                other.discountPaise == discountPaise) &&
            (identical(other.unitCostPaise, unitCostPaise) ||
                other.unitCostPaise == unitCostPaise) &&
            (identical(
                    other.contributionMarginPaise, contributionMarginPaise) ||
                other.contributionMarginPaise == contributionMarginPaise) &&
            (identical(other.contributionMarginPercent,
                    contributionMarginPercent) ||
                other.contributionMarginPercent == contributionMarginPercent));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      productId,
      productName,
      quantitySold,
      revenuePaise,
      averagePricePaise,
      category,
      discountPaise,
      unitCostPaise,
      contributionMarginPaise,
      contributionMarginPercent);

  /// Create a copy of ProductPerformanceModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProductPerformanceModelImplCopyWith<_$ProductPerformanceModelImpl>
      get copyWith => __$$ProductPerformanceModelImplCopyWithImpl<
          _$ProductPerformanceModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ProductPerformanceModelImplToJson(
      this,
    );
  }
}

abstract class _ProductPerformanceModel implements ProductPerformanceModel {
  const factory _ProductPerformanceModel(
      {required final String productId,
      required final String productName,
      required final int quantitySold,
      required final int revenuePaise,
      required final int averagePricePaise,
      final String? category,
      final int? discountPaise,
      final int? unitCostPaise,
      final int? contributionMarginPaise,
      final double? contributionMarginPercent}) = _$ProductPerformanceModelImpl;

  factory _ProductPerformanceModel.fromJson(Map<String, dynamic> json) =
      _$ProductPerformanceModelImpl.fromJson;

  @override
  String get productId;
  @override
  String get productName;
  @override
  int get quantitySold;
  @override
  int get revenuePaise;
  @override
  int get averagePricePaise;
  @override
  String? get category;
  @override
  int? get discountPaise;
  @override
  int? get unitCostPaise;
  @override
  int? get contributionMarginPaise;
  @override
  double? get contributionMarginPercent;

  /// Create a copy of ProductPerformanceModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProductPerformanceModelImplCopyWith<_$ProductPerformanceModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}

CustomerAnalyticsModel _$CustomerAnalyticsModelFromJson(
    Map<String, dynamic> json) {
  return _CustomerAnalyticsModel.fromJson(json);
}

/// @nodoc
mixin _$CustomerAnalyticsModel {
  int get newCustomers => throw _privateConstructorUsedError;
  int get returningCustomers => throw _privateConstructorUsedError;
  int get totalCustomers => throw _privateConstructorUsedError;
  double get repeatPurchaseRate => throw _privateConstructorUsedError;
  double get averagePurchaseFrequency => throw _privateConstructorUsedError;
  double get retentionRate => throw _privateConstructorUsedError;
  int get averageRevenuePerCustomerPaise => throw _privateConstructorUsedError;
  Map<String, int> get acquisitionChannels =>
      throw _privateConstructorUsedError;

  /// Serializes this CustomerAnalyticsModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CustomerAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CustomerAnalyticsModelCopyWith<CustomerAnalyticsModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CustomerAnalyticsModelCopyWith<$Res> {
  factory $CustomerAnalyticsModelCopyWith(CustomerAnalyticsModel value,
          $Res Function(CustomerAnalyticsModel) then) =
      _$CustomerAnalyticsModelCopyWithImpl<$Res, CustomerAnalyticsModel>;
  @useResult
  $Res call(
      {int newCustomers,
      int returningCustomers,
      int totalCustomers,
      double repeatPurchaseRate,
      double averagePurchaseFrequency,
      double retentionRate,
      int averageRevenuePerCustomerPaise,
      Map<String, int> acquisitionChannels});
}

/// @nodoc
class _$CustomerAnalyticsModelCopyWithImpl<$Res,
        $Val extends CustomerAnalyticsModel>
    implements $CustomerAnalyticsModelCopyWith<$Res> {
  _$CustomerAnalyticsModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CustomerAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? newCustomers = null,
    Object? returningCustomers = null,
    Object? totalCustomers = null,
    Object? repeatPurchaseRate = null,
    Object? averagePurchaseFrequency = null,
    Object? retentionRate = null,
    Object? averageRevenuePerCustomerPaise = null,
    Object? acquisitionChannels = null,
  }) {
    return _then(_value.copyWith(
      newCustomers: null == newCustomers
          ? _value.newCustomers
          : newCustomers // ignore: cast_nullable_to_non_nullable
              as int,
      returningCustomers: null == returningCustomers
          ? _value.returningCustomers
          : returningCustomers // ignore: cast_nullable_to_non_nullable
              as int,
      totalCustomers: null == totalCustomers
          ? _value.totalCustomers
          : totalCustomers // ignore: cast_nullable_to_non_nullable
              as int,
      repeatPurchaseRate: null == repeatPurchaseRate
          ? _value.repeatPurchaseRate
          : repeatPurchaseRate // ignore: cast_nullable_to_non_nullable
              as double,
      averagePurchaseFrequency: null == averagePurchaseFrequency
          ? _value.averagePurchaseFrequency
          : averagePurchaseFrequency // ignore: cast_nullable_to_non_nullable
              as double,
      retentionRate: null == retentionRate
          ? _value.retentionRate
          : retentionRate // ignore: cast_nullable_to_non_nullable
              as double,
      averageRevenuePerCustomerPaise: null == averageRevenuePerCustomerPaise
          ? _value.averageRevenuePerCustomerPaise
          : averageRevenuePerCustomerPaise // ignore: cast_nullable_to_non_nullable
              as int,
      acquisitionChannels: null == acquisitionChannels
          ? _value.acquisitionChannels
          : acquisitionChannels // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CustomerAnalyticsModelImplCopyWith<$Res>
    implements $CustomerAnalyticsModelCopyWith<$Res> {
  factory _$$CustomerAnalyticsModelImplCopyWith(
          _$CustomerAnalyticsModelImpl value,
          $Res Function(_$CustomerAnalyticsModelImpl) then) =
      __$$CustomerAnalyticsModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int newCustomers,
      int returningCustomers,
      int totalCustomers,
      double repeatPurchaseRate,
      double averagePurchaseFrequency,
      double retentionRate,
      int averageRevenuePerCustomerPaise,
      Map<String, int> acquisitionChannels});
}

/// @nodoc
class __$$CustomerAnalyticsModelImplCopyWithImpl<$Res>
    extends _$CustomerAnalyticsModelCopyWithImpl<$Res,
        _$CustomerAnalyticsModelImpl>
    implements _$$CustomerAnalyticsModelImplCopyWith<$Res> {
  __$$CustomerAnalyticsModelImplCopyWithImpl(
      _$CustomerAnalyticsModelImpl _value,
      $Res Function(_$CustomerAnalyticsModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of CustomerAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? newCustomers = null,
    Object? returningCustomers = null,
    Object? totalCustomers = null,
    Object? repeatPurchaseRate = null,
    Object? averagePurchaseFrequency = null,
    Object? retentionRate = null,
    Object? averageRevenuePerCustomerPaise = null,
    Object? acquisitionChannels = null,
  }) {
    return _then(_$CustomerAnalyticsModelImpl(
      newCustomers: null == newCustomers
          ? _value.newCustomers
          : newCustomers // ignore: cast_nullable_to_non_nullable
              as int,
      returningCustomers: null == returningCustomers
          ? _value.returningCustomers
          : returningCustomers // ignore: cast_nullable_to_non_nullable
              as int,
      totalCustomers: null == totalCustomers
          ? _value.totalCustomers
          : totalCustomers // ignore: cast_nullable_to_non_nullable
              as int,
      repeatPurchaseRate: null == repeatPurchaseRate
          ? _value.repeatPurchaseRate
          : repeatPurchaseRate // ignore: cast_nullable_to_non_nullable
              as double,
      averagePurchaseFrequency: null == averagePurchaseFrequency
          ? _value.averagePurchaseFrequency
          : averagePurchaseFrequency // ignore: cast_nullable_to_non_nullable
              as double,
      retentionRate: null == retentionRate
          ? _value.retentionRate
          : retentionRate // ignore: cast_nullable_to_non_nullable
              as double,
      averageRevenuePerCustomerPaise: null == averageRevenuePerCustomerPaise
          ? _value.averageRevenuePerCustomerPaise
          : averageRevenuePerCustomerPaise // ignore: cast_nullable_to_non_nullable
              as int,
      acquisitionChannels: null == acquisitionChannels
          ? _value._acquisitionChannels
          : acquisitionChannels // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CustomerAnalyticsModelImpl implements _CustomerAnalyticsModel {
  const _$CustomerAnalyticsModelImpl(
      {required this.newCustomers,
      required this.returningCustomers,
      required this.totalCustomers,
      required this.repeatPurchaseRate,
      required this.averagePurchaseFrequency,
      required this.retentionRate,
      required this.averageRevenuePerCustomerPaise,
      required final Map<String, int> acquisitionChannels})
      : _acquisitionChannels = acquisitionChannels;

  factory _$CustomerAnalyticsModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$CustomerAnalyticsModelImplFromJson(json);

  @override
  final int newCustomers;
  @override
  final int returningCustomers;
  @override
  final int totalCustomers;
  @override
  final double repeatPurchaseRate;
  @override
  final double averagePurchaseFrequency;
  @override
  final double retentionRate;
  @override
  final int averageRevenuePerCustomerPaise;
  final Map<String, int> _acquisitionChannels;
  @override
  Map<String, int> get acquisitionChannels {
    if (_acquisitionChannels is EqualUnmodifiableMapView)
      return _acquisitionChannels;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_acquisitionChannels);
  }

  @override
  String toString() {
    return 'CustomerAnalyticsModel(newCustomers: $newCustomers, returningCustomers: $returningCustomers, totalCustomers: $totalCustomers, repeatPurchaseRate: $repeatPurchaseRate, averagePurchaseFrequency: $averagePurchaseFrequency, retentionRate: $retentionRate, averageRevenuePerCustomerPaise: $averageRevenuePerCustomerPaise, acquisitionChannels: $acquisitionChannels)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CustomerAnalyticsModelImpl &&
            (identical(other.newCustomers, newCustomers) ||
                other.newCustomers == newCustomers) &&
            (identical(other.returningCustomers, returningCustomers) ||
                other.returningCustomers == returningCustomers) &&
            (identical(other.totalCustomers, totalCustomers) ||
                other.totalCustomers == totalCustomers) &&
            (identical(other.repeatPurchaseRate, repeatPurchaseRate) ||
                other.repeatPurchaseRate == repeatPurchaseRate) &&
            (identical(
                    other.averagePurchaseFrequency, averagePurchaseFrequency) ||
                other.averagePurchaseFrequency == averagePurchaseFrequency) &&
            (identical(other.retentionRate, retentionRate) ||
                other.retentionRate == retentionRate) &&
            (identical(other.averageRevenuePerCustomerPaise,
                    averageRevenuePerCustomerPaise) ||
                other.averageRevenuePerCustomerPaise ==
                    averageRevenuePerCustomerPaise) &&
            const DeepCollectionEquality()
                .equals(other._acquisitionChannels, _acquisitionChannels));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      newCustomers,
      returningCustomers,
      totalCustomers,
      repeatPurchaseRate,
      averagePurchaseFrequency,
      retentionRate,
      averageRevenuePerCustomerPaise,
      const DeepCollectionEquality().hash(_acquisitionChannels));

  /// Create a copy of CustomerAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CustomerAnalyticsModelImplCopyWith<_$CustomerAnalyticsModelImpl>
      get copyWith => __$$CustomerAnalyticsModelImplCopyWithImpl<
          _$CustomerAnalyticsModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CustomerAnalyticsModelImplToJson(
      this,
    );
  }
}

abstract class _CustomerAnalyticsModel implements CustomerAnalyticsModel {
  const factory _CustomerAnalyticsModel(
          {required final int newCustomers,
          required final int returningCustomers,
          required final int totalCustomers,
          required final double repeatPurchaseRate,
          required final double averagePurchaseFrequency,
          required final double retentionRate,
          required final int averageRevenuePerCustomerPaise,
          required final Map<String, int> acquisitionChannels}) =
      _$CustomerAnalyticsModelImpl;

  factory _CustomerAnalyticsModel.fromJson(Map<String, dynamic> json) =
      _$CustomerAnalyticsModelImpl.fromJson;

  @override
  int get newCustomers;
  @override
  int get returningCustomers;
  @override
  int get totalCustomers;
  @override
  double get repeatPurchaseRate;
  @override
  double get averagePurchaseFrequency;
  @override
  double get retentionRate;
  @override
  int get averageRevenuePerCustomerPaise;
  @override
  Map<String, int> get acquisitionChannels;

  /// Create a copy of CustomerAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CustomerAnalyticsModelImplCopyWith<_$CustomerAnalyticsModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}

ProfitabilityAnalyticsModel _$ProfitabilityAnalyticsModelFromJson(
    Map<String, dynamic> json) {
  return _ProfitabilityAnalyticsModel.fromJson(json);
}

/// @nodoc
mixin _$ProfitabilityAnalyticsModel {
  int get grossProfitPaise => throw _privateConstructorUsedError;
  double get grossMarginPercent => throw _privateConstructorUsedError;
  int get contributionMarginPaise => throw _privateConstructorUsedError;
  Map<String, int> get operatingExpenses => throw _privateConstructorUsedError;
  double? get foodCostPercent => throw _privateConstructorUsedError;
  int? get estimatedOperatingProfitPaise => throw _privateConstructorUsedError;
  double? get operatingMarginPercent => throw _privateConstructorUsedError;
  bool get hasSufficientCostData => throw _privateConstructorUsedError;

  /// Serializes this ProfitabilityAnalyticsModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ProfitabilityAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProfitabilityAnalyticsModelCopyWith<ProfitabilityAnalyticsModel>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProfitabilityAnalyticsModelCopyWith<$Res> {
  factory $ProfitabilityAnalyticsModelCopyWith(
          ProfitabilityAnalyticsModel value,
          $Res Function(ProfitabilityAnalyticsModel) then) =
      _$ProfitabilityAnalyticsModelCopyWithImpl<$Res,
          ProfitabilityAnalyticsModel>;
  @useResult
  $Res call(
      {int grossProfitPaise,
      double grossMarginPercent,
      int contributionMarginPaise,
      Map<String, int> operatingExpenses,
      double? foodCostPercent,
      int? estimatedOperatingProfitPaise,
      double? operatingMarginPercent,
      bool hasSufficientCostData});
}

/// @nodoc
class _$ProfitabilityAnalyticsModelCopyWithImpl<$Res,
        $Val extends ProfitabilityAnalyticsModel>
    implements $ProfitabilityAnalyticsModelCopyWith<$Res> {
  _$ProfitabilityAnalyticsModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ProfitabilityAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? grossProfitPaise = null,
    Object? grossMarginPercent = null,
    Object? contributionMarginPaise = null,
    Object? operatingExpenses = null,
    Object? foodCostPercent = freezed,
    Object? estimatedOperatingProfitPaise = freezed,
    Object? operatingMarginPercent = freezed,
    Object? hasSufficientCostData = null,
  }) {
    return _then(_value.copyWith(
      grossProfitPaise: null == grossProfitPaise
          ? _value.grossProfitPaise
          : grossProfitPaise // ignore: cast_nullable_to_non_nullable
              as int,
      grossMarginPercent: null == grossMarginPercent
          ? _value.grossMarginPercent
          : grossMarginPercent // ignore: cast_nullable_to_non_nullable
              as double,
      contributionMarginPaise: null == contributionMarginPaise
          ? _value.contributionMarginPaise
          : contributionMarginPaise // ignore: cast_nullable_to_non_nullable
              as int,
      operatingExpenses: null == operatingExpenses
          ? _value.operatingExpenses
          : operatingExpenses // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      foodCostPercent: freezed == foodCostPercent
          ? _value.foodCostPercent
          : foodCostPercent // ignore: cast_nullable_to_non_nullable
              as double?,
      estimatedOperatingProfitPaise: freezed == estimatedOperatingProfitPaise
          ? _value.estimatedOperatingProfitPaise
          : estimatedOperatingProfitPaise // ignore: cast_nullable_to_non_nullable
              as int?,
      operatingMarginPercent: freezed == operatingMarginPercent
          ? _value.operatingMarginPercent
          : operatingMarginPercent // ignore: cast_nullable_to_non_nullable
              as double?,
      hasSufficientCostData: null == hasSufficientCostData
          ? _value.hasSufficientCostData
          : hasSufficientCostData // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ProfitabilityAnalyticsModelImplCopyWith<$Res>
    implements $ProfitabilityAnalyticsModelCopyWith<$Res> {
  factory _$$ProfitabilityAnalyticsModelImplCopyWith(
          _$ProfitabilityAnalyticsModelImpl value,
          $Res Function(_$ProfitabilityAnalyticsModelImpl) then) =
      __$$ProfitabilityAnalyticsModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int grossProfitPaise,
      double grossMarginPercent,
      int contributionMarginPaise,
      Map<String, int> operatingExpenses,
      double? foodCostPercent,
      int? estimatedOperatingProfitPaise,
      double? operatingMarginPercent,
      bool hasSufficientCostData});
}

/// @nodoc
class __$$ProfitabilityAnalyticsModelImplCopyWithImpl<$Res>
    extends _$ProfitabilityAnalyticsModelCopyWithImpl<$Res,
        _$ProfitabilityAnalyticsModelImpl>
    implements _$$ProfitabilityAnalyticsModelImplCopyWith<$Res> {
  __$$ProfitabilityAnalyticsModelImplCopyWithImpl(
      _$ProfitabilityAnalyticsModelImpl _value,
      $Res Function(_$ProfitabilityAnalyticsModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ProfitabilityAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? grossProfitPaise = null,
    Object? grossMarginPercent = null,
    Object? contributionMarginPaise = null,
    Object? operatingExpenses = null,
    Object? foodCostPercent = freezed,
    Object? estimatedOperatingProfitPaise = freezed,
    Object? operatingMarginPercent = freezed,
    Object? hasSufficientCostData = null,
  }) {
    return _then(_$ProfitabilityAnalyticsModelImpl(
      grossProfitPaise: null == grossProfitPaise
          ? _value.grossProfitPaise
          : grossProfitPaise // ignore: cast_nullable_to_non_nullable
              as int,
      grossMarginPercent: null == grossMarginPercent
          ? _value.grossMarginPercent
          : grossMarginPercent // ignore: cast_nullable_to_non_nullable
              as double,
      contributionMarginPaise: null == contributionMarginPaise
          ? _value.contributionMarginPaise
          : contributionMarginPaise // ignore: cast_nullable_to_non_nullable
              as int,
      operatingExpenses: null == operatingExpenses
          ? _value._operatingExpenses
          : operatingExpenses // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      foodCostPercent: freezed == foodCostPercent
          ? _value.foodCostPercent
          : foodCostPercent // ignore: cast_nullable_to_non_nullable
              as double?,
      estimatedOperatingProfitPaise: freezed == estimatedOperatingProfitPaise
          ? _value.estimatedOperatingProfitPaise
          : estimatedOperatingProfitPaise // ignore: cast_nullable_to_non_nullable
              as int?,
      operatingMarginPercent: freezed == operatingMarginPercent
          ? _value.operatingMarginPercent
          : operatingMarginPercent // ignore: cast_nullable_to_non_nullable
              as double?,
      hasSufficientCostData: null == hasSufficientCostData
          ? _value.hasSufficientCostData
          : hasSufficientCostData // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ProfitabilityAnalyticsModelImpl
    implements _ProfitabilityAnalyticsModel {
  const _$ProfitabilityAnalyticsModelImpl(
      {required this.grossProfitPaise,
      required this.grossMarginPercent,
      required this.contributionMarginPaise,
      required final Map<String, int> operatingExpenses,
      this.foodCostPercent,
      this.estimatedOperatingProfitPaise,
      this.operatingMarginPercent,
      this.hasSufficientCostData = false})
      : _operatingExpenses = operatingExpenses;

  factory _$ProfitabilityAnalyticsModelImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$ProfitabilityAnalyticsModelImplFromJson(json);

  @override
  final int grossProfitPaise;
  @override
  final double grossMarginPercent;
  @override
  final int contributionMarginPaise;
  final Map<String, int> _operatingExpenses;
  @override
  Map<String, int> get operatingExpenses {
    if (_operatingExpenses is EqualUnmodifiableMapView)
      return _operatingExpenses;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_operatingExpenses);
  }

  @override
  final double? foodCostPercent;
  @override
  final int? estimatedOperatingProfitPaise;
  @override
  final double? operatingMarginPercent;
  @override
  @JsonKey()
  final bool hasSufficientCostData;

  @override
  String toString() {
    return 'ProfitabilityAnalyticsModel(grossProfitPaise: $grossProfitPaise, grossMarginPercent: $grossMarginPercent, contributionMarginPaise: $contributionMarginPaise, operatingExpenses: $operatingExpenses, foodCostPercent: $foodCostPercent, estimatedOperatingProfitPaise: $estimatedOperatingProfitPaise, operatingMarginPercent: $operatingMarginPercent, hasSufficientCostData: $hasSufficientCostData)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProfitabilityAnalyticsModelImpl &&
            (identical(other.grossProfitPaise, grossProfitPaise) ||
                other.grossProfitPaise == grossProfitPaise) &&
            (identical(other.grossMarginPercent, grossMarginPercent) ||
                other.grossMarginPercent == grossMarginPercent) &&
            (identical(
                    other.contributionMarginPaise, contributionMarginPaise) ||
                other.contributionMarginPaise == contributionMarginPaise) &&
            const DeepCollectionEquality()
                .equals(other._operatingExpenses, _operatingExpenses) &&
            (identical(other.foodCostPercent, foodCostPercent) ||
                other.foodCostPercent == foodCostPercent) &&
            (identical(other.estimatedOperatingProfitPaise,
                    estimatedOperatingProfitPaise) ||
                other.estimatedOperatingProfitPaise ==
                    estimatedOperatingProfitPaise) &&
            (identical(other.operatingMarginPercent, operatingMarginPercent) ||
                other.operatingMarginPercent == operatingMarginPercent) &&
            (identical(other.hasSufficientCostData, hasSufficientCostData) ||
                other.hasSufficientCostData == hasSufficientCostData));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      grossProfitPaise,
      grossMarginPercent,
      contributionMarginPaise,
      const DeepCollectionEquality().hash(_operatingExpenses),
      foodCostPercent,
      estimatedOperatingProfitPaise,
      operatingMarginPercent,
      hasSufficientCostData);

  /// Create a copy of ProfitabilityAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProfitabilityAnalyticsModelImplCopyWith<_$ProfitabilityAnalyticsModelImpl>
      get copyWith => __$$ProfitabilityAnalyticsModelImplCopyWithImpl<
          _$ProfitabilityAnalyticsModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ProfitabilityAnalyticsModelImplToJson(
      this,
    );
  }
}

abstract class _ProfitabilityAnalyticsModel
    implements ProfitabilityAnalyticsModel {
  const factory _ProfitabilityAnalyticsModel(
      {required final int grossProfitPaise,
      required final double grossMarginPercent,
      required final int contributionMarginPaise,
      required final Map<String, int> operatingExpenses,
      final double? foodCostPercent,
      final int? estimatedOperatingProfitPaise,
      final double? operatingMarginPercent,
      final bool hasSufficientCostData}) = _$ProfitabilityAnalyticsModelImpl;

  factory _ProfitabilityAnalyticsModel.fromJson(Map<String, dynamic> json) =
      _$ProfitabilityAnalyticsModelImpl.fromJson;

  @override
  int get grossProfitPaise;
  @override
  double get grossMarginPercent;
  @override
  int get contributionMarginPaise;
  @override
  Map<String, int> get operatingExpenses;
  @override
  double? get foodCostPercent;
  @override
  int? get estimatedOperatingProfitPaise;
  @override
  double? get operatingMarginPercent;
  @override
  bool get hasSufficientCostData;

  /// Create a copy of ProfitabilityAnalyticsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProfitabilityAnalyticsModelImplCopyWith<_$ProfitabilityAnalyticsModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}

TimeComparisonModel _$TimeComparisonModelFromJson(Map<String, dynamic> json) {
  return _TimeComparisonModel.fromJson(json);
}

/// @nodoc
mixin _$TimeComparisonModel {
  String get period => throw _privateConstructorUsedError;
  int get currentValue => throw _privateConstructorUsedError;
  int get previousValue => throw _privateConstructorUsedError;
  double get changePercent => throw _privateConstructorUsedError;
  String get trend => throw _privateConstructorUsedError;

  /// Serializes this TimeComparisonModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TimeComparisonModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TimeComparisonModelCopyWith<TimeComparisonModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TimeComparisonModelCopyWith<$Res> {
  factory $TimeComparisonModelCopyWith(
          TimeComparisonModel value, $Res Function(TimeComparisonModel) then) =
      _$TimeComparisonModelCopyWithImpl<$Res, TimeComparisonModel>;
  @useResult
  $Res call(
      {String period,
      int currentValue,
      int previousValue,
      double changePercent,
      String trend});
}

/// @nodoc
class _$TimeComparisonModelCopyWithImpl<$Res, $Val extends TimeComparisonModel>
    implements $TimeComparisonModelCopyWith<$Res> {
  _$TimeComparisonModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TimeComparisonModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? currentValue = null,
    Object? previousValue = null,
    Object? changePercent = null,
    Object? trend = null,
  }) {
    return _then(_value.copyWith(
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      currentValue: null == currentValue
          ? _value.currentValue
          : currentValue // ignore: cast_nullable_to_non_nullable
              as int,
      previousValue: null == previousValue
          ? _value.previousValue
          : previousValue // ignore: cast_nullable_to_non_nullable
              as int,
      changePercent: null == changePercent
          ? _value.changePercent
          : changePercent // ignore: cast_nullable_to_non_nullable
              as double,
      trend: null == trend
          ? _value.trend
          : trend // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TimeComparisonModelImplCopyWith<$Res>
    implements $TimeComparisonModelCopyWith<$Res> {
  factory _$$TimeComparisonModelImplCopyWith(_$TimeComparisonModelImpl value,
          $Res Function(_$TimeComparisonModelImpl) then) =
      __$$TimeComparisonModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String period,
      int currentValue,
      int previousValue,
      double changePercent,
      String trend});
}

/// @nodoc
class __$$TimeComparisonModelImplCopyWithImpl<$Res>
    extends _$TimeComparisonModelCopyWithImpl<$Res, _$TimeComparisonModelImpl>
    implements _$$TimeComparisonModelImplCopyWith<$Res> {
  __$$TimeComparisonModelImplCopyWithImpl(_$TimeComparisonModelImpl _value,
      $Res Function(_$TimeComparisonModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of TimeComparisonModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? currentValue = null,
    Object? previousValue = null,
    Object? changePercent = null,
    Object? trend = null,
  }) {
    return _then(_$TimeComparisonModelImpl(
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      currentValue: null == currentValue
          ? _value.currentValue
          : currentValue // ignore: cast_nullable_to_non_nullable
              as int,
      previousValue: null == previousValue
          ? _value.previousValue
          : previousValue // ignore: cast_nullable_to_non_nullable
              as int,
      changePercent: null == changePercent
          ? _value.changePercent
          : changePercent // ignore: cast_nullable_to_non_nullable
              as double,
      trend: null == trend
          ? _value.trend
          : trend // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TimeComparisonModelImpl implements _TimeComparisonModel {
  const _$TimeComparisonModelImpl(
      {required this.period,
      required this.currentValue,
      required this.previousValue,
      required this.changePercent,
      required this.trend});

  factory _$TimeComparisonModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$TimeComparisonModelImplFromJson(json);

  @override
  final String period;
  @override
  final int currentValue;
  @override
  final int previousValue;
  @override
  final double changePercent;
  @override
  final String trend;

  @override
  String toString() {
    return 'TimeComparisonModel(period: $period, currentValue: $currentValue, previousValue: $previousValue, changePercent: $changePercent, trend: $trend)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TimeComparisonModelImpl &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.currentValue, currentValue) ||
                other.currentValue == currentValue) &&
            (identical(other.previousValue, previousValue) ||
                other.previousValue == previousValue) &&
            (identical(other.changePercent, changePercent) ||
                other.changePercent == changePercent) &&
            (identical(other.trend, trend) || other.trend == trend));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, period, currentValue, previousValue, changePercent, trend);

  /// Create a copy of TimeComparisonModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TimeComparisonModelImplCopyWith<_$TimeComparisonModelImpl> get copyWith =>
      __$$TimeComparisonModelImplCopyWithImpl<_$TimeComparisonModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TimeComparisonModelImplToJson(
      this,
    );
  }
}

abstract class _TimeComparisonModel implements TimeComparisonModel {
  const factory _TimeComparisonModel(
      {required final String period,
      required final int currentValue,
      required final int previousValue,
      required final double changePercent,
      required final String trend}) = _$TimeComparisonModelImpl;

  factory _TimeComparisonModel.fromJson(Map<String, dynamic> json) =
      _$TimeComparisonModelImpl.fromJson;

  @override
  String get period;
  @override
  int get currentValue;
  @override
  int get previousValue;
  @override
  double get changePercent;
  @override
  String get trend;

  /// Create a copy of TimeComparisonModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TimeComparisonModelImplCopyWith<_$TimeComparisonModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

BusinessHighlightsModel _$BusinessHighlightsModelFromJson(
    Map<String, dynamic> json) {
  return _BusinessHighlightsModel.fromJson(json);
}

/// @nodoc
mixin _$BusinessHighlightsModel {
  List<String> get highlights => throw _privateConstructorUsedError;
  String? get featuredInsight => throw _privateConstructorUsedError;
  String? get topPerformingDay => throw _privateConstructorUsedError;
  String? get worstPerformingDay => throw _privateConstructorUsedError;
  String? get bestSellingProduct => throw _privateConstructorUsedError;
  String? get growthArea => throw _privateConstructorUsedError;
  String? get concernArea => throw _privateConstructorUsedError;

  /// Serializes this BusinessHighlightsModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BusinessHighlightsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BusinessHighlightsModelCopyWith<BusinessHighlightsModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BusinessHighlightsModelCopyWith<$Res> {
  factory $BusinessHighlightsModelCopyWith(BusinessHighlightsModel value,
          $Res Function(BusinessHighlightsModel) then) =
      _$BusinessHighlightsModelCopyWithImpl<$Res, BusinessHighlightsModel>;
  @useResult
  $Res call(
      {List<String> highlights,
      String? featuredInsight,
      String? topPerformingDay,
      String? worstPerformingDay,
      String? bestSellingProduct,
      String? growthArea,
      String? concernArea});
}

/// @nodoc
class _$BusinessHighlightsModelCopyWithImpl<$Res,
        $Val extends BusinessHighlightsModel>
    implements $BusinessHighlightsModelCopyWith<$Res> {
  _$BusinessHighlightsModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BusinessHighlightsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? highlights = null,
    Object? featuredInsight = freezed,
    Object? topPerformingDay = freezed,
    Object? worstPerformingDay = freezed,
    Object? bestSellingProduct = freezed,
    Object? growthArea = freezed,
    Object? concernArea = freezed,
  }) {
    return _then(_value.copyWith(
      highlights: null == highlights
          ? _value.highlights
          : highlights // ignore: cast_nullable_to_non_nullable
              as List<String>,
      featuredInsight: freezed == featuredInsight
          ? _value.featuredInsight
          : featuredInsight // ignore: cast_nullable_to_non_nullable
              as String?,
      topPerformingDay: freezed == topPerformingDay
          ? _value.topPerformingDay
          : topPerformingDay // ignore: cast_nullable_to_non_nullable
              as String?,
      worstPerformingDay: freezed == worstPerformingDay
          ? _value.worstPerformingDay
          : worstPerformingDay // ignore: cast_nullable_to_non_nullable
              as String?,
      bestSellingProduct: freezed == bestSellingProduct
          ? _value.bestSellingProduct
          : bestSellingProduct // ignore: cast_nullable_to_non_nullable
              as String?,
      growthArea: freezed == growthArea
          ? _value.growthArea
          : growthArea // ignore: cast_nullable_to_non_nullable
              as String?,
      concernArea: freezed == concernArea
          ? _value.concernArea
          : concernArea // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BusinessHighlightsModelImplCopyWith<$Res>
    implements $BusinessHighlightsModelCopyWith<$Res> {
  factory _$$BusinessHighlightsModelImplCopyWith(
          _$BusinessHighlightsModelImpl value,
          $Res Function(_$BusinessHighlightsModelImpl) then) =
      __$$BusinessHighlightsModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<String> highlights,
      String? featuredInsight,
      String? topPerformingDay,
      String? worstPerformingDay,
      String? bestSellingProduct,
      String? growthArea,
      String? concernArea});
}

/// @nodoc
class __$$BusinessHighlightsModelImplCopyWithImpl<$Res>
    extends _$BusinessHighlightsModelCopyWithImpl<$Res,
        _$BusinessHighlightsModelImpl>
    implements _$$BusinessHighlightsModelImplCopyWith<$Res> {
  __$$BusinessHighlightsModelImplCopyWithImpl(
      _$BusinessHighlightsModelImpl _value,
      $Res Function(_$BusinessHighlightsModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of BusinessHighlightsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? highlights = null,
    Object? featuredInsight = freezed,
    Object? topPerformingDay = freezed,
    Object? worstPerformingDay = freezed,
    Object? bestSellingProduct = freezed,
    Object? growthArea = freezed,
    Object? concernArea = freezed,
  }) {
    return _then(_$BusinessHighlightsModelImpl(
      highlights: null == highlights
          ? _value._highlights
          : highlights // ignore: cast_nullable_to_non_nullable
              as List<String>,
      featuredInsight: freezed == featuredInsight
          ? _value.featuredInsight
          : featuredInsight // ignore: cast_nullable_to_non_nullable
              as String?,
      topPerformingDay: freezed == topPerformingDay
          ? _value.topPerformingDay
          : topPerformingDay // ignore: cast_nullable_to_non_nullable
              as String?,
      worstPerformingDay: freezed == worstPerformingDay
          ? _value.worstPerformingDay
          : worstPerformingDay // ignore: cast_nullable_to_non_nullable
              as String?,
      bestSellingProduct: freezed == bestSellingProduct
          ? _value.bestSellingProduct
          : bestSellingProduct // ignore: cast_nullable_to_non_nullable
              as String?,
      growthArea: freezed == growthArea
          ? _value.growthArea
          : growthArea // ignore: cast_nullable_to_non_nullable
              as String?,
      concernArea: freezed == concernArea
          ? _value.concernArea
          : concernArea // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$BusinessHighlightsModelImpl implements _BusinessHighlightsModel {
  const _$BusinessHighlightsModelImpl(
      {required final List<String> highlights,
      this.featuredInsight,
      this.topPerformingDay,
      this.worstPerformingDay,
      this.bestSellingProduct,
      this.growthArea,
      this.concernArea})
      : _highlights = highlights;

  factory _$BusinessHighlightsModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$BusinessHighlightsModelImplFromJson(json);

  final List<String> _highlights;
  @override
  List<String> get highlights {
    if (_highlights is EqualUnmodifiableListView) return _highlights;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_highlights);
  }

  @override
  final String? featuredInsight;
  @override
  final String? topPerformingDay;
  @override
  final String? worstPerformingDay;
  @override
  final String? bestSellingProduct;
  @override
  final String? growthArea;
  @override
  final String? concernArea;

  @override
  String toString() {
    return 'BusinessHighlightsModel(highlights: $highlights, featuredInsight: $featuredInsight, topPerformingDay: $topPerformingDay, worstPerformingDay: $worstPerformingDay, bestSellingProduct: $bestSellingProduct, growthArea: $growthArea, concernArea: $concernArea)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BusinessHighlightsModelImpl &&
            const DeepCollectionEquality()
                .equals(other._highlights, _highlights) &&
            (identical(other.featuredInsight, featuredInsight) ||
                other.featuredInsight == featuredInsight) &&
            (identical(other.topPerformingDay, topPerformingDay) ||
                other.topPerformingDay == topPerformingDay) &&
            (identical(other.worstPerformingDay, worstPerformingDay) ||
                other.worstPerformingDay == worstPerformingDay) &&
            (identical(other.bestSellingProduct, bestSellingProduct) ||
                other.bestSellingProduct == bestSellingProduct) &&
            (identical(other.growthArea, growthArea) ||
                other.growthArea == growthArea) &&
            (identical(other.concernArea, concernArea) ||
                other.concernArea == concernArea));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_highlights),
      featuredInsight,
      topPerformingDay,
      worstPerformingDay,
      bestSellingProduct,
      growthArea,
      concernArea);

  /// Create a copy of BusinessHighlightsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BusinessHighlightsModelImplCopyWith<_$BusinessHighlightsModelImpl>
      get copyWith => __$$BusinessHighlightsModelImplCopyWithImpl<
          _$BusinessHighlightsModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BusinessHighlightsModelImplToJson(
      this,
    );
  }
}

abstract class _BusinessHighlightsModel implements BusinessHighlightsModel {
  const factory _BusinessHighlightsModel(
      {required final List<String> highlights,
      final String? featuredInsight,
      final String? topPerformingDay,
      final String? worstPerformingDay,
      final String? bestSellingProduct,
      final String? growthArea,
      final String? concernArea}) = _$BusinessHighlightsModelImpl;

  factory _BusinessHighlightsModel.fromJson(Map<String, dynamic> json) =
      _$BusinessHighlightsModelImpl.fromJson;

  @override
  List<String> get highlights;
  @override
  String? get featuredInsight;
  @override
  String? get topPerformingDay;
  @override
  String? get worstPerformingDay;
  @override
  String? get bestSellingProduct;
  @override
  String? get growthArea;
  @override
  String? get concernArea;

  /// Create a copy of BusinessHighlightsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BusinessHighlightsModelImplCopyWith<_$BusinessHighlightsModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}

DashboardDataModel _$DashboardDataModelFromJson(Map<String, dynamic> json) {
  return _DashboardDataModel.fromJson(json);
}

/// @nodoc
mixin _$DashboardDataModel {
  DailySummaryModel get todaySummary => throw _privateConstructorUsedError;
  SalesAnalyticsModel get monthlyAnalytics =>
      throw _privateConstructorUsedError;
  SalesAnalyticsModel get previousMonthAnalytics =>
      throw _privateConstructorUsedError;
  List<DailySummaryModel> get recentDays => throw _privateConstructorUsedError;
  BusinessHighlightsModel get highlights => throw _privateConstructorUsedError;
  List<InsightModel> get insights => throw _privateConstructorUsedError;
  List<RecommendationModel> get recommendations =>
      throw _privateConstructorUsedError;
  ReportModel? get latestReport => throw _privateConstructorUsedError;

  /// Serializes this DashboardDataModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DashboardDataModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DashboardDataModelCopyWith<DashboardDataModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DashboardDataModelCopyWith<$Res> {
  factory $DashboardDataModelCopyWith(
          DashboardDataModel value, $Res Function(DashboardDataModel) then) =
      _$DashboardDataModelCopyWithImpl<$Res, DashboardDataModel>;
  @useResult
  $Res call(
      {DailySummaryModel todaySummary,
      SalesAnalyticsModel monthlyAnalytics,
      SalesAnalyticsModel previousMonthAnalytics,
      List<DailySummaryModel> recentDays,
      BusinessHighlightsModel highlights,
      List<InsightModel> insights,
      List<RecommendationModel> recommendations,
      ReportModel? latestReport});

  $DailySummaryModelCopyWith<$Res> get todaySummary;
  $SalesAnalyticsModelCopyWith<$Res> get monthlyAnalytics;
  $SalesAnalyticsModelCopyWith<$Res> get previousMonthAnalytics;
  $BusinessHighlightsModelCopyWith<$Res> get highlights;
  $ReportModelCopyWith<$Res>? get latestReport;
}

/// @nodoc
class _$DashboardDataModelCopyWithImpl<$Res, $Val extends DashboardDataModel>
    implements $DashboardDataModelCopyWith<$Res> {
  _$DashboardDataModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DashboardDataModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? todaySummary = null,
    Object? monthlyAnalytics = null,
    Object? previousMonthAnalytics = null,
    Object? recentDays = null,
    Object? highlights = null,
    Object? insights = null,
    Object? recommendations = null,
    Object? latestReport = freezed,
  }) {
    return _then(_value.copyWith(
      todaySummary: null == todaySummary
          ? _value.todaySummary
          : todaySummary // ignore: cast_nullable_to_non_nullable
              as DailySummaryModel,
      monthlyAnalytics: null == monthlyAnalytics
          ? _value.monthlyAnalytics
          : monthlyAnalytics // ignore: cast_nullable_to_non_nullable
              as SalesAnalyticsModel,
      previousMonthAnalytics: null == previousMonthAnalytics
          ? _value.previousMonthAnalytics
          : previousMonthAnalytics // ignore: cast_nullable_to_non_nullable
              as SalesAnalyticsModel,
      recentDays: null == recentDays
          ? _value.recentDays
          : recentDays // ignore: cast_nullable_to_non_nullable
              as List<DailySummaryModel>,
      highlights: null == highlights
          ? _value.highlights
          : highlights // ignore: cast_nullable_to_non_nullable
              as BusinessHighlightsModel,
      insights: null == insights
          ? _value.insights
          : insights // ignore: cast_nullable_to_non_nullable
              as List<InsightModel>,
      recommendations: null == recommendations
          ? _value.recommendations
          : recommendations // ignore: cast_nullable_to_non_nullable
              as List<RecommendationModel>,
      latestReport: freezed == latestReport
          ? _value.latestReport
          : latestReport // ignore: cast_nullable_to_non_nullable
              as ReportModel?,
    ) as $Val);
  }

  /// Create a copy of DashboardDataModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $DailySummaryModelCopyWith<$Res> get todaySummary {
    return $DailySummaryModelCopyWith<$Res>(_value.todaySummary, (value) {
      return _then(_value.copyWith(todaySummary: value) as $Val);
    });
  }

  /// Create a copy of DashboardDataModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SalesAnalyticsModelCopyWith<$Res> get monthlyAnalytics {
    return $SalesAnalyticsModelCopyWith<$Res>(_value.monthlyAnalytics, (value) {
      return _then(_value.copyWith(monthlyAnalytics: value) as $Val);
    });
  }

  /// Create a copy of DashboardDataModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SalesAnalyticsModelCopyWith<$Res> get previousMonthAnalytics {
    return $SalesAnalyticsModelCopyWith<$Res>(_value.previousMonthAnalytics,
        (value) {
      return _then(_value.copyWith(previousMonthAnalytics: value) as $Val);
    });
  }

  /// Create a copy of DashboardDataModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BusinessHighlightsModelCopyWith<$Res> get highlights {
    return $BusinessHighlightsModelCopyWith<$Res>(_value.highlights, (value) {
      return _then(_value.copyWith(highlights: value) as $Val);
    });
  }

  /// Create a copy of DashboardDataModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ReportModelCopyWith<$Res>? get latestReport {
    if (_value.latestReport == null) {
      return null;
    }

    return $ReportModelCopyWith<$Res>(_value.latestReport!, (value) {
      return _then(_value.copyWith(latestReport: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$DashboardDataModelImplCopyWith<$Res>
    implements $DashboardDataModelCopyWith<$Res> {
  factory _$$DashboardDataModelImplCopyWith(_$DashboardDataModelImpl value,
          $Res Function(_$DashboardDataModelImpl) then) =
      __$$DashboardDataModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {DailySummaryModel todaySummary,
      SalesAnalyticsModel monthlyAnalytics,
      SalesAnalyticsModel previousMonthAnalytics,
      List<DailySummaryModel> recentDays,
      BusinessHighlightsModel highlights,
      List<InsightModel> insights,
      List<RecommendationModel> recommendations,
      ReportModel? latestReport});

  @override
  $DailySummaryModelCopyWith<$Res> get todaySummary;
  @override
  $SalesAnalyticsModelCopyWith<$Res> get monthlyAnalytics;
  @override
  $SalesAnalyticsModelCopyWith<$Res> get previousMonthAnalytics;
  @override
  $BusinessHighlightsModelCopyWith<$Res> get highlights;
  @override
  $ReportModelCopyWith<$Res>? get latestReport;
}

/// @nodoc
class __$$DashboardDataModelImplCopyWithImpl<$Res>
    extends _$DashboardDataModelCopyWithImpl<$Res, _$DashboardDataModelImpl>
    implements _$$DashboardDataModelImplCopyWith<$Res> {
  __$$DashboardDataModelImplCopyWithImpl(_$DashboardDataModelImpl _value,
      $Res Function(_$DashboardDataModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of DashboardDataModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? todaySummary = null,
    Object? monthlyAnalytics = null,
    Object? previousMonthAnalytics = null,
    Object? recentDays = null,
    Object? highlights = null,
    Object? insights = null,
    Object? recommendations = null,
    Object? latestReport = freezed,
  }) {
    return _then(_$DashboardDataModelImpl(
      todaySummary: null == todaySummary
          ? _value.todaySummary
          : todaySummary // ignore: cast_nullable_to_non_nullable
              as DailySummaryModel,
      monthlyAnalytics: null == monthlyAnalytics
          ? _value.monthlyAnalytics
          : monthlyAnalytics // ignore: cast_nullable_to_non_nullable
              as SalesAnalyticsModel,
      previousMonthAnalytics: null == previousMonthAnalytics
          ? _value.previousMonthAnalytics
          : previousMonthAnalytics // ignore: cast_nullable_to_non_nullable
              as SalesAnalyticsModel,
      recentDays: null == recentDays
          ? _value._recentDays
          : recentDays // ignore: cast_nullable_to_non_nullable
              as List<DailySummaryModel>,
      highlights: null == highlights
          ? _value.highlights
          : highlights // ignore: cast_nullable_to_non_nullable
              as BusinessHighlightsModel,
      insights: null == insights
          ? _value._insights
          : insights // ignore: cast_nullable_to_non_nullable
              as List<InsightModel>,
      recommendations: null == recommendations
          ? _value._recommendations
          : recommendations // ignore: cast_nullable_to_non_nullable
              as List<RecommendationModel>,
      latestReport: freezed == latestReport
          ? _value.latestReport
          : latestReport // ignore: cast_nullable_to_non_nullable
              as ReportModel?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DashboardDataModelImpl implements _DashboardDataModel {
  const _$DashboardDataModelImpl(
      {required this.todaySummary,
      required this.monthlyAnalytics,
      required this.previousMonthAnalytics,
      required final List<DailySummaryModel> recentDays,
      required this.highlights,
      required final List<InsightModel> insights,
      required final List<RecommendationModel> recommendations,
      this.latestReport})
      : _recentDays = recentDays,
        _insights = insights,
        _recommendations = recommendations;

  factory _$DashboardDataModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$DashboardDataModelImplFromJson(json);

  @override
  final DailySummaryModel todaySummary;
  @override
  final SalesAnalyticsModel monthlyAnalytics;
  @override
  final SalesAnalyticsModel previousMonthAnalytics;
  final List<DailySummaryModel> _recentDays;
  @override
  List<DailySummaryModel> get recentDays {
    if (_recentDays is EqualUnmodifiableListView) return _recentDays;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_recentDays);
  }

  @override
  final BusinessHighlightsModel highlights;
  final List<InsightModel> _insights;
  @override
  List<InsightModel> get insights {
    if (_insights is EqualUnmodifiableListView) return _insights;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_insights);
  }

  final List<RecommendationModel> _recommendations;
  @override
  List<RecommendationModel> get recommendations {
    if (_recommendations is EqualUnmodifiableListView) return _recommendations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_recommendations);
  }

  @override
  final ReportModel? latestReport;

  @override
  String toString() {
    return 'DashboardDataModel(todaySummary: $todaySummary, monthlyAnalytics: $monthlyAnalytics, previousMonthAnalytics: $previousMonthAnalytics, recentDays: $recentDays, highlights: $highlights, insights: $insights, recommendations: $recommendations, latestReport: $latestReport)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DashboardDataModelImpl &&
            (identical(other.todaySummary, todaySummary) ||
                other.todaySummary == todaySummary) &&
            (identical(other.monthlyAnalytics, monthlyAnalytics) ||
                other.monthlyAnalytics == monthlyAnalytics) &&
            (identical(other.previousMonthAnalytics, previousMonthAnalytics) ||
                other.previousMonthAnalytics == previousMonthAnalytics) &&
            const DeepCollectionEquality()
                .equals(other._recentDays, _recentDays) &&
            (identical(other.highlights, highlights) ||
                other.highlights == highlights) &&
            const DeepCollectionEquality().equals(other._insights, _insights) &&
            const DeepCollectionEquality()
                .equals(other._recommendations, _recommendations) &&
            (identical(other.latestReport, latestReport) ||
                other.latestReport == latestReport));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      todaySummary,
      monthlyAnalytics,
      previousMonthAnalytics,
      const DeepCollectionEquality().hash(_recentDays),
      highlights,
      const DeepCollectionEquality().hash(_insights),
      const DeepCollectionEquality().hash(_recommendations),
      latestReport);

  /// Create a copy of DashboardDataModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DashboardDataModelImplCopyWith<_$DashboardDataModelImpl> get copyWith =>
      __$$DashboardDataModelImplCopyWithImpl<_$DashboardDataModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DashboardDataModelImplToJson(
      this,
    );
  }
}

abstract class _DashboardDataModel implements DashboardDataModel {
  const factory _DashboardDataModel(
      {required final DailySummaryModel todaySummary,
      required final SalesAnalyticsModel monthlyAnalytics,
      required final SalesAnalyticsModel previousMonthAnalytics,
      required final List<DailySummaryModel> recentDays,
      required final BusinessHighlightsModel highlights,
      required final List<InsightModel> insights,
      required final List<RecommendationModel> recommendations,
      final ReportModel? latestReport}) = _$DashboardDataModelImpl;

  factory _DashboardDataModel.fromJson(Map<String, dynamic> json) =
      _$DashboardDataModelImpl.fromJson;

  @override
  DailySummaryModel get todaySummary;
  @override
  SalesAnalyticsModel get monthlyAnalytics;
  @override
  SalesAnalyticsModel get previousMonthAnalytics;
  @override
  List<DailySummaryModel> get recentDays;
  @override
  BusinessHighlightsModel get highlights;
  @override
  List<InsightModel> get insights;
  @override
  List<RecommendationModel> get recommendations;
  @override
  ReportModel? get latestReport;

  /// Create a copy of DashboardDataModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DashboardDataModelImplCopyWith<_$DashboardDataModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
