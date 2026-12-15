// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ReportModel _$ReportModelFromJson(Map<String, dynamic> json) {
  return _ReportModel.fromJson(json);
}

/// @nodoc
mixin _$ReportModel {
  String get id => throw _privateConstructorUsedError;
  String get businessId => throw _privateConstructorUsedError;
  String get reportName => throw _privateConstructorUsedError;
  String get reportType => throw _privateConstructorUsedError;
  DateTime get periodStart => throw _privateConstructorUsedError;
  DateTime get periodEnd => throw _privateConstructorUsedError;
  String get createdBy => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  int get currentVersion => throw _privateConstructorUsedError;
  DateTime? get publishedAt => throw _privateConstructorUsedError; // Computed
  String? get businessName => throw _privateConstructorUsedError;
  ReportContentModel? get content => throw _privateConstructorUsedError;
  List<ReportVersionModel>? get versions => throw _privateConstructorUsedError;

  /// Serializes this ReportModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ReportModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ReportModelCopyWith<ReportModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReportModelCopyWith<$Res> {
  factory $ReportModelCopyWith(
          ReportModel value, $Res Function(ReportModel) then) =
      _$ReportModelCopyWithImpl<$Res, ReportModel>;
  @useResult
  $Res call(
      {String id,
      String businessId,
      String reportName,
      String reportType,
      DateTime periodStart,
      DateTime periodEnd,
      String createdBy,
      DateTime createdAt,
      DateTime updatedAt,
      String status,
      int currentVersion,
      DateTime? publishedAt,
      String? businessName,
      ReportContentModel? content,
      List<ReportVersionModel>? versions});

  $ReportContentModelCopyWith<$Res>? get content;
}

/// @nodoc
class _$ReportModelCopyWithImpl<$Res, $Val extends ReportModel>
    implements $ReportModelCopyWith<$Res> {
  _$ReportModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ReportModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? reportName = null,
    Object? reportType = null,
    Object? periodStart = null,
    Object? periodEnd = null,
    Object? createdBy = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? status = null,
    Object? currentVersion = null,
    Object? publishedAt = freezed,
    Object? businessName = freezed,
    Object? content = freezed,
    Object? versions = freezed,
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
      reportName: null == reportName
          ? _value.reportName
          : reportName // ignore: cast_nullable_to_non_nullable
              as String,
      reportType: null == reportType
          ? _value.reportType
          : reportType // ignore: cast_nullable_to_non_nullable
              as String,
      periodStart: null == periodStart
          ? _value.periodStart
          : periodStart // ignore: cast_nullable_to_non_nullable
              as DateTime,
      periodEnd: null == periodEnd
          ? _value.periodEnd
          : periodEnd // ignore: cast_nullable_to_non_nullable
              as DateTime,
      createdBy: null == createdBy
          ? _value.createdBy
          : createdBy // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      currentVersion: null == currentVersion
          ? _value.currentVersion
          : currentVersion // ignore: cast_nullable_to_non_nullable
              as int,
      publishedAt: freezed == publishedAt
          ? _value.publishedAt
          : publishedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      businessName: freezed == businessName
          ? _value.businessName
          : businessName // ignore: cast_nullable_to_non_nullable
              as String?,
      content: freezed == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as ReportContentModel?,
      versions: freezed == versions
          ? _value.versions
          : versions // ignore: cast_nullable_to_non_nullable
              as List<ReportVersionModel>?,
    ) as $Val);
  }

  /// Create a copy of ReportModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ReportContentModelCopyWith<$Res>? get content {
    if (_value.content == null) {
      return null;
    }

    return $ReportContentModelCopyWith<$Res>(_value.content!, (value) {
      return _then(_value.copyWith(content: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ReportModelImplCopyWith<$Res>
    implements $ReportModelCopyWith<$Res> {
  factory _$$ReportModelImplCopyWith(
          _$ReportModelImpl value, $Res Function(_$ReportModelImpl) then) =
      __$$ReportModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String businessId,
      String reportName,
      String reportType,
      DateTime periodStart,
      DateTime periodEnd,
      String createdBy,
      DateTime createdAt,
      DateTime updatedAt,
      String status,
      int currentVersion,
      DateTime? publishedAt,
      String? businessName,
      ReportContentModel? content,
      List<ReportVersionModel>? versions});

  @override
  $ReportContentModelCopyWith<$Res>? get content;
}

/// @nodoc
class __$$ReportModelImplCopyWithImpl<$Res>
    extends _$ReportModelCopyWithImpl<$Res, _$ReportModelImpl>
    implements _$$ReportModelImplCopyWith<$Res> {
  __$$ReportModelImplCopyWithImpl(
      _$ReportModelImpl _value, $Res Function(_$ReportModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ReportModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? reportName = null,
    Object? reportType = null,
    Object? periodStart = null,
    Object? periodEnd = null,
    Object? createdBy = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? status = null,
    Object? currentVersion = null,
    Object? publishedAt = freezed,
    Object? businessName = freezed,
    Object? content = freezed,
    Object? versions = freezed,
  }) {
    return _then(_$ReportModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      businessId: null == businessId
          ? _value.businessId
          : businessId // ignore: cast_nullable_to_non_nullable
              as String,
      reportName: null == reportName
          ? _value.reportName
          : reportName // ignore: cast_nullable_to_non_nullable
              as String,
      reportType: null == reportType
          ? _value.reportType
          : reportType // ignore: cast_nullable_to_non_nullable
              as String,
      periodStart: null == periodStart
          ? _value.periodStart
          : periodStart // ignore: cast_nullable_to_non_nullable
              as DateTime,
      periodEnd: null == periodEnd
          ? _value.periodEnd
          : periodEnd // ignore: cast_nullable_to_non_nullable
              as DateTime,
      createdBy: null == createdBy
          ? _value.createdBy
          : createdBy // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      currentVersion: null == currentVersion
          ? _value.currentVersion
          : currentVersion // ignore: cast_nullable_to_non_nullable
              as int,
      publishedAt: freezed == publishedAt
          ? _value.publishedAt
          : publishedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      businessName: freezed == businessName
          ? _value.businessName
          : businessName // ignore: cast_nullable_to_non_nullable
              as String?,
      content: freezed == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as ReportContentModel?,
      versions: freezed == versions
          ? _value._versions
          : versions // ignore: cast_nullable_to_non_nullable
              as List<ReportVersionModel>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ReportModelImpl implements _ReportModel {
  const _$ReportModelImpl(
      {required this.id,
      required this.businessId,
      required this.reportName,
      required this.reportType,
      required this.periodStart,
      required this.periodEnd,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      this.status = 'draft',
      this.currentVersion = 1,
      this.publishedAt,
      this.businessName,
      this.content,
      final List<ReportVersionModel>? versions})
      : _versions = versions;

  factory _$ReportModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ReportModelImplFromJson(json);

  @override
  final String id;
  @override
  final String businessId;
  @override
  final String reportName;
  @override
  final String reportType;
  @override
  final DateTime periodStart;
  @override
  final DateTime periodEnd;
  @override
  final String createdBy;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  @JsonKey()
  final String status;
  @override
  @JsonKey()
  final int currentVersion;
  @override
  final DateTime? publishedAt;
// Computed
  @override
  final String? businessName;
  @override
  final ReportContentModel? content;
  final List<ReportVersionModel>? _versions;
  @override
  List<ReportVersionModel>? get versions {
    final value = _versions;
    if (value == null) return null;
    if (_versions is EqualUnmodifiableListView) return _versions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'ReportModel(id: $id, businessId: $businessId, reportName: $reportName, reportType: $reportType, periodStart: $periodStart, periodEnd: $periodEnd, createdBy: $createdBy, createdAt: $createdAt, updatedAt: $updatedAt, status: $status, currentVersion: $currentVersion, publishedAt: $publishedAt, businessName: $businessName, content: $content, versions: $versions)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReportModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.businessId, businessId) ||
                other.businessId == businessId) &&
            (identical(other.reportName, reportName) ||
                other.reportName == reportName) &&
            (identical(other.reportType, reportType) ||
                other.reportType == reportType) &&
            (identical(other.periodStart, periodStart) ||
                other.periodStart == periodStart) &&
            (identical(other.periodEnd, periodEnd) ||
                other.periodEnd == periodEnd) &&
            (identical(other.createdBy, createdBy) ||
                other.createdBy == createdBy) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.currentVersion, currentVersion) ||
                other.currentVersion == currentVersion) &&
            (identical(other.publishedAt, publishedAt) ||
                other.publishedAt == publishedAt) &&
            (identical(other.businessName, businessName) ||
                other.businessName == businessName) &&
            (identical(other.content, content) || other.content == content) &&
            const DeepCollectionEquality().equals(other._versions, _versions));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      businessId,
      reportName,
      reportType,
      periodStart,
      periodEnd,
      createdBy,
      createdAt,
      updatedAt,
      status,
      currentVersion,
      publishedAt,
      businessName,
      content,
      const DeepCollectionEquality().hash(_versions));

  /// Create a copy of ReportModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReportModelImplCopyWith<_$ReportModelImpl> get copyWith =>
      __$$ReportModelImplCopyWithImpl<_$ReportModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ReportModelImplToJson(
      this,
    );
  }
}

abstract class _ReportModel implements ReportModel {
  const factory _ReportModel(
      {required final String id,
      required final String businessId,
      required final String reportName,
      required final String reportType,
      required final DateTime periodStart,
      required final DateTime periodEnd,
      required final String createdBy,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final String status,
      final int currentVersion,
      final DateTime? publishedAt,
      final String? businessName,
      final ReportContentModel? content,
      final List<ReportVersionModel>? versions}) = _$ReportModelImpl;

  factory _ReportModel.fromJson(Map<String, dynamic> json) =
      _$ReportModelImpl.fromJson;

  @override
  String get id;
  @override
  String get businessId;
  @override
  String get reportName;
  @override
  String get reportType;
  @override
  DateTime get periodStart;
  @override
  DateTime get periodEnd;
  @override
  String get createdBy;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  String get status;
  @override
  int get currentVersion;
  @override
  DateTime? get publishedAt; // Computed
  @override
  String? get businessName;
  @override
  ReportContentModel? get content;
  @override
  List<ReportVersionModel>? get versions;

  /// Create a copy of ReportModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReportModelImplCopyWith<_$ReportModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ReportContentModel _$ReportContentModelFromJson(Map<String, dynamic> json) {
  return _ReportContentModel.fromJson(json);
}

/// @nodoc
mixin _$ReportContentModel {
  List<KpiCardModel> get kpis => throw _privateConstructorUsedError;
  List<ChartDataModel> get charts => throw _privateConstructorUsedError;
  List<InsightSummaryModel> get insights => throw _privateConstructorUsedError;
  List<RecommendationSummaryModel> get recommendations =>
      throw _privateConstructorUsedError;
  String? get executiveSummary => throw _privateConstructorUsedError;
  String? get methodology => throw _privateConstructorUsedError;
  String? get dataLimitations => throw _privateConstructorUsedError;
  Map<String, dynamic>? get metadata => throw _privateConstructorUsedError;

  /// Serializes this ReportContentModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ReportContentModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ReportContentModelCopyWith<ReportContentModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReportContentModelCopyWith<$Res> {
  factory $ReportContentModelCopyWith(
          ReportContentModel value, $Res Function(ReportContentModel) then) =
      _$ReportContentModelCopyWithImpl<$Res, ReportContentModel>;
  @useResult
  $Res call(
      {List<KpiCardModel> kpis,
      List<ChartDataModel> charts,
      List<InsightSummaryModel> insights,
      List<RecommendationSummaryModel> recommendations,
      String? executiveSummary,
      String? methodology,
      String? dataLimitations,
      Map<String, dynamic>? metadata});
}

/// @nodoc
class _$ReportContentModelCopyWithImpl<$Res, $Val extends ReportContentModel>
    implements $ReportContentModelCopyWith<$Res> {
  _$ReportContentModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ReportContentModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? kpis = null,
    Object? charts = null,
    Object? insights = null,
    Object? recommendations = null,
    Object? executiveSummary = freezed,
    Object? methodology = freezed,
    Object? dataLimitations = freezed,
    Object? metadata = freezed,
  }) {
    return _then(_value.copyWith(
      kpis: null == kpis
          ? _value.kpis
          : kpis // ignore: cast_nullable_to_non_nullable
              as List<KpiCardModel>,
      charts: null == charts
          ? _value.charts
          : charts // ignore: cast_nullable_to_non_nullable
              as List<ChartDataModel>,
      insights: null == insights
          ? _value.insights
          : insights // ignore: cast_nullable_to_non_nullable
              as List<InsightSummaryModel>,
      recommendations: null == recommendations
          ? _value.recommendations
          : recommendations // ignore: cast_nullable_to_non_nullable
              as List<RecommendationSummaryModel>,
      executiveSummary: freezed == executiveSummary
          ? _value.executiveSummary
          : executiveSummary // ignore: cast_nullable_to_non_nullable
              as String?,
      methodology: freezed == methodology
          ? _value.methodology
          : methodology // ignore: cast_nullable_to_non_nullable
              as String?,
      dataLimitations: freezed == dataLimitations
          ? _value.dataLimitations
          : dataLimitations // ignore: cast_nullable_to_non_nullable
              as String?,
      metadata: freezed == metadata
          ? _value.metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ReportContentModelImplCopyWith<$Res>
    implements $ReportContentModelCopyWith<$Res> {
  factory _$$ReportContentModelImplCopyWith(_$ReportContentModelImpl value,
          $Res Function(_$ReportContentModelImpl) then) =
      __$$ReportContentModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<KpiCardModel> kpis,
      List<ChartDataModel> charts,
      List<InsightSummaryModel> insights,
      List<RecommendationSummaryModel> recommendations,
      String? executiveSummary,
      String? methodology,
      String? dataLimitations,
      Map<String, dynamic>? metadata});
}

/// @nodoc
class __$$ReportContentModelImplCopyWithImpl<$Res>
    extends _$ReportContentModelCopyWithImpl<$Res, _$ReportContentModelImpl>
    implements _$$ReportContentModelImplCopyWith<$Res> {
  __$$ReportContentModelImplCopyWithImpl(_$ReportContentModelImpl _value,
      $Res Function(_$ReportContentModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ReportContentModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? kpis = null,
    Object? charts = null,
    Object? insights = null,
    Object? recommendations = null,
    Object? executiveSummary = freezed,
    Object? methodology = freezed,
    Object? dataLimitations = freezed,
    Object? metadata = freezed,
  }) {
    return _then(_$ReportContentModelImpl(
      kpis: null == kpis
          ? _value._kpis
          : kpis // ignore: cast_nullable_to_non_nullable
              as List<KpiCardModel>,
      charts: null == charts
          ? _value._charts
          : charts // ignore: cast_nullable_to_non_nullable
              as List<ChartDataModel>,
      insights: null == insights
          ? _value._insights
          : insights // ignore: cast_nullable_to_non_nullable
              as List<InsightSummaryModel>,
      recommendations: null == recommendations
          ? _value._recommendations
          : recommendations // ignore: cast_nullable_to_non_nullable
              as List<RecommendationSummaryModel>,
      executiveSummary: freezed == executiveSummary
          ? _value.executiveSummary
          : executiveSummary // ignore: cast_nullable_to_non_nullable
              as String?,
      methodology: freezed == methodology
          ? _value.methodology
          : methodology // ignore: cast_nullable_to_non_nullable
              as String?,
      dataLimitations: freezed == dataLimitations
          ? _value.dataLimitations
          : dataLimitations // ignore: cast_nullable_to_non_nullable
              as String?,
      metadata: freezed == metadata
          ? _value._metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ReportContentModelImpl implements _ReportContentModel {
  const _$ReportContentModelImpl(
      {required final List<KpiCardModel> kpis,
      required final List<ChartDataModel> charts,
      required final List<InsightSummaryModel> insights,
      required final List<RecommendationSummaryModel> recommendations,
      this.executiveSummary,
      this.methodology,
      this.dataLimitations,
      final Map<String, dynamic>? metadata})
      : _kpis = kpis,
        _charts = charts,
        _insights = insights,
        _recommendations = recommendations,
        _metadata = metadata;

  factory _$ReportContentModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ReportContentModelImplFromJson(json);

  final List<KpiCardModel> _kpis;
  @override
  List<KpiCardModel> get kpis {
    if (_kpis is EqualUnmodifiableListView) return _kpis;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_kpis);
  }

  final List<ChartDataModel> _charts;
  @override
  List<ChartDataModel> get charts {
    if (_charts is EqualUnmodifiableListView) return _charts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_charts);
  }

  final List<InsightSummaryModel> _insights;
  @override
  List<InsightSummaryModel> get insights {
    if (_insights is EqualUnmodifiableListView) return _insights;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_insights);
  }

  final List<RecommendationSummaryModel> _recommendations;
  @override
  List<RecommendationSummaryModel> get recommendations {
    if (_recommendations is EqualUnmodifiableListView) return _recommendations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_recommendations);
  }

  @override
  final String? executiveSummary;
  @override
  final String? methodology;
  @override
  final String? dataLimitations;
  final Map<String, dynamic>? _metadata;
  @override
  Map<String, dynamic>? get metadata {
    final value = _metadata;
    if (value == null) return null;
    if (_metadata is EqualUnmodifiableMapView) return _metadata;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'ReportContentModel(kpis: $kpis, charts: $charts, insights: $insights, recommendations: $recommendations, executiveSummary: $executiveSummary, methodology: $methodology, dataLimitations: $dataLimitations, metadata: $metadata)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReportContentModelImpl &&
            const DeepCollectionEquality().equals(other._kpis, _kpis) &&
            const DeepCollectionEquality().equals(other._charts, _charts) &&
            const DeepCollectionEquality().equals(other._insights, _insights) &&
            const DeepCollectionEquality()
                .equals(other._recommendations, _recommendations) &&
            (identical(other.executiveSummary, executiveSummary) ||
                other.executiveSummary == executiveSummary) &&
            (identical(other.methodology, methodology) ||
                other.methodology == methodology) &&
            (identical(other.dataLimitations, dataLimitations) ||
                other.dataLimitations == dataLimitations) &&
            const DeepCollectionEquality().equals(other._metadata, _metadata));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_kpis),
      const DeepCollectionEquality().hash(_charts),
      const DeepCollectionEquality().hash(_insights),
      const DeepCollectionEquality().hash(_recommendations),
      executiveSummary,
      methodology,
      dataLimitations,
      const DeepCollectionEquality().hash(_metadata));

  /// Create a copy of ReportContentModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReportContentModelImplCopyWith<_$ReportContentModelImpl> get copyWith =>
      __$$ReportContentModelImplCopyWithImpl<_$ReportContentModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ReportContentModelImplToJson(
      this,
    );
  }
}

abstract class _ReportContentModel implements ReportContentModel {
  const factory _ReportContentModel(
      {required final List<KpiCardModel> kpis,
      required final List<ChartDataModel> charts,
      required final List<InsightSummaryModel> insights,
      required final List<RecommendationSummaryModel> recommendations,
      final String? executiveSummary,
      final String? methodology,
      final String? dataLimitations,
      final Map<String, dynamic>? metadata}) = _$ReportContentModelImpl;

  factory _ReportContentModel.fromJson(Map<String, dynamic> json) =
      _$ReportContentModelImpl.fromJson;

  @override
  List<KpiCardModel> get kpis;
  @override
  List<ChartDataModel> get charts;
  @override
  List<InsightSummaryModel> get insights;
  @override
  List<RecommendationSummaryModel> get recommendations;
  @override
  String? get executiveSummary;
  @override
  String? get methodology;
  @override
  String? get dataLimitations;
  @override
  Map<String, dynamic>? get metadata;

  /// Create a copy of ReportContentModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReportContentModelImplCopyWith<_$ReportContentModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

KpiCardModel _$KpiCardModelFromJson(Map<String, dynamic> json) {
  return _KpiCardModel.fromJson(json);
}

/// @nodoc
mixin _$KpiCardModel {
  String get key => throw _privateConstructorUsedError;
  String get label => throw _privateConstructorUsedError;
  String get value => throw _privateConstructorUsedError;
  String? get comparisonValue => throw _privateConstructorUsedError;
  String? get comparisonLabel => throw _privateConstructorUsedError;
  double? get growthPercent => throw _privateConstructorUsedError;
  String? get trend => throw _privateConstructorUsedError; // up, down, neutral
  String? get format =>
      throw _privateConstructorUsedError; // currency, number, percentage
  int? get sortOrder => throw _privateConstructorUsedError;

  /// Serializes this KpiCardModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of KpiCardModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $KpiCardModelCopyWith<KpiCardModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $KpiCardModelCopyWith<$Res> {
  factory $KpiCardModelCopyWith(
          KpiCardModel value, $Res Function(KpiCardModel) then) =
      _$KpiCardModelCopyWithImpl<$Res, KpiCardModel>;
  @useResult
  $Res call(
      {String key,
      String label,
      String value,
      String? comparisonValue,
      String? comparisonLabel,
      double? growthPercent,
      String? trend,
      String? format,
      int? sortOrder});
}

/// @nodoc
class _$KpiCardModelCopyWithImpl<$Res, $Val extends KpiCardModel>
    implements $KpiCardModelCopyWith<$Res> {
  _$KpiCardModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of KpiCardModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? key = null,
    Object? label = null,
    Object? value = null,
    Object? comparisonValue = freezed,
    Object? comparisonLabel = freezed,
    Object? growthPercent = freezed,
    Object? trend = freezed,
    Object? format = freezed,
    Object? sortOrder = freezed,
  }) {
    return _then(_value.copyWith(
      key: null == key
          ? _value.key
          : key // ignore: cast_nullable_to_non_nullable
              as String,
      label: null == label
          ? _value.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
      comparisonValue: freezed == comparisonValue
          ? _value.comparisonValue
          : comparisonValue // ignore: cast_nullable_to_non_nullable
              as String?,
      comparisonLabel: freezed == comparisonLabel
          ? _value.comparisonLabel
          : comparisonLabel // ignore: cast_nullable_to_non_nullable
              as String?,
      growthPercent: freezed == growthPercent
          ? _value.growthPercent
          : growthPercent // ignore: cast_nullable_to_non_nullable
              as double?,
      trend: freezed == trend
          ? _value.trend
          : trend // ignore: cast_nullable_to_non_nullable
              as String?,
      format: freezed == format
          ? _value.format
          : format // ignore: cast_nullable_to_non_nullable
              as String?,
      sortOrder: freezed == sortOrder
          ? _value.sortOrder
          : sortOrder // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$KpiCardModelImplCopyWith<$Res>
    implements $KpiCardModelCopyWith<$Res> {
  factory _$$KpiCardModelImplCopyWith(
          _$KpiCardModelImpl value, $Res Function(_$KpiCardModelImpl) then) =
      __$$KpiCardModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String key,
      String label,
      String value,
      String? comparisonValue,
      String? comparisonLabel,
      double? growthPercent,
      String? trend,
      String? format,
      int? sortOrder});
}

/// @nodoc
class __$$KpiCardModelImplCopyWithImpl<$Res>
    extends _$KpiCardModelCopyWithImpl<$Res, _$KpiCardModelImpl>
    implements _$$KpiCardModelImplCopyWith<$Res> {
  __$$KpiCardModelImplCopyWithImpl(
      _$KpiCardModelImpl _value, $Res Function(_$KpiCardModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of KpiCardModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? key = null,
    Object? label = null,
    Object? value = null,
    Object? comparisonValue = freezed,
    Object? comparisonLabel = freezed,
    Object? growthPercent = freezed,
    Object? trend = freezed,
    Object? format = freezed,
    Object? sortOrder = freezed,
  }) {
    return _then(_$KpiCardModelImpl(
      key: null == key
          ? _value.key
          : key // ignore: cast_nullable_to_non_nullable
              as String,
      label: null == label
          ? _value.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
      comparisonValue: freezed == comparisonValue
          ? _value.comparisonValue
          : comparisonValue // ignore: cast_nullable_to_non_nullable
              as String?,
      comparisonLabel: freezed == comparisonLabel
          ? _value.comparisonLabel
          : comparisonLabel // ignore: cast_nullable_to_non_nullable
              as String?,
      growthPercent: freezed == growthPercent
          ? _value.growthPercent
          : growthPercent // ignore: cast_nullable_to_non_nullable
              as double?,
      trend: freezed == trend
          ? _value.trend
          : trend // ignore: cast_nullable_to_non_nullable
              as String?,
      format: freezed == format
          ? _value.format
          : format // ignore: cast_nullable_to_non_nullable
              as String?,
      sortOrder: freezed == sortOrder
          ? _value.sortOrder
          : sortOrder // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$KpiCardModelImpl implements _KpiCardModel {
  const _$KpiCardModelImpl(
      {required this.key,
      required this.label,
      required this.value,
      this.comparisonValue,
      this.comparisonLabel,
      this.growthPercent,
      this.trend,
      this.format,
      this.sortOrder});

  factory _$KpiCardModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$KpiCardModelImplFromJson(json);

  @override
  final String key;
  @override
  final String label;
  @override
  final String value;
  @override
  final String? comparisonValue;
  @override
  final String? comparisonLabel;
  @override
  final double? growthPercent;
  @override
  final String? trend;
// up, down, neutral
  @override
  final String? format;
// currency, number, percentage
  @override
  final int? sortOrder;

  @override
  String toString() {
    return 'KpiCardModel(key: $key, label: $label, value: $value, comparisonValue: $comparisonValue, comparisonLabel: $comparisonLabel, growthPercent: $growthPercent, trend: $trend, format: $format, sortOrder: $sortOrder)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$KpiCardModelImpl &&
            (identical(other.key, key) || other.key == key) &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.comparisonValue, comparisonValue) ||
                other.comparisonValue == comparisonValue) &&
            (identical(other.comparisonLabel, comparisonLabel) ||
                other.comparisonLabel == comparisonLabel) &&
            (identical(other.growthPercent, growthPercent) ||
                other.growthPercent == growthPercent) &&
            (identical(other.trend, trend) || other.trend == trend) &&
            (identical(other.format, format) || other.format == format) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      key,
      label,
      value,
      comparisonValue,
      comparisonLabel,
      growthPercent,
      trend,
      format,
      sortOrder);

  /// Create a copy of KpiCardModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$KpiCardModelImplCopyWith<_$KpiCardModelImpl> get copyWith =>
      __$$KpiCardModelImplCopyWithImpl<_$KpiCardModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$KpiCardModelImplToJson(
      this,
    );
  }
}

abstract class _KpiCardModel implements KpiCardModel {
  const factory _KpiCardModel(
      {required final String key,
      required final String label,
      required final String value,
      final String? comparisonValue,
      final String? comparisonLabel,
      final double? growthPercent,
      final String? trend,
      final String? format,
      final int? sortOrder}) = _$KpiCardModelImpl;

  factory _KpiCardModel.fromJson(Map<String, dynamic> json) =
      _$KpiCardModelImpl.fromJson;

  @override
  String get key;
  @override
  String get label;
  @override
  String get value;
  @override
  String? get comparisonValue;
  @override
  String? get comparisonLabel;
  @override
  double? get growthPercent;
  @override
  String? get trend; // up, down, neutral
  @override
  String? get format; // currency, number, percentage
  @override
  int? get sortOrder;

  /// Create a copy of KpiCardModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$KpiCardModelImplCopyWith<_$KpiCardModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ChartDataModel _$ChartDataModelFromJson(Map<String, dynamic> json) {
  return _ChartDataModel.fromJson(json);
}

/// @nodoc
mixin _$ChartDataModel {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get type => throw _privateConstructorUsedError; // line, bar, pie, area
  List<ChartSeriesModel> get series => throw _privateConstructorUsedError;
  ChartConfigModel? get config => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;

  /// Serializes this ChartDataModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChartDataModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChartDataModelCopyWith<ChartDataModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChartDataModelCopyWith<$Res> {
  factory $ChartDataModelCopyWith(
          ChartDataModel value, $Res Function(ChartDataModel) then) =
      _$ChartDataModelCopyWithImpl<$Res, ChartDataModel>;
  @useResult
  $Res call(
      {String id,
      String title,
      String type,
      List<ChartSeriesModel> series,
      ChartConfigModel? config,
      String? description});

  $ChartConfigModelCopyWith<$Res>? get config;
}

/// @nodoc
class _$ChartDataModelCopyWithImpl<$Res, $Val extends ChartDataModel>
    implements $ChartDataModelCopyWith<$Res> {
  _$ChartDataModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChartDataModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? type = null,
    Object? series = null,
    Object? config = freezed,
    Object? description = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      series: null == series
          ? _value.series
          : series // ignore: cast_nullable_to_non_nullable
              as List<ChartSeriesModel>,
      config: freezed == config
          ? _value.config
          : config // ignore: cast_nullable_to_non_nullable
              as ChartConfigModel?,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of ChartDataModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ChartConfigModelCopyWith<$Res>? get config {
    if (_value.config == null) {
      return null;
    }

    return $ChartConfigModelCopyWith<$Res>(_value.config!, (value) {
      return _then(_value.copyWith(config: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ChartDataModelImplCopyWith<$Res>
    implements $ChartDataModelCopyWith<$Res> {
  factory _$$ChartDataModelImplCopyWith(_$ChartDataModelImpl value,
          $Res Function(_$ChartDataModelImpl) then) =
      __$$ChartDataModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String type,
      List<ChartSeriesModel> series,
      ChartConfigModel? config,
      String? description});

  @override
  $ChartConfigModelCopyWith<$Res>? get config;
}

/// @nodoc
class __$$ChartDataModelImplCopyWithImpl<$Res>
    extends _$ChartDataModelCopyWithImpl<$Res, _$ChartDataModelImpl>
    implements _$$ChartDataModelImplCopyWith<$Res> {
  __$$ChartDataModelImplCopyWithImpl(
      _$ChartDataModelImpl _value, $Res Function(_$ChartDataModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ChartDataModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? type = null,
    Object? series = null,
    Object? config = freezed,
    Object? description = freezed,
  }) {
    return _then(_$ChartDataModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      series: null == series
          ? _value._series
          : series // ignore: cast_nullable_to_non_nullable
              as List<ChartSeriesModel>,
      config: freezed == config
          ? _value.config
          : config // ignore: cast_nullable_to_non_nullable
              as ChartConfigModel?,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ChartDataModelImpl implements _ChartDataModel {
  const _$ChartDataModelImpl(
      {required this.id,
      required this.title,
      required this.type,
      required final List<ChartSeriesModel> series,
      this.config,
      this.description})
      : _series = series;

  factory _$ChartDataModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChartDataModelImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String type;
// line, bar, pie, area
  final List<ChartSeriesModel> _series;
// line, bar, pie, area
  @override
  List<ChartSeriesModel> get series {
    if (_series is EqualUnmodifiableListView) return _series;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_series);
  }

  @override
  final ChartConfigModel? config;
  @override
  final String? description;

  @override
  String toString() {
    return 'ChartDataModel(id: $id, title: $title, type: $type, series: $series, config: $config, description: $description)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChartDataModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.type, type) || other.type == type) &&
            const DeepCollectionEquality().equals(other._series, _series) &&
            (identical(other.config, config) || other.config == config) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, title, type,
      const DeepCollectionEquality().hash(_series), config, description);

  /// Create a copy of ChartDataModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChartDataModelImplCopyWith<_$ChartDataModelImpl> get copyWith =>
      __$$ChartDataModelImplCopyWithImpl<_$ChartDataModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ChartDataModelImplToJson(
      this,
    );
  }
}

abstract class _ChartDataModel implements ChartDataModel {
  const factory _ChartDataModel(
      {required final String id,
      required final String title,
      required final String type,
      required final List<ChartSeriesModel> series,
      final ChartConfigModel? config,
      final String? description}) = _$ChartDataModelImpl;

  factory _ChartDataModel.fromJson(Map<String, dynamic> json) =
      _$ChartDataModelImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get type; // line, bar, pie, area
  @override
  List<ChartSeriesModel> get series;
  @override
  ChartConfigModel? get config;
  @override
  String? get description;

  /// Create a copy of ChartDataModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChartDataModelImplCopyWith<_$ChartDataModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ChartSeriesModel _$ChartSeriesModelFromJson(Map<String, dynamic> json) {
  return _ChartSeriesModel.fromJson(json);
}

/// @nodoc
mixin _$ChartSeriesModel {
  String get name => throw _privateConstructorUsedError;
  List<ChartPointModel> get data => throw _privateConstructorUsedError;
  String? get color => throw _privateConstructorUsedError;
  String? get type => throw _privateConstructorUsedError;

  /// Serializes this ChartSeriesModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChartSeriesModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChartSeriesModelCopyWith<ChartSeriesModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChartSeriesModelCopyWith<$Res> {
  factory $ChartSeriesModelCopyWith(
          ChartSeriesModel value, $Res Function(ChartSeriesModel) then) =
      _$ChartSeriesModelCopyWithImpl<$Res, ChartSeriesModel>;
  @useResult
  $Res call(
      {String name, List<ChartPointModel> data, String? color, String? type});
}

/// @nodoc
class _$ChartSeriesModelCopyWithImpl<$Res, $Val extends ChartSeriesModel>
    implements $ChartSeriesModelCopyWith<$Res> {
  _$ChartSeriesModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChartSeriesModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? data = null,
    Object? color = freezed,
    Object? type = freezed,
  }) {
    return _then(_value.copyWith(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      data: null == data
          ? _value.data
          : data // ignore: cast_nullable_to_non_nullable
              as List<ChartPointModel>,
      color: freezed == color
          ? _value.color
          : color // ignore: cast_nullable_to_non_nullable
              as String?,
      type: freezed == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ChartSeriesModelImplCopyWith<$Res>
    implements $ChartSeriesModelCopyWith<$Res> {
  factory _$$ChartSeriesModelImplCopyWith(_$ChartSeriesModelImpl value,
          $Res Function(_$ChartSeriesModelImpl) then) =
      __$$ChartSeriesModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String name, List<ChartPointModel> data, String? color, String? type});
}

/// @nodoc
class __$$ChartSeriesModelImplCopyWithImpl<$Res>
    extends _$ChartSeriesModelCopyWithImpl<$Res, _$ChartSeriesModelImpl>
    implements _$$ChartSeriesModelImplCopyWith<$Res> {
  __$$ChartSeriesModelImplCopyWithImpl(_$ChartSeriesModelImpl _value,
      $Res Function(_$ChartSeriesModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ChartSeriesModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? data = null,
    Object? color = freezed,
    Object? type = freezed,
  }) {
    return _then(_$ChartSeriesModelImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      data: null == data
          ? _value._data
          : data // ignore: cast_nullable_to_non_nullable
              as List<ChartPointModel>,
      color: freezed == color
          ? _value.color
          : color // ignore: cast_nullable_to_non_nullable
              as String?,
      type: freezed == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ChartSeriesModelImpl implements _ChartSeriesModel {
  const _$ChartSeriesModelImpl(
      {required this.name,
      required final List<ChartPointModel> data,
      this.color,
      this.type})
      : _data = data;

  factory _$ChartSeriesModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChartSeriesModelImplFromJson(json);

  @override
  final String name;
  final List<ChartPointModel> _data;
  @override
  List<ChartPointModel> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  @override
  final String? color;
  @override
  final String? type;

  @override
  String toString() {
    return 'ChartSeriesModel(name: $name, data: $data, color: $color, type: $type)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChartSeriesModelImpl &&
            (identical(other.name, name) || other.name == name) &&
            const DeepCollectionEquality().equals(other._data, _data) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.type, type) || other.type == type));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, name,
      const DeepCollectionEquality().hash(_data), color, type);

  /// Create a copy of ChartSeriesModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChartSeriesModelImplCopyWith<_$ChartSeriesModelImpl> get copyWith =>
      __$$ChartSeriesModelImplCopyWithImpl<_$ChartSeriesModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ChartSeriesModelImplToJson(
      this,
    );
  }
}

abstract class _ChartSeriesModel implements ChartSeriesModel {
  const factory _ChartSeriesModel(
      {required final String name,
      required final List<ChartPointModel> data,
      final String? color,
      final String? type}) = _$ChartSeriesModelImpl;

  factory _ChartSeriesModel.fromJson(Map<String, dynamic> json) =
      _$ChartSeriesModelImpl.fromJson;

  @override
  String get name;
  @override
  List<ChartPointModel> get data;
  @override
  String? get color;
  @override
  String? get type;

  /// Create a copy of ChartSeriesModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChartSeriesModelImplCopyWith<_$ChartSeriesModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ChartPointModel _$ChartPointModelFromJson(Map<String, dynamic> json) {
  return _ChartPointModel.fromJson(json);
}

/// @nodoc
mixin _$ChartPointModel {
  String get x => throw _privateConstructorUsedError;
  double get y => throw _privateConstructorUsedError;
  String? get label => throw _privateConstructorUsedError;
  Map<String, dynamic>? get metadata => throw _privateConstructorUsedError;

  /// Serializes this ChartPointModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChartPointModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChartPointModelCopyWith<ChartPointModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChartPointModelCopyWith<$Res> {
  factory $ChartPointModelCopyWith(
          ChartPointModel value, $Res Function(ChartPointModel) then) =
      _$ChartPointModelCopyWithImpl<$Res, ChartPointModel>;
  @useResult
  $Res call(
      {String x, double y, String? label, Map<String, dynamic>? metadata});
}

/// @nodoc
class _$ChartPointModelCopyWithImpl<$Res, $Val extends ChartPointModel>
    implements $ChartPointModelCopyWith<$Res> {
  _$ChartPointModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChartPointModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? x = null,
    Object? y = null,
    Object? label = freezed,
    Object? metadata = freezed,
  }) {
    return _then(_value.copyWith(
      x: null == x
          ? _value.x
          : x // ignore: cast_nullable_to_non_nullable
              as String,
      y: null == y
          ? _value.y
          : y // ignore: cast_nullable_to_non_nullable
              as double,
      label: freezed == label
          ? _value.label
          : label // ignore: cast_nullable_to_non_nullable
              as String?,
      metadata: freezed == metadata
          ? _value.metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ChartPointModelImplCopyWith<$Res>
    implements $ChartPointModelCopyWith<$Res> {
  factory _$$ChartPointModelImplCopyWith(_$ChartPointModelImpl value,
          $Res Function(_$ChartPointModelImpl) then) =
      __$$ChartPointModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String x, double y, String? label, Map<String, dynamic>? metadata});
}

/// @nodoc
class __$$ChartPointModelImplCopyWithImpl<$Res>
    extends _$ChartPointModelCopyWithImpl<$Res, _$ChartPointModelImpl>
    implements _$$ChartPointModelImplCopyWith<$Res> {
  __$$ChartPointModelImplCopyWithImpl(
      _$ChartPointModelImpl _value, $Res Function(_$ChartPointModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ChartPointModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? x = null,
    Object? y = null,
    Object? label = freezed,
    Object? metadata = freezed,
  }) {
    return _then(_$ChartPointModelImpl(
      x: null == x
          ? _value.x
          : x // ignore: cast_nullable_to_non_nullable
              as String,
      y: null == y
          ? _value.y
          : y // ignore: cast_nullable_to_non_nullable
              as double,
      label: freezed == label
          ? _value.label
          : label // ignore: cast_nullable_to_non_nullable
              as String?,
      metadata: freezed == metadata
          ? _value._metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ChartPointModelImpl implements _ChartPointModel {
  const _$ChartPointModelImpl(
      {required this.x,
      required this.y,
      this.label,
      final Map<String, dynamic>? metadata})
      : _metadata = metadata;

  factory _$ChartPointModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChartPointModelImplFromJson(json);

  @override
  final String x;
  @override
  final double y;
  @override
  final String? label;
  final Map<String, dynamic>? _metadata;
  @override
  Map<String, dynamic>? get metadata {
    final value = _metadata;
    if (value == null) return null;
    if (_metadata is EqualUnmodifiableMapView) return _metadata;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'ChartPointModel(x: $x, y: $y, label: $label, metadata: $metadata)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChartPointModelImpl &&
            (identical(other.x, x) || other.x == x) &&
            (identical(other.y, y) || other.y == y) &&
            (identical(other.label, label) || other.label == label) &&
            const DeepCollectionEquality().equals(other._metadata, _metadata));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, x, y, label, const DeepCollectionEquality().hash(_metadata));

  /// Create a copy of ChartPointModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChartPointModelImplCopyWith<_$ChartPointModelImpl> get copyWith =>
      __$$ChartPointModelImplCopyWithImpl<_$ChartPointModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ChartPointModelImplToJson(
      this,
    );
  }
}

abstract class _ChartPointModel implements ChartPointModel {
  const factory _ChartPointModel(
      {required final String x,
      required final double y,
      final String? label,
      final Map<String, dynamic>? metadata}) = _$ChartPointModelImpl;

  factory _ChartPointModel.fromJson(Map<String, dynamic> json) =
      _$ChartPointModelImpl.fromJson;

  @override
  String get x;
  @override
  double get y;
  @override
  String? get label;
  @override
  Map<String, dynamic>? get metadata;

  /// Create a copy of ChartPointModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChartPointModelImplCopyWith<_$ChartPointModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ChartConfigModel _$ChartConfigModelFromJson(Map<String, dynamic> json) {
  return _ChartConfigModel.fromJson(json);
}

/// @nodoc
mixin _$ChartConfigModel {
  String? get xAxisLabel => throw _privateConstructorUsedError;
  String? get yAxisLabel => throw _privateConstructorUsedError;
  bool? get showLegend => throw _privateConstructorUsedError;
  bool? get showGrid => throw _privateConstructorUsedError;
  bool? get animate => throw _privateConstructorUsedError;
  String? get dateFormat => throw _privateConstructorUsedError;
  double? get minY => throw _privateConstructorUsedError;
  double? get maxY => throw _privateConstructorUsedError;

  /// Serializes this ChartConfigModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChartConfigModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChartConfigModelCopyWith<ChartConfigModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChartConfigModelCopyWith<$Res> {
  factory $ChartConfigModelCopyWith(
          ChartConfigModel value, $Res Function(ChartConfigModel) then) =
      _$ChartConfigModelCopyWithImpl<$Res, ChartConfigModel>;
  @useResult
  $Res call(
      {String? xAxisLabel,
      String? yAxisLabel,
      bool? showLegend,
      bool? showGrid,
      bool? animate,
      String? dateFormat,
      double? minY,
      double? maxY});
}

/// @nodoc
class _$ChartConfigModelCopyWithImpl<$Res, $Val extends ChartConfigModel>
    implements $ChartConfigModelCopyWith<$Res> {
  _$ChartConfigModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChartConfigModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? xAxisLabel = freezed,
    Object? yAxisLabel = freezed,
    Object? showLegend = freezed,
    Object? showGrid = freezed,
    Object? animate = freezed,
    Object? dateFormat = freezed,
    Object? minY = freezed,
    Object? maxY = freezed,
  }) {
    return _then(_value.copyWith(
      xAxisLabel: freezed == xAxisLabel
          ? _value.xAxisLabel
          : xAxisLabel // ignore: cast_nullable_to_non_nullable
              as String?,
      yAxisLabel: freezed == yAxisLabel
          ? _value.yAxisLabel
          : yAxisLabel // ignore: cast_nullable_to_non_nullable
              as String?,
      showLegend: freezed == showLegend
          ? _value.showLegend
          : showLegend // ignore: cast_nullable_to_non_nullable
              as bool?,
      showGrid: freezed == showGrid
          ? _value.showGrid
          : showGrid // ignore: cast_nullable_to_non_nullable
              as bool?,
      animate: freezed == animate
          ? _value.animate
          : animate // ignore: cast_nullable_to_non_nullable
              as bool?,
      dateFormat: freezed == dateFormat
          ? _value.dateFormat
          : dateFormat // ignore: cast_nullable_to_non_nullable
              as String?,
      minY: freezed == minY
          ? _value.minY
          : minY // ignore: cast_nullable_to_non_nullable
              as double?,
      maxY: freezed == maxY
          ? _value.maxY
          : maxY // ignore: cast_nullable_to_non_nullable
              as double?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ChartConfigModelImplCopyWith<$Res>
    implements $ChartConfigModelCopyWith<$Res> {
  factory _$$ChartConfigModelImplCopyWith(_$ChartConfigModelImpl value,
          $Res Function(_$ChartConfigModelImpl) then) =
      __$$ChartConfigModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String? xAxisLabel,
      String? yAxisLabel,
      bool? showLegend,
      bool? showGrid,
      bool? animate,
      String? dateFormat,
      double? minY,
      double? maxY});
}

/// @nodoc
class __$$ChartConfigModelImplCopyWithImpl<$Res>
    extends _$ChartConfigModelCopyWithImpl<$Res, _$ChartConfigModelImpl>
    implements _$$ChartConfigModelImplCopyWith<$Res> {
  __$$ChartConfigModelImplCopyWithImpl(_$ChartConfigModelImpl _value,
      $Res Function(_$ChartConfigModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ChartConfigModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? xAxisLabel = freezed,
    Object? yAxisLabel = freezed,
    Object? showLegend = freezed,
    Object? showGrid = freezed,
    Object? animate = freezed,
    Object? dateFormat = freezed,
    Object? minY = freezed,
    Object? maxY = freezed,
  }) {
    return _then(_$ChartConfigModelImpl(
      xAxisLabel: freezed == xAxisLabel
          ? _value.xAxisLabel
          : xAxisLabel // ignore: cast_nullable_to_non_nullable
              as String?,
      yAxisLabel: freezed == yAxisLabel
          ? _value.yAxisLabel
          : yAxisLabel // ignore: cast_nullable_to_non_nullable
              as String?,
      showLegend: freezed == showLegend
          ? _value.showLegend
          : showLegend // ignore: cast_nullable_to_non_nullable
              as bool?,
      showGrid: freezed == showGrid
          ? _value.showGrid
          : showGrid // ignore: cast_nullable_to_non_nullable
              as bool?,
      animate: freezed == animate
          ? _value.animate
          : animate // ignore: cast_nullable_to_non_nullable
              as bool?,
      dateFormat: freezed == dateFormat
          ? _value.dateFormat
          : dateFormat // ignore: cast_nullable_to_non_nullable
              as String?,
      minY: freezed == minY
          ? _value.minY
          : minY // ignore: cast_nullable_to_non_nullable
              as double?,
      maxY: freezed == maxY
          ? _value.maxY
          : maxY // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ChartConfigModelImpl implements _ChartConfigModel {
  const _$ChartConfigModelImpl(
      {this.xAxisLabel,
      this.yAxisLabel,
      this.showLegend,
      this.showGrid,
      this.animate,
      this.dateFormat,
      this.minY,
      this.maxY});

  factory _$ChartConfigModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChartConfigModelImplFromJson(json);

  @override
  final String? xAxisLabel;
  @override
  final String? yAxisLabel;
  @override
  final bool? showLegend;
  @override
  final bool? showGrid;
  @override
  final bool? animate;
  @override
  final String? dateFormat;
  @override
  final double? minY;
  @override
  final double? maxY;

  @override
  String toString() {
    return 'ChartConfigModel(xAxisLabel: $xAxisLabel, yAxisLabel: $yAxisLabel, showLegend: $showLegend, showGrid: $showGrid, animate: $animate, dateFormat: $dateFormat, minY: $minY, maxY: $maxY)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChartConfigModelImpl &&
            (identical(other.xAxisLabel, xAxisLabel) ||
                other.xAxisLabel == xAxisLabel) &&
            (identical(other.yAxisLabel, yAxisLabel) ||
                other.yAxisLabel == yAxisLabel) &&
            (identical(other.showLegend, showLegend) ||
                other.showLegend == showLegend) &&
            (identical(other.showGrid, showGrid) ||
                other.showGrid == showGrid) &&
            (identical(other.animate, animate) || other.animate == animate) &&
            (identical(other.dateFormat, dateFormat) ||
                other.dateFormat == dateFormat) &&
            (identical(other.minY, minY) || other.minY == minY) &&
            (identical(other.maxY, maxY) || other.maxY == maxY));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, xAxisLabel, yAxisLabel,
      showLegend, showGrid, animate, dateFormat, minY, maxY);

  /// Create a copy of ChartConfigModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChartConfigModelImplCopyWith<_$ChartConfigModelImpl> get copyWith =>
      __$$ChartConfigModelImplCopyWithImpl<_$ChartConfigModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ChartConfigModelImplToJson(
      this,
    );
  }
}

abstract class _ChartConfigModel implements ChartConfigModel {
  const factory _ChartConfigModel(
      {final String? xAxisLabel,
      final String? yAxisLabel,
      final bool? showLegend,
      final bool? showGrid,
      final bool? animate,
      final String? dateFormat,
      final double? minY,
      final double? maxY}) = _$ChartConfigModelImpl;

  factory _ChartConfigModel.fromJson(Map<String, dynamic> json) =
      _$ChartConfigModelImpl.fromJson;

  @override
  String? get xAxisLabel;
  @override
  String? get yAxisLabel;
  @override
  bool? get showLegend;
  @override
  bool? get showGrid;
  @override
  bool? get animate;
  @override
  String? get dateFormat;
  @override
  double? get minY;
  @override
  double? get maxY;

  /// Create a copy of ChartConfigModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChartConfigModelImplCopyWith<_$ChartConfigModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

InsightSummaryModel _$InsightSummaryModelFromJson(Map<String, dynamic> json) {
  return _InsightSummaryModel.fromJson(json);
}

/// @nodoc
mixin _$InsightSummaryModel {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String? get evidence => throw _privateConstructorUsedError;
  String? get confidence => throw _privateConstructorUsedError;
  String? get period => throw _privateConstructorUsedError;

  /// Serializes this InsightSummaryModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of InsightSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $InsightSummaryModelCopyWith<InsightSummaryModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $InsightSummaryModelCopyWith<$Res> {
  factory $InsightSummaryModelCopyWith(
          InsightSummaryModel value, $Res Function(InsightSummaryModel) then) =
      _$InsightSummaryModelCopyWithImpl<$Res, InsightSummaryModel>;
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      String? evidence,
      String? confidence,
      String? period});
}

/// @nodoc
class _$InsightSummaryModelCopyWithImpl<$Res, $Val extends InsightSummaryModel>
    implements $InsightSummaryModelCopyWith<$Res> {
  _$InsightSummaryModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of InsightSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? evidence = freezed,
    Object? confidence = freezed,
    Object? period = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      evidence: freezed == evidence
          ? _value.evidence
          : evidence // ignore: cast_nullable_to_non_nullable
              as String?,
      confidence: freezed == confidence
          ? _value.confidence
          : confidence // ignore: cast_nullable_to_non_nullable
              as String?,
      period: freezed == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$InsightSummaryModelImplCopyWith<$Res>
    implements $InsightSummaryModelCopyWith<$Res> {
  factory _$$InsightSummaryModelImplCopyWith(_$InsightSummaryModelImpl value,
          $Res Function(_$InsightSummaryModelImpl) then) =
      __$$InsightSummaryModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      String? evidence,
      String? confidence,
      String? period});
}

/// @nodoc
class __$$InsightSummaryModelImplCopyWithImpl<$Res>
    extends _$InsightSummaryModelCopyWithImpl<$Res, _$InsightSummaryModelImpl>
    implements _$$InsightSummaryModelImplCopyWith<$Res> {
  __$$InsightSummaryModelImplCopyWithImpl(_$InsightSummaryModelImpl _value,
      $Res Function(_$InsightSummaryModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of InsightSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? evidence = freezed,
    Object? confidence = freezed,
    Object? period = freezed,
  }) {
    return _then(_$InsightSummaryModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      evidence: freezed == evidence
          ? _value.evidence
          : evidence // ignore: cast_nullable_to_non_nullable
              as String?,
      confidence: freezed == confidence
          ? _value.confidence
          : confidence // ignore: cast_nullable_to_non_nullable
              as String?,
      period: freezed == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$InsightSummaryModelImpl implements _InsightSummaryModel {
  const _$InsightSummaryModelImpl(
      {required this.id,
      required this.title,
      required this.description,
      this.evidence,
      this.confidence,
      this.period});

  factory _$InsightSummaryModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$InsightSummaryModelImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String description;
  @override
  final String? evidence;
  @override
  final String? confidence;
  @override
  final String? period;

  @override
  String toString() {
    return 'InsightSummaryModel(id: $id, title: $title, description: $description, evidence: $evidence, confidence: $confidence, period: $period)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$InsightSummaryModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.evidence, evidence) ||
                other.evidence == evidence) &&
            (identical(other.confidence, confidence) ||
                other.confidence == confidence) &&
            (identical(other.period, period) || other.period == period));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, title, description, evidence, confidence, period);

  /// Create a copy of InsightSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$InsightSummaryModelImplCopyWith<_$InsightSummaryModelImpl> get copyWith =>
      __$$InsightSummaryModelImplCopyWithImpl<_$InsightSummaryModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$InsightSummaryModelImplToJson(
      this,
    );
  }
}

abstract class _InsightSummaryModel implements InsightSummaryModel {
  const factory _InsightSummaryModel(
      {required final String id,
      required final String title,
      required final String description,
      final String? evidence,
      final String? confidence,
      final String? period}) = _$InsightSummaryModelImpl;

  factory _InsightSummaryModel.fromJson(Map<String, dynamic> json) =
      _$InsightSummaryModelImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get description;
  @override
  String? get evidence;
  @override
  String? get confidence;
  @override
  String? get period;

  /// Create a copy of InsightSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$InsightSummaryModelImplCopyWith<_$InsightSummaryModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

RecommendationSummaryModel _$RecommendationSummaryModelFromJson(
    Map<String, dynamic> json) {
  return _RecommendationSummaryModel.fromJson(json);
}

/// @nodoc
mixin _$RecommendationSummaryModel {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get priority => throw _privateConstructorUsedError;
  String? get successMetric => throw _privateConstructorUsedError;
  DateTime? get startDate => throw _privateConstructorUsedError;
  DateTime? get endDate => throw _privateConstructorUsedError;
  String? get status => throw _privateConstructorUsedError;

  /// Serializes this RecommendationSummaryModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RecommendationSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecommendationSummaryModelCopyWith<RecommendationSummaryModel>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecommendationSummaryModelCopyWith<$Res> {
  factory $RecommendationSummaryModelCopyWith(RecommendationSummaryModel value,
          $Res Function(RecommendationSummaryModel) then) =
      _$RecommendationSummaryModelCopyWithImpl<$Res,
          RecommendationSummaryModel>;
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      String priority,
      String? successMetric,
      DateTime? startDate,
      DateTime? endDate,
      String? status});
}

/// @nodoc
class _$RecommendationSummaryModelCopyWithImpl<$Res,
        $Val extends RecommendationSummaryModel>
    implements $RecommendationSummaryModelCopyWith<$Res> {
  _$RecommendationSummaryModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecommendationSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? priority = null,
    Object? successMetric = freezed,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? status = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as String,
      successMetric: freezed == successMetric
          ? _value.successMetric
          : successMetric // ignore: cast_nullable_to_non_nullable
              as String?,
      startDate: freezed == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endDate: freezed == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RecommendationSummaryModelImplCopyWith<$Res>
    implements $RecommendationSummaryModelCopyWith<$Res> {
  factory _$$RecommendationSummaryModelImplCopyWith(
          _$RecommendationSummaryModelImpl value,
          $Res Function(_$RecommendationSummaryModelImpl) then) =
      __$$RecommendationSummaryModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      String priority,
      String? successMetric,
      DateTime? startDate,
      DateTime? endDate,
      String? status});
}

/// @nodoc
class __$$RecommendationSummaryModelImplCopyWithImpl<$Res>
    extends _$RecommendationSummaryModelCopyWithImpl<$Res,
        _$RecommendationSummaryModelImpl>
    implements _$$RecommendationSummaryModelImplCopyWith<$Res> {
  __$$RecommendationSummaryModelImplCopyWithImpl(
      _$RecommendationSummaryModelImpl _value,
      $Res Function(_$RecommendationSummaryModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of RecommendationSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? priority = null,
    Object? successMetric = freezed,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? status = freezed,
  }) {
    return _then(_$RecommendationSummaryModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as String,
      successMetric: freezed == successMetric
          ? _value.successMetric
          : successMetric // ignore: cast_nullable_to_non_nullable
              as String?,
      startDate: freezed == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endDate: freezed == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RecommendationSummaryModelImpl implements _RecommendationSummaryModel {
  const _$RecommendationSummaryModelImpl(
      {required this.id,
      required this.title,
      required this.description,
      required this.priority,
      this.successMetric,
      this.startDate,
      this.endDate,
      this.status});

  factory _$RecommendationSummaryModelImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$RecommendationSummaryModelImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String description;
  @override
  final String priority;
  @override
  final String? successMetric;
  @override
  final DateTime? startDate;
  @override
  final DateTime? endDate;
  @override
  final String? status;

  @override
  String toString() {
    return 'RecommendationSummaryModel(id: $id, title: $title, description: $description, priority: $priority, successMetric: $successMetric, startDate: $startDate, endDate: $endDate, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecommendationSummaryModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.successMetric, successMetric) ||
                other.successMetric == successMetric) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.status, status) || other.status == status));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, title, description, priority,
      successMetric, startDate, endDate, status);

  /// Create a copy of RecommendationSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecommendationSummaryModelImplCopyWith<_$RecommendationSummaryModelImpl>
      get copyWith => __$$RecommendationSummaryModelImplCopyWithImpl<
          _$RecommendationSummaryModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RecommendationSummaryModelImplToJson(
      this,
    );
  }
}

abstract class _RecommendationSummaryModel
    implements RecommendationSummaryModel {
  const factory _RecommendationSummaryModel(
      {required final String id,
      required final String title,
      required final String description,
      required final String priority,
      final String? successMetric,
      final DateTime? startDate,
      final DateTime? endDate,
      final String? status}) = _$RecommendationSummaryModelImpl;

  factory _RecommendationSummaryModel.fromJson(Map<String, dynamic> json) =
      _$RecommendationSummaryModelImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get description;
  @override
  String get priority;
  @override
  String? get successMetric;
  @override
  DateTime? get startDate;
  @override
  DateTime? get endDate;
  @override
  String? get status;

  /// Create a copy of RecommendationSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecommendationSummaryModelImplCopyWith<_$RecommendationSummaryModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}

ReportVersionModel _$ReportVersionModelFromJson(Map<String, dynamic> json) {
  return _ReportVersionModel.fromJson(json);
}

/// @nodoc
mixin _$ReportVersionModel {
  String get id => throw _privateConstructorUsedError;
  String get reportId => throw _privateConstructorUsedError;
  int get versionNumber => throw _privateConstructorUsedError;
  ReportContentModel get reportContent => throw _privateConstructorUsedError;
  String get createdBy => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  String? get pdfFilePath => throw _privateConstructorUsedError;
  String? get revisionReason => throw _privateConstructorUsedError;

  /// Serializes this ReportVersionModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ReportVersionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ReportVersionModelCopyWith<ReportVersionModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReportVersionModelCopyWith<$Res> {
  factory $ReportVersionModelCopyWith(
          ReportVersionModel value, $Res Function(ReportVersionModel) then) =
      _$ReportVersionModelCopyWithImpl<$Res, ReportVersionModel>;
  @useResult
  $Res call(
      {String id,
      String reportId,
      int versionNumber,
      ReportContentModel reportContent,
      String createdBy,
      DateTime createdAt,
      String? pdfFilePath,
      String? revisionReason});

  $ReportContentModelCopyWith<$Res> get reportContent;
}

/// @nodoc
class _$ReportVersionModelCopyWithImpl<$Res, $Val extends ReportVersionModel>
    implements $ReportVersionModelCopyWith<$Res> {
  _$ReportVersionModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ReportVersionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? reportId = null,
    Object? versionNumber = null,
    Object? reportContent = null,
    Object? createdBy = null,
    Object? createdAt = null,
    Object? pdfFilePath = freezed,
    Object? revisionReason = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      reportId: null == reportId
          ? _value.reportId
          : reportId // ignore: cast_nullable_to_non_nullable
              as String,
      versionNumber: null == versionNumber
          ? _value.versionNumber
          : versionNumber // ignore: cast_nullable_to_non_nullable
              as int,
      reportContent: null == reportContent
          ? _value.reportContent
          : reportContent // ignore: cast_nullable_to_non_nullable
              as ReportContentModel,
      createdBy: null == createdBy
          ? _value.createdBy
          : createdBy // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      pdfFilePath: freezed == pdfFilePath
          ? _value.pdfFilePath
          : pdfFilePath // ignore: cast_nullable_to_non_nullable
              as String?,
      revisionReason: freezed == revisionReason
          ? _value.revisionReason
          : revisionReason // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of ReportVersionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ReportContentModelCopyWith<$Res> get reportContent {
    return $ReportContentModelCopyWith<$Res>(_value.reportContent, (value) {
      return _then(_value.copyWith(reportContent: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ReportVersionModelImplCopyWith<$Res>
    implements $ReportVersionModelCopyWith<$Res> {
  factory _$$ReportVersionModelImplCopyWith(_$ReportVersionModelImpl value,
          $Res Function(_$ReportVersionModelImpl) then) =
      __$$ReportVersionModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String reportId,
      int versionNumber,
      ReportContentModel reportContent,
      String createdBy,
      DateTime createdAt,
      String? pdfFilePath,
      String? revisionReason});

  @override
  $ReportContentModelCopyWith<$Res> get reportContent;
}

/// @nodoc
class __$$ReportVersionModelImplCopyWithImpl<$Res>
    extends _$ReportVersionModelCopyWithImpl<$Res, _$ReportVersionModelImpl>
    implements _$$ReportVersionModelImplCopyWith<$Res> {
  __$$ReportVersionModelImplCopyWithImpl(_$ReportVersionModelImpl _value,
      $Res Function(_$ReportVersionModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ReportVersionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? reportId = null,
    Object? versionNumber = null,
    Object? reportContent = null,
    Object? createdBy = null,
    Object? createdAt = null,
    Object? pdfFilePath = freezed,
    Object? revisionReason = freezed,
  }) {
    return _then(_$ReportVersionModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      reportId: null == reportId
          ? _value.reportId
          : reportId // ignore: cast_nullable_to_non_nullable
              as String,
      versionNumber: null == versionNumber
          ? _value.versionNumber
          : versionNumber // ignore: cast_nullable_to_non_nullable
              as int,
      reportContent: null == reportContent
          ? _value.reportContent
          : reportContent // ignore: cast_nullable_to_non_nullable
              as ReportContentModel,
      createdBy: null == createdBy
          ? _value.createdBy
          : createdBy // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      pdfFilePath: freezed == pdfFilePath
          ? _value.pdfFilePath
          : pdfFilePath // ignore: cast_nullable_to_non_nullable
              as String?,
      revisionReason: freezed == revisionReason
          ? _value.revisionReason
          : revisionReason // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ReportVersionModelImpl implements _ReportVersionModel {
  const _$ReportVersionModelImpl(
      {required this.id,
      required this.reportId,
      required this.versionNumber,
      required this.reportContent,
      required this.createdBy,
      required this.createdAt,
      this.pdfFilePath,
      this.revisionReason});

  factory _$ReportVersionModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ReportVersionModelImplFromJson(json);

  @override
  final String id;
  @override
  final String reportId;
  @override
  final int versionNumber;
  @override
  final ReportContentModel reportContent;
  @override
  final String createdBy;
  @override
  final DateTime createdAt;
  @override
  final String? pdfFilePath;
  @override
  final String? revisionReason;

  @override
  String toString() {
    return 'ReportVersionModel(id: $id, reportId: $reportId, versionNumber: $versionNumber, reportContent: $reportContent, createdBy: $createdBy, createdAt: $createdAt, pdfFilePath: $pdfFilePath, revisionReason: $revisionReason)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReportVersionModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.reportId, reportId) ||
                other.reportId == reportId) &&
            (identical(other.versionNumber, versionNumber) ||
                other.versionNumber == versionNumber) &&
            (identical(other.reportContent, reportContent) ||
                other.reportContent == reportContent) &&
            (identical(other.createdBy, createdBy) ||
                other.createdBy == createdBy) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.pdfFilePath, pdfFilePath) ||
                other.pdfFilePath == pdfFilePath) &&
            (identical(other.revisionReason, revisionReason) ||
                other.revisionReason == revisionReason));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, reportId, versionNumber,
      reportContent, createdBy, createdAt, pdfFilePath, revisionReason);

  /// Create a copy of ReportVersionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReportVersionModelImplCopyWith<_$ReportVersionModelImpl> get copyWith =>
      __$$ReportVersionModelImplCopyWithImpl<_$ReportVersionModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ReportVersionModelImplToJson(
      this,
    );
  }
}

abstract class _ReportVersionModel implements ReportVersionModel {
  const factory _ReportVersionModel(
      {required final String id,
      required final String reportId,
      required final int versionNumber,
      required final ReportContentModel reportContent,
      required final String createdBy,
      required final DateTime createdAt,
      final String? pdfFilePath,
      final String? revisionReason}) = _$ReportVersionModelImpl;

  factory _ReportVersionModel.fromJson(Map<String, dynamic> json) =
      _$ReportVersionModelImpl.fromJson;

  @override
  String get id;
  @override
  String get reportId;
  @override
  int get versionNumber;
  @override
  ReportContentModel get reportContent;
  @override
  String get createdBy;
  @override
  DateTime get createdAt;
  @override
  String? get pdfFilePath;
  @override
  String? get revisionReason;

  /// Create a copy of ReportVersionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReportVersionModelImplCopyWith<_$ReportVersionModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
