import 'package:equatable/equatable.dart';
import 'app_exceptions.dart';

abstract class Failure extends Equatable {
  final String message;
  final String? code;
  final AppException? exception;
  
  const Failure(this.message, {this.code, this.exception});
  
  @override
  List<Object?> get props => [message, code, exception];
}

// Authentication Failures
class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code, super.exception});
}

class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure({super.exception})
      : super('Invalid email or password', code: 'INVALID_CREDENTIALS');
}

class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure({super.exception})
      : super('Session expired. Please log in again.', code: 'SESSION_EXPIRED');
}

class UserNotFoundFailure extends AuthFailure {
  const UserNotFoundFailure({super.exception})
      : super('User not found', code: 'USER_NOT_FOUND');
}

class EmailNotConfirmedFailure extends AuthFailure {
  const EmailNotConfirmedFailure({super.exception})
      : super('Email not confirmed. Please check your inbox.', code: 'EMAIL_NOT_CONFIRMED');
}

class TooManyRequestsFailure extends AuthFailure {
  const TooManyRequestsFailure({super.exception})
      : super('Too many requests. Please try again later.', code: 'TOO_MANY_REQUESTS');
}

// Authorization Failures
class AuthorizationFailure extends Failure {
  const AuthorizationFailure(super.message, {super.code, super.exception});
}

class InsufficientPermissionsFailure extends AuthorizationFailure {
  const InsufficientPermissionsFailure({super.exception})
      : super('You do not have permission to perform this action', code: 'INSUFFICIENT_PERMISSIONS');
}

class AdminOnlyFailure extends AuthorizationFailure {
  const AdminOnlyFailure({super.exception})
      : super('This action requires admin privileges', code: 'ADMIN_ONLY');
}

class CrossTenantAccessFailure extends AuthorizationFailure {
  const CrossTenantAccessFailure({super.exception})
      : super('Access to other business data is not allowed', code: 'CROSS_TENANT_ACCESS');
}

// Data Failures
class DataFailure extends Failure {
  const DataFailure(super.message, {super.code, super.exception});
}

class DataNotFoundFailure extends DataFailure {
  const DataNotFoundFailure({super.exception})
      : super('Requested data not found', code: 'DATA_NOT_FOUND');
}

class DuplicateDataFailure extends DataFailure {
  const DuplicateDataFailure({super.exception})
      : super('Data already exists', code: 'DUPLICATE_DATA');
}

class InvalidDataFailure extends DataFailure {
  const InvalidDataFailure(super.message, {super.code, super.exception});
}

class DataValidationFailure extends DataFailure {
  final Map<String, String> fieldErrors;
  
  const DataValidationFailure(this.fieldErrors, {super.exception})
      : super('Data validation failed', code: 'VALIDATION_ERROR');
  
  @override
  List<Object?> get props => [message, code, exception, fieldErrors];
}

class ImportFailure extends DataFailure {
  const ImportFailure(super.message, {super.code, super.exception});
}

class FileUploadFailure extends DataFailure {
  const FileUploadFailure(super.message, {super.code, super.exception});
}

class FileTooLargeFailure extends FileUploadFailure {
  const FileTooLargeFailure(final int maxSizeMB, {super.exception})
      : super('File size exceeds ${maxSizeMB}MB limit', code: 'FILE_TOO_LARGE');
}

class InvalidFileTypeFailure extends FileUploadFailure {
  InvalidFileTypeFailure(final List<String> allowedTypes, {super.exception})
      : super('Invalid file type. Allowed: ${allowedTypes.join(', ')}', code: 'INVALID_FILE_TYPE');
}

// Business Failures
class BusinessFailure extends Failure {
  const BusinessFailure(super.message, {super.code, super.exception});
}

class BusinessNotFoundFailure extends BusinessFailure {
  const BusinessNotFoundFailure({super.exception})
      : super('Business not found', code: 'BUSINESS_NOT_FOUND');
}

class BusinessInactiveFailure extends BusinessFailure {
  const BusinessInactiveFailure({super.exception})
      : super('Business account is inactive', code: 'BUSINESS_INACTIVE');
}

class SubscriptionExpiredFailure extends BusinessFailure {
  const SubscriptionExpiredFailure({super.exception})
      : super('Subscription has expired', code: 'SUBSCRIPTION_EXPIRED');
}

class SubscriptionNotActiveFailure extends BusinessFailure {
  const SubscriptionNotActiveFailure({super.exception})
      : super('Subscription is not active', code: 'SUBSCRIPTION_NOT_ACTIVE');
}

class ReportNotFoundFailure extends BusinessFailure {
  const ReportNotFoundFailure({super.exception})
      : super('Report not found', code: 'REPORT_NOT_FOUND');
}

class ReportNotPublishedFailure extends BusinessFailure {
  const ReportNotPublishedFailure({super.exception})
      : super('Report is not published', code: 'REPORT_NOT_PUBLISHED');
}

// Network Failures
class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.code, super.exception});
}

class NoInternetFailure extends NetworkFailure {
  const NoInternetFailure({super.exception})
      : super('No internet connection', code: 'NO_INTERNET');
}

class TimeoutFailure extends NetworkFailure {
  const TimeoutFailure({super.exception})
      : super('Request timed out', code: 'TIMEOUT');
}

class ServerFailure extends NetworkFailure {
  const ServerFailure(super.message, {super.code, super.exception});
}

// Storage Failures
class StorageFailure extends Failure {
  const StorageFailure(super.message, {super.code, super.exception});
}

class StorageQuotaExceededFailure extends StorageFailure {
  const StorageQuotaExceededFailure({super.exception})
      : super('Storage quota exceeded', code: 'STORAGE_QUOTA_EXCEEDED');
}

class FileNotFoundFailure extends StorageFailure {
  const FileNotFoundFailure({super.exception})
      : super('File not found', code: 'FILE_NOT_FOUND');
}

// Cache/Local Storage Failures
class CacheFailure extends Failure {
  const CacheFailure(super.message, {super.code, super.exception});
}

class CacheNotFoundFailure extends CacheFailure {
  const CacheNotFoundFailure({super.exception})
      : super('Data not found in cache', code: 'CACHE_NOT_FOUND');
}

class CacheWriteFailure extends CacheFailure {
  const CacheWriteFailure({super.exception})
      : super('Failed to write to cache', code: 'CACHE_WRITE_FAILED');
}

// Unknown Failure
class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {super.code, super.exception});
}

// Failure Mapper
class FailureMapper {
  static Failure map(final AppException exception) {
    return switch (exception) {
      InvalidCredentialsException() => InvalidCredentialsFailure(exception: exception),
      SessionExpiredException() => SessionExpiredFailure(exception: exception),
      UserNotFoundException() => UserNotFoundFailure(exception: exception),
      EmailNotConfirmedException() => EmailNotConfirmedFailure(exception: exception),
      TooManyRequestsException() => TooManyRequestsFailure(exception: exception),
      WeakPasswordException() => InvalidDataFailure(exception.message, exception: exception),
      EmailAlreadyExistsException() => DuplicateDataFailure(exception: exception),
      
      InsufficientPermissionsException() => InsufficientPermissionsFailure(exception: exception),
      AdminOnlyException() => AdminOnlyFailure(exception: exception),
      CrossTenantAccessException() => CrossTenantAccessFailure(exception: exception),
      
      DataNotFoundException() => DataNotFoundFailure(exception: exception),
      DuplicateDataException() => DuplicateDataFailure(exception: exception),
      InvalidDataException() => InvalidDataFailure(exception.message, exception: exception),
      DataValidationException(fieldErrors: final errors) => DataValidationFailure(errors, exception: exception),
      ImportException() => ImportFailure(exception.message, exception: exception),
      FileTooLargeException() => FileTooLargeFailure(10, exception: exception),
      InvalidFileTypeException() => InvalidFileTypeFailure(const ['csv', 'xlsx', 'xls'], exception: exception),
      FileUploadException() => FileUploadFailure(exception.message, exception: exception),
      
      BusinessNotFoundException() => BusinessNotFoundFailure(exception: exception),
      BusinessInactiveException() => BusinessInactiveFailure(exception: exception),
      SubscriptionExpiredException() => SubscriptionExpiredFailure(exception: exception),
      SubscriptionNotActiveException() => SubscriptionNotActiveFailure(exception: exception),
      ReportNotFoundException() => ReportNotFoundFailure(exception: exception),
      ReportNotPublishedException() => ReportNotPublishedFailure(exception: exception),
      
      NoInternetException() => NoInternetFailure(exception: exception),
      TimeoutException() => TimeoutFailure(exception: exception),
      ServerException() => ServerFailure(exception.message, exception: exception),
      NetworkException() => NetworkFailure(exception.message, exception: exception),
      
      StorageQuotaExceededException() => StorageQuotaExceededFailure(exception: exception),
      FileNotFoundException() => FileNotFoundFailure(exception: exception),
      StorageException() => StorageFailure(exception.message, exception: exception),
      
      _ => UnknownFailure(exception.message, code: exception.code, exception: exception),
    };
  }
  
  static Failure mapException(final Exception exception, [final StackTrace? stackTrace]) {
    return map(ExceptionMapper.map(exception, stackTrace));
  }
}

// Result Type for functional error handling
sealed class Result<T> {
  const Result();

  T get data => switch (this) {
    Success(value: final v) => v,
    Error() => throw StateError('Cannot get data from failure'),
  };

  Failure get failure => switch (this) {
    Success() => throw StateError('Cannot get failure from success'),
    Error(failure: final f) => f,
  };

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Error<T>;

  R fold<R>(final R Function(Failure) onFailure, final R Function(T) onSuccess) {
    return switch (this) {
      Success(value: final v) => onSuccess(v),
      Error(failure: final f) => onFailure(f),
    };
  }

  Result<R> map<R>(final R Function(T) transform) {
    return switch (this) {
      Success(value: final v) => Success(transform(v)),
      Error(failure: final f) => Error<R>(f),
    };
  }

  Future<Result<R>> mapAsync<R>(final Future<R> Function(T) transform) async {
    return switch (this) {
      Success(value: final v) => Success(await transform(v)),
      Error(failure: final f) => Error<R>(f),
    };
  }
}

class Success<T> extends Result<T> {
  final T value;
  const Success(this.value);

  @override
  bool operator ==(final Object other) => identical(this, other) || other is Success<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Success($value)';
}

class Error<T> extends Result<T> {
  @override
  final Failure failure;
  const Error(this.failure);

  @override
  bool operator ==(final Object other) => identical(this, other) || other is Error<T> && other.failure == failure;

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'Error($failure)';
}

// Extension for easier Result creation
extension ResultExtensions<T> on T {
  Result<T> get success => Success(this);
}

extension FailureExtensions on Failure {
  Result<T> toError<T>() => Error<T>(this);
}

// Async Result Helper
Future<Result<T>> runCatching<T>(final Future<T> Function() action) async {
  try {
    final result = await action();
    return Success(result);
  } on Exception catch (e, stackTrace) {
    return Error(FailureMapper.mapException(e, stackTrace));
  }
}

// Synchronous version
Result<T> runCatchingSync<T>(final T Function() action) {
  try {
    final result = action();
    return Success(result);
  } on Exception catch (e, stackTrace) {
    return Error(FailureMapper.mapException(e, stackTrace));
  }
}