abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;
  
  const AppException(this.message, {
    this.code,
    this.originalError,
    this.stackTrace,
  });
  
  @override
  String toString() => 'AppException: $message${code != null ? ' (Code: $code)' : ''}';
}

// Authentication Exceptions
class AuthException extends AppException {
  const AuthException(super.message, {super.code, super.originalError, super.stackTrace});
}

class InvalidCredentialsException extends AuthException {
  const InvalidCredentialsException({super.originalError, super.stackTrace})
      : super('Invalid email or password', code: 'INVALID_CREDENTIALS');
}

class SessionExpiredException extends AuthException {
  const SessionExpiredException({super.originalError, super.stackTrace})
      : super('Session expired. Please log in again.', code: 'SESSION_EXPIRED');
}

class UserNotFoundException extends AuthException {
  const UserNotFoundException({super.originalError, super.stackTrace})
      : super('User not found', code: 'USER_NOT_FOUND');
}

class EmailNotConfirmedException extends AuthException {
  const EmailNotConfirmedException({super.originalError, super.stackTrace})
      : super('Email not confirmed. Please check your inbox.', code: 'EMAIL_NOT_CONFIRMED');
}

class TooManyRequestsException extends AuthException {
  const TooManyRequestsException({super.originalError, super.stackTrace})
      : super('Too many requests. Please try again later.', code: 'TOO_MANY_REQUESTS');
}

class WeakPasswordException extends AuthException {
  const WeakPasswordException({super.originalError, super.stackTrace})
      : super('Password is too weak', code: 'WEAK_PASSWORD');
}

class EmailAlreadyExistsException extends AuthException {
  const EmailAlreadyExistsException({super.originalError, super.stackTrace})
      : super('An account with this email already exists', code: 'EMAIL_EXISTS');
}

// Authorization Exceptions
class AuthorizationException extends AppException {
  const AuthorizationException(super.message, {super.code, super.originalError, super.stackTrace});
}

class InsufficientPermissionsException extends AuthorizationException {
  const InsufficientPermissionsException({super.originalError, super.stackTrace})
      : super('You do not have permission to perform this action', code: 'INSUFFICIENT_PERMISSIONS');
}

class AdminOnlyException extends AuthorizationException {
  const AdminOnlyException({super.originalError, super.stackTrace})
      : super('This action requires admin privileges', code: 'ADMIN_ONLY');
}

class CrossTenantAccessException extends AuthorizationException {
  const CrossTenantAccessException({super.originalError, super.stackTrace})
      : super('Access to other business data is not allowed', code: 'CROSS_TENANT_ACCESS');
}

// Data Exceptions
class DataException extends AppException {
  const DataException(super.message, {super.code, super.originalError, super.stackTrace});
}

class DataNotFoundException extends DataException {
  const DataNotFoundException({super.originalError, super.stackTrace})
      : super('Requested data not found', code: 'DATA_NOT_FOUND');
}

class DuplicateDataException extends DataException {
  const DuplicateDataException({super.originalError, super.stackTrace})
      : super('Data already exists', code: 'DUPLICATE_DATA');
}

class InvalidDataException extends DataException {
  const InvalidDataException(super.message, {super.code, super.originalError, super.stackTrace});
}

class DataValidationException extends DataException {
  final Map<String, String> fieldErrors;
  
  const DataValidationException(this.fieldErrors, {super.originalError, super.stackTrace})
      : super('Data validation failed', code: 'VALIDATION_ERROR');
}

class ImportException extends DataException {
  const ImportException(super.message, {super.code, super.originalError, super.stackTrace});
}

class FileUploadException extends DataException {
  const FileUploadException(super.message, {super.code, super.originalError, super.stackTrace});
}

class FileTooLargeException extends FileUploadException {
  FileTooLargeException(final int maxSizeMB, {super.originalError, super.stackTrace})
      : super('File size exceeds ${maxSizeMB}MB limit', code: 'FILE_TOO_LARGE');
}

class InvalidFileTypeException extends FileUploadException {
  InvalidFileTypeException(final List<String> allowedTypes, {super.originalError, super.stackTrace})
      : super('Invalid file type. Allowed: ${allowedTypes.join(', ')}', code: 'INVALID_FILE_TYPE');
}

class FilePickerCancelledException extends DataException {
  const FilePickerCancelledException({super.originalError, super.stackTrace})
      : super('File picker was cancelled', code: 'FILE_PICKER_CANCELLED');
}

// Business Logic Exceptions
class BusinessException extends AppException {
  const BusinessException(super.message, {super.code, super.originalError, super.stackTrace});
}

class BusinessNotFoundException extends BusinessException {
  const BusinessNotFoundException({super.originalError, super.stackTrace})
      : super('Business not found', code: 'BUSINESS_NOT_FOUND');
}

class BusinessInactiveException extends BusinessException {
  const BusinessInactiveException({super.originalError, super.stackTrace})
      : super('Business account is inactive', code: 'BUSINESS_INACTIVE');
}

class SubscriptionExpiredException extends BusinessException {
  const SubscriptionExpiredException({super.originalError, super.stackTrace})
      : super('Subscription has expired', code: 'SUBSCRIPTION_EXPIRED');
}

class SubscriptionNotActiveException extends BusinessException {
  const SubscriptionNotActiveException({super.originalError, super.stackTrace})
      : super('Subscription is not active', code: 'SUBSCRIPTION_NOT_ACTIVE');
}

class ReportNotFoundException extends BusinessException {
  const ReportNotFoundException({super.originalError, super.stackTrace})
      : super('Report not found', code: 'REPORT_NOT_FOUND');
}

class ReportNotPublishedException extends BusinessException {
  const ReportNotPublishedException({super.originalError, super.stackTrace})
      : super('Report is not published', code: 'REPORT_NOT_PUBLISHED');
}

// Network Exceptions
class NetworkException extends AppException {
  const NetworkException(super.message, {super.code, super.originalError, super.stackTrace});
}

class NoInternetException extends NetworkException {
  const NoInternetException({super.originalError, super.stackTrace})
      : super('No internet connection', code: 'NO_INTERNET');
}

class TimeoutException extends NetworkException {
  const TimeoutException({super.originalError, super.stackTrace})
      : super('Request timed out', code: 'TIMEOUT');
}

class ServerException extends NetworkException {
  const ServerException(super.message, {super.code, super.originalError, super.stackTrace});
}

// Storage Exceptions
class StorageException extends AppException {
  const StorageException(super.message, {super.code, super.originalError, super.stackTrace});
}

class StorageQuotaExceededException extends StorageException {
  const StorageQuotaExceededException({super.originalError, super.stackTrace})
      : super('Storage quota exceeded', code: 'STORAGE_QUOTA_EXCEEDED');
}

class FileNotFoundException extends StorageException {
  const FileNotFoundException({super.originalError, super.stackTrace})
      : super('File not found', code: 'FILE_NOT_FOUND');
}

// Unknown Exception
class UnknownException extends AppException {
  const UnknownException(super.message, {super.code, super.originalError, super.stackTrace});
}

// Exception Mapper
class ExceptionMapper {
  static AppException map(final Exception exception, [final StackTrace? stackTrace]) {
    if (exception is AppException) {
      return exception;
    }
    
    final message = exception.toString();
    final lowerMessage = message.toLowerCase();
    
    // Auth errors
    if (lowerMessage.contains('invalid login credentials') || 
        lowerMessage.contains('invalid credentials')) {
      return InvalidCredentialsException(originalError: exception, stackTrace: stackTrace);
    }
    if (lowerMessage.contains('session expired') || 
        lowerMessage.contains('jwt expired') ||
        lowerMessage.contains('token expired')) {
      return SessionExpiredException(originalError: exception, stackTrace: stackTrace);
    }
    if (lowerMessage.contains('user not found')) {
      return UserNotFoundException(originalError: exception, stackTrace: stackTrace);
    }
    if (lowerMessage.contains('email not confirmed')) {
      return EmailNotConfirmedException(originalError: exception, stackTrace: stackTrace);
    }
    if (lowerMessage.contains('too many requests') || 
        lowerMessage.contains('rate limit')) {
      return TooManyRequestsException(originalError: exception, stackTrace: stackTrace);
    }
    if (lowerMessage.contains('weak password')) {
      return WeakPasswordException(originalError: exception, stackTrace: stackTrace);
    }
    if (lowerMessage.contains('already registered') || 
        lowerMessage.contains('email exists') ||
        lowerMessage.contains('duplicate key')) {
      return EmailAlreadyExistsException(originalError: exception, stackTrace: stackTrace);
    }
    
    // Permission errors
    if (lowerMessage.contains('permission denied') || 
        lowerMessage.contains('unauthorized') ||
        lowerMessage.contains('forbidden') ||
        lowerMessage.contains('row level security')) {
      return InsufficientPermissionsException(originalError: exception, stackTrace: stackTrace);
    }
    
    // Network errors
    if (lowerMessage.contains('network') || 
        lowerMessage.contains('connection') ||
        lowerMessage.contains('socket') ||
        lowerMessage.contains('dns')) {
      return NetworkException(message, originalError: exception, stackTrace: stackTrace);
    }
    if (lowerMessage.contains('timeout')) {
      return TimeoutException(originalError: exception, stackTrace: stackTrace);
    }
    if (lowerMessage.contains('500') || 
        lowerMessage.contains('502') ||
        lowerMessage.contains('503') ||
        lowerMessage.contains('504') ||
        lowerMessage.contains('internal server error')) {
      return ServerException('Server error. Please try again later.', originalError: exception, stackTrace: stackTrace);
    }
    
    // Storage errors
    if (lowerMessage.contains('quota') || lowerMessage.contains('storage limit')) {
      return StorageQuotaExceededException(originalError: exception, stackTrace: stackTrace);
    }
    if (lowerMessage.contains('not found') && lowerMessage.contains('storage')) {
      return FileNotFoundException(originalError: exception, stackTrace: stackTrace);
    }
    
    // Default
    return UnknownException(message, originalError: exception, stackTrace: stackTrace);
  }
}