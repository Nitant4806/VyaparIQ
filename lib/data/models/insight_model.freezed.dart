// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'insight_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

InsightModel _$InsightModelFromJson(Map<String, dynamic> json) {
  return _InsightModel.fromJson(json);
}

/// @nodoc
mixin _$InsightModel {
  String get id => throw _privateConstructorUsedError;
  String get businessId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  String? get reportId => throw _privateConstructorUsedError;
  Map<String, dynamic>? get evidence => throw _privateConstructorUsedError;
  String? get confidence => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String? get createdBy => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this InsightModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of InsightModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $InsightModelCopyWith<InsightModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $InsightModelCopyWith<$Res> {
  factory $InsightModelCopyWith(
          InsightModel value, $Res Function(InsightModel) then) =
      _$InsightModelCopyWithImpl<$Res, InsightModel>;
  @useResult
  $Res call(
      {String id,
      String businessId,
      String title,
      String description,
      DateTime createdAt,
      String? reportId,
      Map<String, dynamic>? evidence,
      String? confidence,
      String status,
      String? createdBy,
      DateTime? updatedAt});
}

/// @nodoc
class _$InsightModelCopyWithImpl<$Res, $Val extends InsightModel>
    implements $InsightModelCopyWith<$Res> {
  _$InsightModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of InsightModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? title = null,
    Object? description = null,
    Object? createdAt = null,
    Object? reportId = freezed,
    Object? evidence = freezed,
    Object? confidence = freezed,
    Object? status = null,
    Object? createdBy = freezed,
    Object? updatedAt = freezed,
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
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      reportId: freezed == reportId
          ? _value.reportId
          : reportId // ignore: cast_nullable_to_non_nullable
              as String?,
      evidence: freezed == evidence
          ? _value.evidence
          : evidence // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      confidence: freezed == confidence
          ? _value.confidence
          : confidence // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      createdBy: freezed == createdBy
          ? _value.createdBy
          : createdBy // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$InsightModelImplCopyWith<$Res>
    implements $InsightModelCopyWith<$Res> {
  factory _$$InsightModelImplCopyWith(
          _$InsightModelImpl value, $Res Function(_$InsightModelImpl) then) =
      __$$InsightModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String businessId,
      String title,
      String description,
      DateTime createdAt,
      String? reportId,
      Map<String, dynamic>? evidence,
      String? confidence,
      String status,
      String? createdBy,
      DateTime? updatedAt});
}

/// @nodoc
class __$$InsightModelImplCopyWithImpl<$Res>
    extends _$InsightModelCopyWithImpl<$Res, _$InsightModelImpl>
    implements _$$InsightModelImplCopyWith<$Res> {
  __$$InsightModelImplCopyWithImpl(
      _$InsightModelImpl _value, $Res Function(_$InsightModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of InsightModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? title = null,
    Object? description = null,
    Object? createdAt = null,
    Object? reportId = freezed,
    Object? evidence = freezed,
    Object? confidence = freezed,
    Object? status = null,
    Object? createdBy = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(_$InsightModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      businessId: null == businessId
          ? _value.businessId
          : businessId // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      reportId: freezed == reportId
          ? _value.reportId
          : reportId // ignore: cast_nullable_to_non_nullable
              as String?,
      evidence: freezed == evidence
          ? _value._evidence
          : evidence // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      confidence: freezed == confidence
          ? _value.confidence
          : confidence // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      createdBy: freezed == createdBy
          ? _value.createdBy
          : createdBy // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$InsightModelImpl implements _InsightModel {
  const _$InsightModelImpl(
      {required this.id,
      required this.businessId,
      required this.title,
      required this.description,
      required this.createdAt,
      this.reportId,
      final Map<String, dynamic>? evidence,
      this.confidence,
      this.status = 'pending',
      this.createdBy,
      this.updatedAt})
      : _evidence = evidence;

  factory _$InsightModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$InsightModelImplFromJson(json);

  @override
  final String id;
  @override
  final String businessId;
  @override
  final String title;
  @override
  final String description;
  @override
  final DateTime createdAt;
  @override
  final String? reportId;
  final Map<String, dynamic>? _evidence;
  @override
  Map<String, dynamic>? get evidence {
    final value = _evidence;
    if (value == null) return null;
    if (_evidence is EqualUnmodifiableMapView) return _evidence;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  final String? confidence;
  @override
  @JsonKey()
  final String status;
  @override
  final String? createdBy;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'InsightModel(id: $id, businessId: $businessId, title: $title, description: $description, createdAt: $createdAt, reportId: $reportId, evidence: $evidence, confidence: $confidence, status: $status, createdBy: $createdBy, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$InsightModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.businessId, businessId) ||
                other.businessId == businessId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.reportId, reportId) ||
                other.reportId == reportId) &&
            const DeepCollectionEquality().equals(other._evidence, _evidence) &&
            (identical(other.confidence, confidence) ||
                other.confidence == confidence) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.createdBy, createdBy) ||
                other.createdBy == createdBy) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      businessId,
      title,
      description,
      createdAt,
      reportId,
      const DeepCollectionEquality().hash(_evidence),
      confidence,
      status,
      createdBy,
      updatedAt);

  /// Create a copy of InsightModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$InsightModelImplCopyWith<_$InsightModelImpl> get copyWith =>
      __$$InsightModelImplCopyWithImpl<_$InsightModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$InsightModelImplToJson(
      this,
    );
  }
}

abstract class _InsightModel implements InsightModel {
  const factory _InsightModel(
      {required final String id,
      required final String businessId,
      required final String title,
      required final String description,
      required final DateTime createdAt,
      final String? reportId,
      final Map<String, dynamic>? evidence,
      final String? confidence,
      final String status,
      final String? createdBy,
      final DateTime? updatedAt}) = _$InsightModelImpl;

  factory _InsightModel.fromJson(Map<String, dynamic> json) =
      _$InsightModelImpl.fromJson;

  @override
  String get id;
  @override
  String get businessId;
  @override
  String get title;
  @override
  String get description;
  @override
  DateTime get createdAt;
  @override
  String? get reportId;
  @override
  Map<String, dynamic>? get evidence;
  @override
  String? get confidence;
  @override
  String get status;
  @override
  String? get createdBy;
  @override
  DateTime? get updatedAt;

  /// Create a copy of InsightModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$InsightModelImplCopyWith<_$InsightModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

RecommendationModel _$RecommendationModelFromJson(Map<String, dynamic> json) {
  return _RecommendationModel.fromJson(json);
}

/// @nodoc
mixin _$RecommendationModel {
  String get id => throw _privateConstructorUsedError;
  String get businessId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  String? get reportId => throw _privateConstructorUsedError;
  String? get businessProblem => throw _privateConstructorUsedError;
  String? get proposedAction => throw _privateConstructorUsedError;
  String? get expectedOutcome => throw _privateConstructorUsedError;
  String? get priority => throw _privateConstructorUsedError;
  String? get successMetric => throw _privateConstructorUsedError;
  DateTime? get startDate => throw _privateConstructorUsedError;
  DateTime? get endDate => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String? get outcome => throw _privateConstructorUsedError;
  String? get createdBy => throw _privateConstructorUsedError;

  /// Serializes this RecommendationModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RecommendationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecommendationModelCopyWith<RecommendationModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecommendationModelCopyWith<$Res> {
  factory $RecommendationModelCopyWith(
          RecommendationModel value, $Res Function(RecommendationModel) then) =
      _$RecommendationModelCopyWithImpl<$Res, RecommendationModel>;
  @useResult
  $Res call(
      {String id,
      String businessId,
      String title,
      String description,
      DateTime createdAt,
      DateTime updatedAt,
      String? reportId,
      String? businessProblem,
      String? proposedAction,
      String? expectedOutcome,
      String? priority,
      String? successMetric,
      DateTime? startDate,
      DateTime? endDate,
      String status,
      String? outcome,
      String? createdBy});
}

/// @nodoc
class _$RecommendationModelCopyWithImpl<$Res, $Val extends RecommendationModel>
    implements $RecommendationModelCopyWith<$Res> {
  _$RecommendationModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecommendationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? title = null,
    Object? description = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? reportId = freezed,
    Object? businessProblem = freezed,
    Object? proposedAction = freezed,
    Object? expectedOutcome = freezed,
    Object? priority = freezed,
    Object? successMetric = freezed,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? status = null,
    Object? outcome = freezed,
    Object? createdBy = freezed,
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
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      reportId: freezed == reportId
          ? _value.reportId
          : reportId // ignore: cast_nullable_to_non_nullable
              as String?,
      businessProblem: freezed == businessProblem
          ? _value.businessProblem
          : businessProblem // ignore: cast_nullable_to_non_nullable
              as String?,
      proposedAction: freezed == proposedAction
          ? _value.proposedAction
          : proposedAction // ignore: cast_nullable_to_non_nullable
              as String?,
      expectedOutcome: freezed == expectedOutcome
          ? _value.expectedOutcome
          : expectedOutcome // ignore: cast_nullable_to_non_nullable
              as String?,
      priority: freezed == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as String?,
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
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      outcome: freezed == outcome
          ? _value.outcome
          : outcome // ignore: cast_nullable_to_non_nullable
              as String?,
      createdBy: freezed == createdBy
          ? _value.createdBy
          : createdBy // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RecommendationModelImplCopyWith<$Res>
    implements $RecommendationModelCopyWith<$Res> {
  factory _$$RecommendationModelImplCopyWith(_$RecommendationModelImpl value,
          $Res Function(_$RecommendationModelImpl) then) =
      __$$RecommendationModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String businessId,
      String title,
      String description,
      DateTime createdAt,
      DateTime updatedAt,
      String? reportId,
      String? businessProblem,
      String? proposedAction,
      String? expectedOutcome,
      String? priority,
      String? successMetric,
      DateTime? startDate,
      DateTime? endDate,
      String status,
      String? outcome,
      String? createdBy});
}

/// @nodoc
class __$$RecommendationModelImplCopyWithImpl<$Res>
    extends _$RecommendationModelCopyWithImpl<$Res, _$RecommendationModelImpl>
    implements _$$RecommendationModelImplCopyWith<$Res> {
  __$$RecommendationModelImplCopyWithImpl(_$RecommendationModelImpl _value,
      $Res Function(_$RecommendationModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of RecommendationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? title = null,
    Object? description = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? reportId = freezed,
    Object? businessProblem = freezed,
    Object? proposedAction = freezed,
    Object? expectedOutcome = freezed,
    Object? priority = freezed,
    Object? successMetric = freezed,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? status = null,
    Object? outcome = freezed,
    Object? createdBy = freezed,
  }) {
    return _then(_$RecommendationModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      businessId: null == businessId
          ? _value.businessId
          : businessId // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      reportId: freezed == reportId
          ? _value.reportId
          : reportId // ignore: cast_nullable_to_non_nullable
              as String?,
      businessProblem: freezed == businessProblem
          ? _value.businessProblem
          : businessProblem // ignore: cast_nullable_to_non_nullable
              as String?,
      proposedAction: freezed == proposedAction
          ? _value.proposedAction
          : proposedAction // ignore: cast_nullable_to_non_nullable
              as String?,
      expectedOutcome: freezed == expectedOutcome
          ? _value.expectedOutcome
          : expectedOutcome // ignore: cast_nullable_to_non_nullable
              as String?,
      priority: freezed == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as String?,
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
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      outcome: freezed == outcome
          ? _value.outcome
          : outcome // ignore: cast_nullable_to_non_nullable
              as String?,
      createdBy: freezed == createdBy
          ? _value.createdBy
          : createdBy // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RecommendationModelImpl implements _RecommendationModel {
  const _$RecommendationModelImpl(
      {required this.id,
      required this.businessId,
      required this.title,
      required this.description,
      required this.createdAt,
      required this.updatedAt,
      this.reportId,
      this.businessProblem,
      this.proposedAction,
      this.expectedOutcome,
      this.priority,
      this.successMetric,
      this.startDate,
      this.endDate,
      this.status = 'proposed',
      this.outcome,
      this.createdBy});

  factory _$RecommendationModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$RecommendationModelImplFromJson(json);

  @override
  final String id;
  @override
  final String businessId;
  @override
  final String title;
  @override
  final String description;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final String? reportId;
  @override
  final String? businessProblem;
  @override
  final String? proposedAction;
  @override
  final String? expectedOutcome;
  @override
  final String? priority;
  @override
  final String? successMetric;
  @override
  final DateTime? startDate;
  @override
  final DateTime? endDate;
  @override
  @JsonKey()
  final String status;
  @override
  final String? outcome;
  @override
  final String? createdBy;

  @override
  String toString() {
    return 'RecommendationModel(id: $id, businessId: $businessId, title: $title, description: $description, createdAt: $createdAt, updatedAt: $updatedAt, reportId: $reportId, businessProblem: $businessProblem, proposedAction: $proposedAction, expectedOutcome: $expectedOutcome, priority: $priority, successMetric: $successMetric, startDate: $startDate, endDate: $endDate, status: $status, outcome: $outcome, createdBy: $createdBy)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecommendationModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.businessId, businessId) ||
                other.businessId == businessId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.reportId, reportId) ||
                other.reportId == reportId) &&
            (identical(other.businessProblem, businessProblem) ||
                other.businessProblem == businessProblem) &&
            (identical(other.proposedAction, proposedAction) ||
                other.proposedAction == proposedAction) &&
            (identical(other.expectedOutcome, expectedOutcome) ||
                other.expectedOutcome == expectedOutcome) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.successMetric, successMetric) ||
                other.successMetric == successMetric) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.outcome, outcome) || other.outcome == outcome) &&
            (identical(other.createdBy, createdBy) ||
                other.createdBy == createdBy));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      businessId,
      title,
      description,
      createdAt,
      updatedAt,
      reportId,
      businessProblem,
      proposedAction,
      expectedOutcome,
      priority,
      successMetric,
      startDate,
      endDate,
      status,
      outcome,
      createdBy);

  /// Create a copy of RecommendationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecommendationModelImplCopyWith<_$RecommendationModelImpl> get copyWith =>
      __$$RecommendationModelImplCopyWithImpl<_$RecommendationModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RecommendationModelImplToJson(
      this,
    );
  }
}

abstract class _RecommendationModel implements RecommendationModel {
  const factory _RecommendationModel(
      {required final String id,
      required final String businessId,
      required final String title,
      required final String description,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final String? reportId,
      final String? businessProblem,
      final String? proposedAction,
      final String? expectedOutcome,
      final String? priority,
      final String? successMetric,
      final DateTime? startDate,
      final DateTime? endDate,
      final String status,
      final String? outcome,
      final String? createdBy}) = _$RecommendationModelImpl;

  factory _RecommendationModel.fromJson(Map<String, dynamic> json) =
      _$RecommendationModelImpl.fromJson;

  @override
  String get id;
  @override
  String get businessId;
  @override
  String get title;
  @override
  String get description;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  String? get reportId;
  @override
  String? get businessProblem;
  @override
  String? get proposedAction;
  @override
  String? get expectedOutcome;
  @override
  String? get priority;
  @override
  String? get successMetric;
  @override
  DateTime? get startDate;
  @override
  DateTime? get endDate;
  @override
  String get status;
  @override
  String? get outcome;
  @override
  String? get createdBy;

  /// Create a copy of RecommendationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecommendationModelImplCopyWith<_$RecommendationModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
