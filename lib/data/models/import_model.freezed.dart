// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'import_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DataImportModel _$DataImportModelFromJson(Map<String, dynamic> json) {
  return _DataImportModel.fromJson(json);
}

/// @nodoc
mixin _$DataImportModel {
  String get id => throw _privateConstructorUsedError;
  String get businessId => throw _privateConstructorUsedError;
  String get uploadedBy => throw _privateConstructorUsedError;
  String get fileName => throw _privateConstructorUsedError;
  String get filePath => throw _privateConstructorUsedError;
  String get importType => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  int get rowCount => throw _privateConstructorUsedError;
  int get successCount => throw _privateConstructorUsedError;
  int get errorCount => throw _privateConstructorUsedError;
  int get warningCount => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  Map<String, dynamic>? get importMetadata =>
      throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;

  /// Serializes this DataImportModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DataImportModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DataImportModelCopyWith<DataImportModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DataImportModelCopyWith<$Res> {
  factory $DataImportModelCopyWith(
          DataImportModel value, $Res Function(DataImportModel) then) =
      _$DataImportModelCopyWithImpl<$Res, DataImportModel>;
  @useResult
  $Res call(
      {String id,
      String businessId,
      String uploadedBy,
      String fileName,
      String filePath,
      String importType,
      DateTime createdAt,
      int rowCount,
      int successCount,
      int errorCount,
      int warningCount,
      String status,
      Map<String, dynamic>? importMetadata,
      DateTime? completedAt});
}

/// @nodoc
class _$DataImportModelCopyWithImpl<$Res, $Val extends DataImportModel>
    implements $DataImportModelCopyWith<$Res> {
  _$DataImportModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DataImportModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? uploadedBy = null,
    Object? fileName = null,
    Object? filePath = null,
    Object? importType = null,
    Object? createdAt = null,
    Object? rowCount = null,
    Object? successCount = null,
    Object? errorCount = null,
    Object? warningCount = null,
    Object? status = null,
    Object? importMetadata = freezed,
    Object? completedAt = freezed,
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
      uploadedBy: null == uploadedBy
          ? _value.uploadedBy
          : uploadedBy // ignore: cast_nullable_to_non_nullable
              as String,
      fileName: null == fileName
          ? _value.fileName
          : fileName // ignore: cast_nullable_to_non_nullable
              as String,
      filePath: null == filePath
          ? _value.filePath
          : filePath // ignore: cast_nullable_to_non_nullable
              as String,
      importType: null == importType
          ? _value.importType
          : importType // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      rowCount: null == rowCount
          ? _value.rowCount
          : rowCount // ignore: cast_nullable_to_non_nullable
              as int,
      successCount: null == successCount
          ? _value.successCount
          : successCount // ignore: cast_nullable_to_non_nullable
              as int,
      errorCount: null == errorCount
          ? _value.errorCount
          : errorCount // ignore: cast_nullable_to_non_nullable
              as int,
      warningCount: null == warningCount
          ? _value.warningCount
          : warningCount // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      importMetadata: freezed == importMetadata
          ? _value.importMetadata
          : importMetadata // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DataImportModelImplCopyWith<$Res>
    implements $DataImportModelCopyWith<$Res> {
  factory _$$DataImportModelImplCopyWith(_$DataImportModelImpl value,
          $Res Function(_$DataImportModelImpl) then) =
      __$$DataImportModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String businessId,
      String uploadedBy,
      String fileName,
      String filePath,
      String importType,
      DateTime createdAt,
      int rowCount,
      int successCount,
      int errorCount,
      int warningCount,
      String status,
      Map<String, dynamic>? importMetadata,
      DateTime? completedAt});
}

/// @nodoc
class __$$DataImportModelImplCopyWithImpl<$Res>
    extends _$DataImportModelCopyWithImpl<$Res, _$DataImportModelImpl>
    implements _$$DataImportModelImplCopyWith<$Res> {
  __$$DataImportModelImplCopyWithImpl(
      _$DataImportModelImpl _value, $Res Function(_$DataImportModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of DataImportModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? uploadedBy = null,
    Object? fileName = null,
    Object? filePath = null,
    Object? importType = null,
    Object? createdAt = null,
    Object? rowCount = null,
    Object? successCount = null,
    Object? errorCount = null,
    Object? warningCount = null,
    Object? status = null,
    Object? importMetadata = freezed,
    Object? completedAt = freezed,
  }) {
    return _then(_$DataImportModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      businessId: null == businessId
          ? _value.businessId
          : businessId // ignore: cast_nullable_to_non_nullable
              as String,
      uploadedBy: null == uploadedBy
          ? _value.uploadedBy
          : uploadedBy // ignore: cast_nullable_to_non_nullable
              as String,
      fileName: null == fileName
          ? _value.fileName
          : fileName // ignore: cast_nullable_to_non_nullable
              as String,
      filePath: null == filePath
          ? _value.filePath
          : filePath // ignore: cast_nullable_to_non_nullable
              as String,
      importType: null == importType
          ? _value.importType
          : importType // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      rowCount: null == rowCount
          ? _value.rowCount
          : rowCount // ignore: cast_nullable_to_non_nullable
              as int,
      successCount: null == successCount
          ? _value.successCount
          : successCount // ignore: cast_nullable_to_non_nullable
              as int,
      errorCount: null == errorCount
          ? _value.errorCount
          : errorCount // ignore: cast_nullable_to_non_nullable
              as int,
      warningCount: null == warningCount
          ? _value.warningCount
          : warningCount // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      importMetadata: freezed == importMetadata
          ? _value._importMetadata
          : importMetadata // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DataImportModelImpl implements _DataImportModel {
  const _$DataImportModelImpl(
      {required this.id,
      required this.businessId,
      required this.uploadedBy,
      required this.fileName,
      required this.filePath,
      required this.importType,
      required this.createdAt,
      this.rowCount = 0,
      this.successCount = 0,
      this.errorCount = 0,
      this.warningCount = 0,
      this.status = 'pending',
      final Map<String, dynamic>? importMetadata,
      this.completedAt})
      : _importMetadata = importMetadata;

  factory _$DataImportModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$DataImportModelImplFromJson(json);

  @override
  final String id;
  @override
  final String businessId;
  @override
  final String uploadedBy;
  @override
  final String fileName;
  @override
  final String filePath;
  @override
  final String importType;
  @override
  final DateTime createdAt;
  @override
  @JsonKey()
  final int rowCount;
  @override
  @JsonKey()
  final int successCount;
  @override
  @JsonKey()
  final int errorCount;
  @override
  @JsonKey()
  final int warningCount;
  @override
  @JsonKey()
  final String status;
  final Map<String, dynamic>? _importMetadata;
  @override
  Map<String, dynamic>? get importMetadata {
    final value = _importMetadata;
    if (value == null) return null;
    if (_importMetadata is EqualUnmodifiableMapView) return _importMetadata;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  final DateTime? completedAt;

  @override
  String toString() {
    return 'DataImportModel(id: $id, businessId: $businessId, uploadedBy: $uploadedBy, fileName: $fileName, filePath: $filePath, importType: $importType, createdAt: $createdAt, rowCount: $rowCount, successCount: $successCount, errorCount: $errorCount, warningCount: $warningCount, status: $status, importMetadata: $importMetadata, completedAt: $completedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataImportModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.businessId, businessId) ||
                other.businessId == businessId) &&
            (identical(other.uploadedBy, uploadedBy) ||
                other.uploadedBy == uploadedBy) &&
            (identical(other.fileName, fileName) ||
                other.fileName == fileName) &&
            (identical(other.filePath, filePath) ||
                other.filePath == filePath) &&
            (identical(other.importType, importType) ||
                other.importType == importType) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.rowCount, rowCount) ||
                other.rowCount == rowCount) &&
            (identical(other.successCount, successCount) ||
                other.successCount == successCount) &&
            (identical(other.errorCount, errorCount) ||
                other.errorCount == errorCount) &&
            (identical(other.warningCount, warningCount) ||
                other.warningCount == warningCount) &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality()
                .equals(other._importMetadata, _importMetadata) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      businessId,
      uploadedBy,
      fileName,
      filePath,
      importType,
      createdAt,
      rowCount,
      successCount,
      errorCount,
      warningCount,
      status,
      const DeepCollectionEquality().hash(_importMetadata),
      completedAt);

  /// Create a copy of DataImportModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DataImportModelImplCopyWith<_$DataImportModelImpl> get copyWith =>
      __$$DataImportModelImplCopyWithImpl<_$DataImportModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DataImportModelImplToJson(
      this,
    );
  }
}

abstract class _DataImportModel implements DataImportModel {
  const factory _DataImportModel(
      {required final String id,
      required final String businessId,
      required final String uploadedBy,
      required final String fileName,
      required final String filePath,
      required final String importType,
      required final DateTime createdAt,
      final int rowCount,
      final int successCount,
      final int errorCount,
      final int warningCount,
      final String status,
      final Map<String, dynamic>? importMetadata,
      final DateTime? completedAt}) = _$DataImportModelImpl;

  factory _DataImportModel.fromJson(Map<String, dynamic> json) =
      _$DataImportModelImpl.fromJson;

  @override
  String get id;
  @override
  String get businessId;
  @override
  String get uploadedBy;
  @override
  String get fileName;
  @override
  String get filePath;
  @override
  String get importType;
  @override
  DateTime get createdAt;
  @override
  int get rowCount;
  @override
  int get successCount;
  @override
  int get errorCount;
  @override
  int get warningCount;
  @override
  String get status;
  @override
  Map<String, dynamic>? get importMetadata;
  @override
  DateTime? get completedAt;

  /// Create a copy of DataImportModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DataImportModelImplCopyWith<_$DataImportModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ImportPreviewModel _$ImportPreviewModelFromJson(Map<String, dynamic> json) {
  return _ImportPreviewModel.fromJson(json);
}

/// @nodoc
mixin _$ImportPreviewModel {
  List<String> get headers => throw _privateConstructorUsedError;
  List<Map<String, dynamic>> get rows => throw _privateConstructorUsedError;
  int get totalRows => throw _privateConstructorUsedError;
  Map<String, String> get suggestedMapping =>
      throw _privateConstructorUsedError;
  List<ValidationErrorModel> get errors => throw _privateConstructorUsedError;
  List<ValidationWarningModel> get warnings =>
      throw _privateConstructorUsedError;

  /// Serializes this ImportPreviewModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ImportPreviewModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ImportPreviewModelCopyWith<ImportPreviewModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ImportPreviewModelCopyWith<$Res> {
  factory $ImportPreviewModelCopyWith(
          ImportPreviewModel value, $Res Function(ImportPreviewModel) then) =
      _$ImportPreviewModelCopyWithImpl<$Res, ImportPreviewModel>;
  @useResult
  $Res call(
      {List<String> headers,
      List<Map<String, dynamic>> rows,
      int totalRows,
      Map<String, String> suggestedMapping,
      List<ValidationErrorModel> errors,
      List<ValidationWarningModel> warnings});
}

/// @nodoc
class _$ImportPreviewModelCopyWithImpl<$Res, $Val extends ImportPreviewModel>
    implements $ImportPreviewModelCopyWith<$Res> {
  _$ImportPreviewModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ImportPreviewModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? headers = null,
    Object? rows = null,
    Object? totalRows = null,
    Object? suggestedMapping = null,
    Object? errors = null,
    Object? warnings = null,
  }) {
    return _then(_value.copyWith(
      headers: null == headers
          ? _value.headers
          : headers // ignore: cast_nullable_to_non_nullable
              as List<String>,
      rows: null == rows
          ? _value.rows
          : rows // ignore: cast_nullable_to_non_nullable
              as List<Map<String, dynamic>>,
      totalRows: null == totalRows
          ? _value.totalRows
          : totalRows // ignore: cast_nullable_to_non_nullable
              as int,
      suggestedMapping: null == suggestedMapping
          ? _value.suggestedMapping
          : suggestedMapping // ignore: cast_nullable_to_non_nullable
              as Map<String, String>,
      errors: null == errors
          ? _value.errors
          : errors // ignore: cast_nullable_to_non_nullable
              as List<ValidationErrorModel>,
      warnings: null == warnings
          ? _value.warnings
          : warnings // ignore: cast_nullable_to_non_nullable
              as List<ValidationWarningModel>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ImportPreviewModelImplCopyWith<$Res>
    implements $ImportPreviewModelCopyWith<$Res> {
  factory _$$ImportPreviewModelImplCopyWith(_$ImportPreviewModelImpl value,
          $Res Function(_$ImportPreviewModelImpl) then) =
      __$$ImportPreviewModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<String> headers,
      List<Map<String, dynamic>> rows,
      int totalRows,
      Map<String, String> suggestedMapping,
      List<ValidationErrorModel> errors,
      List<ValidationWarningModel> warnings});
}

/// @nodoc
class __$$ImportPreviewModelImplCopyWithImpl<$Res>
    extends _$ImportPreviewModelCopyWithImpl<$Res, _$ImportPreviewModelImpl>
    implements _$$ImportPreviewModelImplCopyWith<$Res> {
  __$$ImportPreviewModelImplCopyWithImpl(_$ImportPreviewModelImpl _value,
      $Res Function(_$ImportPreviewModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ImportPreviewModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? headers = null,
    Object? rows = null,
    Object? totalRows = null,
    Object? suggestedMapping = null,
    Object? errors = null,
    Object? warnings = null,
  }) {
    return _then(_$ImportPreviewModelImpl(
      headers: null == headers
          ? _value._headers
          : headers // ignore: cast_nullable_to_non_nullable
              as List<String>,
      rows: null == rows
          ? _value._rows
          : rows // ignore: cast_nullable_to_non_nullable
              as List<Map<String, dynamic>>,
      totalRows: null == totalRows
          ? _value.totalRows
          : totalRows // ignore: cast_nullable_to_non_nullable
              as int,
      suggestedMapping: null == suggestedMapping
          ? _value._suggestedMapping
          : suggestedMapping // ignore: cast_nullable_to_non_nullable
              as Map<String, String>,
      errors: null == errors
          ? _value._errors
          : errors // ignore: cast_nullable_to_non_nullable
              as List<ValidationErrorModel>,
      warnings: null == warnings
          ? _value._warnings
          : warnings // ignore: cast_nullable_to_non_nullable
              as List<ValidationWarningModel>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ImportPreviewModelImpl implements _ImportPreviewModel {
  const _$ImportPreviewModelImpl(
      {required final List<String> headers,
      required final List<Map<String, dynamic>> rows,
      required this.totalRows,
      required final Map<String, String> suggestedMapping,
      required final List<ValidationErrorModel> errors,
      required final List<ValidationWarningModel> warnings})
      : _headers = headers,
        _rows = rows,
        _suggestedMapping = suggestedMapping,
        _errors = errors,
        _warnings = warnings;

  factory _$ImportPreviewModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ImportPreviewModelImplFromJson(json);

  final List<String> _headers;
  @override
  List<String> get headers {
    if (_headers is EqualUnmodifiableListView) return _headers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_headers);
  }

  final List<Map<String, dynamic>> _rows;
  @override
  List<Map<String, dynamic>> get rows {
    if (_rows is EqualUnmodifiableListView) return _rows;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_rows);
  }

  @override
  final int totalRows;
  final Map<String, String> _suggestedMapping;
  @override
  Map<String, String> get suggestedMapping {
    if (_suggestedMapping is EqualUnmodifiableMapView) return _suggestedMapping;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_suggestedMapping);
  }

  final List<ValidationErrorModel> _errors;
  @override
  List<ValidationErrorModel> get errors {
    if (_errors is EqualUnmodifiableListView) return _errors;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_errors);
  }

  final List<ValidationWarningModel> _warnings;
  @override
  List<ValidationWarningModel> get warnings {
    if (_warnings is EqualUnmodifiableListView) return _warnings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_warnings);
  }

  @override
  String toString() {
    return 'ImportPreviewModel(headers: $headers, rows: $rows, totalRows: $totalRows, suggestedMapping: $suggestedMapping, errors: $errors, warnings: $warnings)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ImportPreviewModelImpl &&
            const DeepCollectionEquality().equals(other._headers, _headers) &&
            const DeepCollectionEquality().equals(other._rows, _rows) &&
            (identical(other.totalRows, totalRows) ||
                other.totalRows == totalRows) &&
            const DeepCollectionEquality()
                .equals(other._suggestedMapping, _suggestedMapping) &&
            const DeepCollectionEquality().equals(other._errors, _errors) &&
            const DeepCollectionEquality().equals(other._warnings, _warnings));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_headers),
      const DeepCollectionEquality().hash(_rows),
      totalRows,
      const DeepCollectionEquality().hash(_suggestedMapping),
      const DeepCollectionEquality().hash(_errors),
      const DeepCollectionEquality().hash(_warnings));

  /// Create a copy of ImportPreviewModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ImportPreviewModelImplCopyWith<_$ImportPreviewModelImpl> get copyWith =>
      __$$ImportPreviewModelImplCopyWithImpl<_$ImportPreviewModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ImportPreviewModelImplToJson(
      this,
    );
  }
}

abstract class _ImportPreviewModel implements ImportPreviewModel {
  const factory _ImportPreviewModel(
          {required final List<String> headers,
          required final List<Map<String, dynamic>> rows,
          required final int totalRows,
          required final Map<String, String> suggestedMapping,
          required final List<ValidationErrorModel> errors,
          required final List<ValidationWarningModel> warnings}) =
      _$ImportPreviewModelImpl;

  factory _ImportPreviewModel.fromJson(Map<String, dynamic> json) =
      _$ImportPreviewModelImpl.fromJson;

  @override
  List<String> get headers;
  @override
  List<Map<String, dynamic>> get rows;
  @override
  int get totalRows;
  @override
  Map<String, String> get suggestedMapping;
  @override
  List<ValidationErrorModel> get errors;
  @override
  List<ValidationWarningModel> get warnings;

  /// Create a copy of ImportPreviewModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ImportPreviewModelImplCopyWith<_$ImportPreviewModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ValidationErrorModel _$ValidationErrorModelFromJson(Map<String, dynamic> json) {
  return _ValidationErrorModel.fromJson(json);
}

/// @nodoc
mixin _$ValidationErrorModel {
  int get rowIndex => throw _privateConstructorUsedError;
  String get field => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  dynamic get value => throw _privateConstructorUsedError;

  /// Serializes this ValidationErrorModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ValidationErrorModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ValidationErrorModelCopyWith<ValidationErrorModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ValidationErrorModelCopyWith<$Res> {
  factory $ValidationErrorModelCopyWith(ValidationErrorModel value,
          $Res Function(ValidationErrorModel) then) =
      _$ValidationErrorModelCopyWithImpl<$Res, ValidationErrorModel>;
  @useResult
  $Res call({int rowIndex, String field, String message, dynamic value});
}

/// @nodoc
class _$ValidationErrorModelCopyWithImpl<$Res,
        $Val extends ValidationErrorModel>
    implements $ValidationErrorModelCopyWith<$Res> {
  _$ValidationErrorModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ValidationErrorModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? rowIndex = null,
    Object? field = null,
    Object? message = null,
    Object? value = freezed,
  }) {
    return _then(_value.copyWith(
      rowIndex: null == rowIndex
          ? _value.rowIndex
          : rowIndex // ignore: cast_nullable_to_non_nullable
              as int,
      field: null == field
          ? _value.field
          : field // ignore: cast_nullable_to_non_nullable
              as String,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      value: freezed == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as dynamic,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ValidationErrorModelImplCopyWith<$Res>
    implements $ValidationErrorModelCopyWith<$Res> {
  factory _$$ValidationErrorModelImplCopyWith(_$ValidationErrorModelImpl value,
          $Res Function(_$ValidationErrorModelImpl) then) =
      __$$ValidationErrorModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int rowIndex, String field, String message, dynamic value});
}

/// @nodoc
class __$$ValidationErrorModelImplCopyWithImpl<$Res>
    extends _$ValidationErrorModelCopyWithImpl<$Res, _$ValidationErrorModelImpl>
    implements _$$ValidationErrorModelImplCopyWith<$Res> {
  __$$ValidationErrorModelImplCopyWithImpl(_$ValidationErrorModelImpl _value,
      $Res Function(_$ValidationErrorModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ValidationErrorModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? rowIndex = null,
    Object? field = null,
    Object? message = null,
    Object? value = freezed,
  }) {
    return _then(_$ValidationErrorModelImpl(
      rowIndex: null == rowIndex
          ? _value.rowIndex
          : rowIndex // ignore: cast_nullable_to_non_nullable
              as int,
      field: null == field
          ? _value.field
          : field // ignore: cast_nullable_to_non_nullable
              as String,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      value: freezed == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as dynamic,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ValidationErrorModelImpl implements _ValidationErrorModel {
  const _$ValidationErrorModelImpl(
      {required this.rowIndex,
      required this.field,
      required this.message,
      this.value});

  factory _$ValidationErrorModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ValidationErrorModelImplFromJson(json);

  @override
  final int rowIndex;
  @override
  final String field;
  @override
  final String message;
  @override
  final dynamic value;

  @override
  String toString() {
    return 'ValidationErrorModel(rowIndex: $rowIndex, field: $field, message: $message, value: $value)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ValidationErrorModelImpl &&
            (identical(other.rowIndex, rowIndex) ||
                other.rowIndex == rowIndex) &&
            (identical(other.field, field) || other.field == field) &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other.value, value));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, rowIndex, field, message,
      const DeepCollectionEquality().hash(value));

  /// Create a copy of ValidationErrorModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ValidationErrorModelImplCopyWith<_$ValidationErrorModelImpl>
      get copyWith =>
          __$$ValidationErrorModelImplCopyWithImpl<_$ValidationErrorModelImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ValidationErrorModelImplToJson(
      this,
    );
  }
}

abstract class _ValidationErrorModel implements ValidationErrorModel {
  const factory _ValidationErrorModel(
      {required final int rowIndex,
      required final String field,
      required final String message,
      final dynamic value}) = _$ValidationErrorModelImpl;

  factory _ValidationErrorModel.fromJson(Map<String, dynamic> json) =
      _$ValidationErrorModelImpl.fromJson;

  @override
  int get rowIndex;
  @override
  String get field;
  @override
  String get message;
  @override
  dynamic get value;

  /// Create a copy of ValidationErrorModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ValidationErrorModelImplCopyWith<_$ValidationErrorModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}

ValidationWarningModel _$ValidationWarningModelFromJson(
    Map<String, dynamic> json) {
  return _ValidationWarningModel.fromJson(json);
}

/// @nodoc
mixin _$ValidationWarningModel {
  int get rowIndex => throw _privateConstructorUsedError;
  String get field => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  dynamic get value => throw _privateConstructorUsedError;

  /// Serializes this ValidationWarningModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ValidationWarningModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ValidationWarningModelCopyWith<ValidationWarningModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ValidationWarningModelCopyWith<$Res> {
  factory $ValidationWarningModelCopyWith(ValidationWarningModel value,
          $Res Function(ValidationWarningModel) then) =
      _$ValidationWarningModelCopyWithImpl<$Res, ValidationWarningModel>;
  @useResult
  $Res call({int rowIndex, String field, String message, dynamic value});
}

/// @nodoc
class _$ValidationWarningModelCopyWithImpl<$Res,
        $Val extends ValidationWarningModel>
    implements $ValidationWarningModelCopyWith<$Res> {
  _$ValidationWarningModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ValidationWarningModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? rowIndex = null,
    Object? field = null,
    Object? message = null,
    Object? value = freezed,
  }) {
    return _then(_value.copyWith(
      rowIndex: null == rowIndex
          ? _value.rowIndex
          : rowIndex // ignore: cast_nullable_to_non_nullable
              as int,
      field: null == field
          ? _value.field
          : field // ignore: cast_nullable_to_non_nullable
              as String,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      value: freezed == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as dynamic,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ValidationWarningModelImplCopyWith<$Res>
    implements $ValidationWarningModelCopyWith<$Res> {
  factory _$$ValidationWarningModelImplCopyWith(
          _$ValidationWarningModelImpl value,
          $Res Function(_$ValidationWarningModelImpl) then) =
      __$$ValidationWarningModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int rowIndex, String field, String message, dynamic value});
}

/// @nodoc
class __$$ValidationWarningModelImplCopyWithImpl<$Res>
    extends _$ValidationWarningModelCopyWithImpl<$Res,
        _$ValidationWarningModelImpl>
    implements _$$ValidationWarningModelImplCopyWith<$Res> {
  __$$ValidationWarningModelImplCopyWithImpl(
      _$ValidationWarningModelImpl _value,
      $Res Function(_$ValidationWarningModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ValidationWarningModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? rowIndex = null,
    Object? field = null,
    Object? message = null,
    Object? value = freezed,
  }) {
    return _then(_$ValidationWarningModelImpl(
      rowIndex: null == rowIndex
          ? _value.rowIndex
          : rowIndex // ignore: cast_nullable_to_non_nullable
              as int,
      field: null == field
          ? _value.field
          : field // ignore: cast_nullable_to_non_nullable
              as String,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      value: freezed == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as dynamic,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ValidationWarningModelImpl implements _ValidationWarningModel {
  const _$ValidationWarningModelImpl(
      {required this.rowIndex,
      required this.field,
      required this.message,
      this.value});

  factory _$ValidationWarningModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ValidationWarningModelImplFromJson(json);

  @override
  final int rowIndex;
  @override
  final String field;
  @override
  final String message;
  @override
  final dynamic value;

  @override
  String toString() {
    return 'ValidationWarningModel(rowIndex: $rowIndex, field: $field, message: $message, value: $value)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ValidationWarningModelImpl &&
            (identical(other.rowIndex, rowIndex) ||
                other.rowIndex == rowIndex) &&
            (identical(other.field, field) || other.field == field) &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other.value, value));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, rowIndex, field, message,
      const DeepCollectionEquality().hash(value));

  /// Create a copy of ValidationWarningModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ValidationWarningModelImplCopyWith<_$ValidationWarningModelImpl>
      get copyWith => __$$ValidationWarningModelImplCopyWithImpl<
          _$ValidationWarningModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ValidationWarningModelImplToJson(
      this,
    );
  }
}

abstract class _ValidationWarningModel implements ValidationWarningModel {
  const factory _ValidationWarningModel(
      {required final int rowIndex,
      required final String field,
      required final String message,
      final dynamic value}) = _$ValidationWarningModelImpl;

  factory _ValidationWarningModel.fromJson(Map<String, dynamic> json) =
      _$ValidationWarningModelImpl.fromJson;

  @override
  int get rowIndex;
  @override
  String get field;
  @override
  String get message;
  @override
  dynamic get value;

  /// Create a copy of ValidationWarningModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ValidationWarningModelImplCopyWith<_$ValidationWarningModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}

ColumnMappingModel _$ColumnMappingModelFromJson(Map<String, dynamic> json) {
  return _ColumnMappingModel.fromJson(json);
}

/// @nodoc
mixin _$ColumnMappingModel {
  String get sourceColumn => throw _privateConstructorUsedError;
  String get targetField => throw _privateConstructorUsedError;
  String get targetType =>
      throw _privateConstructorUsedError; // string, int, double, date, datetime
  bool get isRequired => throw _privateConstructorUsedError;
  String? get defaultValue => throw _privateConstructorUsedError;
  String? get transform => throw _privateConstructorUsedError;

  /// Serializes this ColumnMappingModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ColumnMappingModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ColumnMappingModelCopyWith<ColumnMappingModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ColumnMappingModelCopyWith<$Res> {
  factory $ColumnMappingModelCopyWith(
          ColumnMappingModel value, $Res Function(ColumnMappingModel) then) =
      _$ColumnMappingModelCopyWithImpl<$Res, ColumnMappingModel>;
  @useResult
  $Res call(
      {String sourceColumn,
      String targetField,
      String targetType,
      bool isRequired,
      String? defaultValue,
      String? transform});
}

/// @nodoc
class _$ColumnMappingModelCopyWithImpl<$Res, $Val extends ColumnMappingModel>
    implements $ColumnMappingModelCopyWith<$Res> {
  _$ColumnMappingModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ColumnMappingModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sourceColumn = null,
    Object? targetField = null,
    Object? targetType = null,
    Object? isRequired = null,
    Object? defaultValue = freezed,
    Object? transform = freezed,
  }) {
    return _then(_value.copyWith(
      sourceColumn: null == sourceColumn
          ? _value.sourceColumn
          : sourceColumn // ignore: cast_nullable_to_non_nullable
              as String,
      targetField: null == targetField
          ? _value.targetField
          : targetField // ignore: cast_nullable_to_non_nullable
              as String,
      targetType: null == targetType
          ? _value.targetType
          : targetType // ignore: cast_nullable_to_non_nullable
              as String,
      isRequired: null == isRequired
          ? _value.isRequired
          : isRequired // ignore: cast_nullable_to_non_nullable
              as bool,
      defaultValue: freezed == defaultValue
          ? _value.defaultValue
          : defaultValue // ignore: cast_nullable_to_non_nullable
              as String?,
      transform: freezed == transform
          ? _value.transform
          : transform // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ColumnMappingModelImplCopyWith<$Res>
    implements $ColumnMappingModelCopyWith<$Res> {
  factory _$$ColumnMappingModelImplCopyWith(_$ColumnMappingModelImpl value,
          $Res Function(_$ColumnMappingModelImpl) then) =
      __$$ColumnMappingModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String sourceColumn,
      String targetField,
      String targetType,
      bool isRequired,
      String? defaultValue,
      String? transform});
}

/// @nodoc
class __$$ColumnMappingModelImplCopyWithImpl<$Res>
    extends _$ColumnMappingModelCopyWithImpl<$Res, _$ColumnMappingModelImpl>
    implements _$$ColumnMappingModelImplCopyWith<$Res> {
  __$$ColumnMappingModelImplCopyWithImpl(_$ColumnMappingModelImpl _value,
      $Res Function(_$ColumnMappingModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ColumnMappingModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sourceColumn = null,
    Object? targetField = null,
    Object? targetType = null,
    Object? isRequired = null,
    Object? defaultValue = freezed,
    Object? transform = freezed,
  }) {
    return _then(_$ColumnMappingModelImpl(
      sourceColumn: null == sourceColumn
          ? _value.sourceColumn
          : sourceColumn // ignore: cast_nullable_to_non_nullable
              as String,
      targetField: null == targetField
          ? _value.targetField
          : targetField // ignore: cast_nullable_to_non_nullable
              as String,
      targetType: null == targetType
          ? _value.targetType
          : targetType // ignore: cast_nullable_to_non_nullable
              as String,
      isRequired: null == isRequired
          ? _value.isRequired
          : isRequired // ignore: cast_nullable_to_non_nullable
              as bool,
      defaultValue: freezed == defaultValue
          ? _value.defaultValue
          : defaultValue // ignore: cast_nullable_to_non_nullable
              as String?,
      transform: freezed == transform
          ? _value.transform
          : transform // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ColumnMappingModelImpl implements _ColumnMappingModel {
  const _$ColumnMappingModelImpl(
      {required this.sourceColumn,
      required this.targetField,
      required this.targetType,
      this.isRequired = false,
      this.defaultValue,
      this.transform});

  factory _$ColumnMappingModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ColumnMappingModelImplFromJson(json);

  @override
  final String sourceColumn;
  @override
  final String targetField;
  @override
  final String targetType;
// string, int, double, date, datetime
  @override
  @JsonKey()
  final bool isRequired;
  @override
  final String? defaultValue;
  @override
  final String? transform;

  @override
  String toString() {
    return 'ColumnMappingModel(sourceColumn: $sourceColumn, targetField: $targetField, targetType: $targetType, isRequired: $isRequired, defaultValue: $defaultValue, transform: $transform)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ColumnMappingModelImpl &&
            (identical(other.sourceColumn, sourceColumn) ||
                other.sourceColumn == sourceColumn) &&
            (identical(other.targetField, targetField) ||
                other.targetField == targetField) &&
            (identical(other.targetType, targetType) ||
                other.targetType == targetType) &&
            (identical(other.isRequired, isRequired) ||
                other.isRequired == isRequired) &&
            (identical(other.defaultValue, defaultValue) ||
                other.defaultValue == defaultValue) &&
            (identical(other.transform, transform) ||
                other.transform == transform));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, sourceColumn, targetField,
      targetType, isRequired, defaultValue, transform);

  /// Create a copy of ColumnMappingModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ColumnMappingModelImplCopyWith<_$ColumnMappingModelImpl> get copyWith =>
      __$$ColumnMappingModelImplCopyWithImpl<_$ColumnMappingModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ColumnMappingModelImplToJson(
      this,
    );
  }
}

abstract class _ColumnMappingModel implements ColumnMappingModel {
  const factory _ColumnMappingModel(
      {required final String sourceColumn,
      required final String targetField,
      required final String targetType,
      final bool isRequired,
      final String? defaultValue,
      final String? transform}) = _$ColumnMappingModelImpl;

  factory _ColumnMappingModel.fromJson(Map<String, dynamic> json) =
      _$ColumnMappingModelImpl.fromJson;

  @override
  String get sourceColumn;
  @override
  String get targetField;
  @override
  String get targetType; // string, int, double, date, datetime
  @override
  bool get isRequired;
  @override
  String? get defaultValue;
  @override
  String? get transform;

  /// Create a copy of ColumnMappingModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ColumnMappingModelImplCopyWith<_$ColumnMappingModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ImportResultModel _$ImportResultModelFromJson(Map<String, dynamic> json) {
  return _ImportResultModel.fromJson(json);
}

/// @nodoc
mixin _$ImportResultModel {
  String get importId => throw _privateConstructorUsedError;
  int get totalRows => throw _privateConstructorUsedError;
  int get successCount => throw _privateConstructorUsedError;
  int get errorCount => throw _privateConstructorUsedError;
  int get warningCount => throw _privateConstructorUsedError;
  List<ValidationErrorModel> get errors => throw _privateConstructorUsedError;
  List<ValidationWarningModel> get warnings =>
      throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;

  /// Serializes this ImportResultModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ImportResultModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ImportResultModelCopyWith<ImportResultModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ImportResultModelCopyWith<$Res> {
  factory $ImportResultModelCopyWith(
          ImportResultModel value, $Res Function(ImportResultModel) then) =
      _$ImportResultModelCopyWithImpl<$Res, ImportResultModel>;
  @useResult
  $Res call(
      {String importId,
      int totalRows,
      int successCount,
      int errorCount,
      int warningCount,
      List<ValidationErrorModel> errors,
      List<ValidationWarningModel> warnings,
      String status});
}

/// @nodoc
class _$ImportResultModelCopyWithImpl<$Res, $Val extends ImportResultModel>
    implements $ImportResultModelCopyWith<$Res> {
  _$ImportResultModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ImportResultModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? importId = null,
    Object? totalRows = null,
    Object? successCount = null,
    Object? errorCount = null,
    Object? warningCount = null,
    Object? errors = null,
    Object? warnings = null,
    Object? status = null,
  }) {
    return _then(_value.copyWith(
      importId: null == importId
          ? _value.importId
          : importId // ignore: cast_nullable_to_non_nullable
              as String,
      totalRows: null == totalRows
          ? _value.totalRows
          : totalRows // ignore: cast_nullable_to_non_nullable
              as int,
      successCount: null == successCount
          ? _value.successCount
          : successCount // ignore: cast_nullable_to_non_nullable
              as int,
      errorCount: null == errorCount
          ? _value.errorCount
          : errorCount // ignore: cast_nullable_to_non_nullable
              as int,
      warningCount: null == warningCount
          ? _value.warningCount
          : warningCount // ignore: cast_nullable_to_non_nullable
              as int,
      errors: null == errors
          ? _value.errors
          : errors // ignore: cast_nullable_to_non_nullable
              as List<ValidationErrorModel>,
      warnings: null == warnings
          ? _value.warnings
          : warnings // ignore: cast_nullable_to_non_nullable
              as List<ValidationWarningModel>,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ImportResultModelImplCopyWith<$Res>
    implements $ImportResultModelCopyWith<$Res> {
  factory _$$ImportResultModelImplCopyWith(_$ImportResultModelImpl value,
          $Res Function(_$ImportResultModelImpl) then) =
      __$$ImportResultModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String importId,
      int totalRows,
      int successCount,
      int errorCount,
      int warningCount,
      List<ValidationErrorModel> errors,
      List<ValidationWarningModel> warnings,
      String status});
}

/// @nodoc
class __$$ImportResultModelImplCopyWithImpl<$Res>
    extends _$ImportResultModelCopyWithImpl<$Res, _$ImportResultModelImpl>
    implements _$$ImportResultModelImplCopyWith<$Res> {
  __$$ImportResultModelImplCopyWithImpl(_$ImportResultModelImpl _value,
      $Res Function(_$ImportResultModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ImportResultModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? importId = null,
    Object? totalRows = null,
    Object? successCount = null,
    Object? errorCount = null,
    Object? warningCount = null,
    Object? errors = null,
    Object? warnings = null,
    Object? status = null,
  }) {
    return _then(_$ImportResultModelImpl(
      importId: null == importId
          ? _value.importId
          : importId // ignore: cast_nullable_to_non_nullable
              as String,
      totalRows: null == totalRows
          ? _value.totalRows
          : totalRows // ignore: cast_nullable_to_non_nullable
              as int,
      successCount: null == successCount
          ? _value.successCount
          : successCount // ignore: cast_nullable_to_non_nullable
              as int,
      errorCount: null == errorCount
          ? _value.errorCount
          : errorCount // ignore: cast_nullable_to_non_nullable
              as int,
      warningCount: null == warningCount
          ? _value.warningCount
          : warningCount // ignore: cast_nullable_to_non_nullable
              as int,
      errors: null == errors
          ? _value._errors
          : errors // ignore: cast_nullable_to_non_nullable
              as List<ValidationErrorModel>,
      warnings: null == warnings
          ? _value._warnings
          : warnings // ignore: cast_nullable_to_non_nullable
              as List<ValidationWarningModel>,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ImportResultModelImpl implements _ImportResultModel {
  const _$ImportResultModelImpl(
      {required this.importId,
      required this.totalRows,
      required this.successCount,
      required this.errorCount,
      required this.warningCount,
      required final List<ValidationErrorModel> errors,
      required final List<ValidationWarningModel> warnings,
      required this.status})
      : _errors = errors,
        _warnings = warnings;

  factory _$ImportResultModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ImportResultModelImplFromJson(json);

  @override
  final String importId;
  @override
  final int totalRows;
  @override
  final int successCount;
  @override
  final int errorCount;
  @override
  final int warningCount;
  final List<ValidationErrorModel> _errors;
  @override
  List<ValidationErrorModel> get errors {
    if (_errors is EqualUnmodifiableListView) return _errors;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_errors);
  }

  final List<ValidationWarningModel> _warnings;
  @override
  List<ValidationWarningModel> get warnings {
    if (_warnings is EqualUnmodifiableListView) return _warnings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_warnings);
  }

  @override
  final String status;

  @override
  String toString() {
    return 'ImportResultModel(importId: $importId, totalRows: $totalRows, successCount: $successCount, errorCount: $errorCount, warningCount: $warningCount, errors: $errors, warnings: $warnings, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ImportResultModelImpl &&
            (identical(other.importId, importId) ||
                other.importId == importId) &&
            (identical(other.totalRows, totalRows) ||
                other.totalRows == totalRows) &&
            (identical(other.successCount, successCount) ||
                other.successCount == successCount) &&
            (identical(other.errorCount, errorCount) ||
                other.errorCount == errorCount) &&
            (identical(other.warningCount, warningCount) ||
                other.warningCount == warningCount) &&
            const DeepCollectionEquality().equals(other._errors, _errors) &&
            const DeepCollectionEquality().equals(other._warnings, _warnings) &&
            (identical(other.status, status) || other.status == status));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      importId,
      totalRows,
      successCount,
      errorCount,
      warningCount,
      const DeepCollectionEquality().hash(_errors),
      const DeepCollectionEquality().hash(_warnings),
      status);

  /// Create a copy of ImportResultModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ImportResultModelImplCopyWith<_$ImportResultModelImpl> get copyWith =>
      __$$ImportResultModelImplCopyWithImpl<_$ImportResultModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ImportResultModelImplToJson(
      this,
    );
  }
}

abstract class _ImportResultModel implements ImportResultModel {
  const factory _ImportResultModel(
      {required final String importId,
      required final int totalRows,
      required final int successCount,
      required final int errorCount,
      required final int warningCount,
      required final List<ValidationErrorModel> errors,
      required final List<ValidationWarningModel> warnings,
      required final String status}) = _$ImportResultModelImpl;

  factory _ImportResultModel.fromJson(Map<String, dynamic> json) =
      _$ImportResultModelImpl.fromJson;

  @override
  String get importId;
  @override
  int get totalRows;
  @override
  int get successCount;
  @override
  int get errorCount;
  @override
  int get warningCount;
  @override
  List<ValidationErrorModel> get errors;
  @override
  List<ValidationWarningModel> get warnings;
  @override
  String get status;

  /// Create a copy of ImportResultModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ImportResultModelImplCopyWith<_$ImportResultModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
