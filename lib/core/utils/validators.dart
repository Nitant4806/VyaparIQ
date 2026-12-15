import '../constants/app_constants.dart';

class Validators {
  // Email validation
  static String? email(final String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }
  
  // Phone validation (Indian)
  static String? phone(final String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length != 10) {
      return 'Enter a valid 10-digit phone number';
    }
    if (!digitsOnly.startsWith(RegExp('[6-9]'))) {
      return 'Enter a valid Indian mobile number';
    }
    return null;
  }
  
  // Phone optional
  static String? phoneOptional(final String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return phone(value);
  }
  
  // Password validation
  static String? password(final String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!value.contains(RegExp('[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!value.contains(RegExp('[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!value.contains(RegExp('[0-9]'))) {
      return 'Password must contain at least one number';
    }
    return null;
  }
  
  // Confirm password
  static String? confirmPassword(final String? value, final String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }
  
  // Required field
  static String? required(final String? value, {final String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
  
  // Name validation
  static String? name(final String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (!RegExp(r'^[\p{L}\s\-\.]+$', unicode: true).hasMatch(value.trim())) {
      return 'Name contains invalid characters';
    }
    return null;
  }
  
  // Business name
  static String? businessName(final String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Business name is required';
    }
    if (value.trim().length < 2) {
      return 'Business name must be at least 2 characters';
    }
    if (value.trim().length > 100) {
      return 'Business name must be less than 100 characters';
    }
    return null;
  }
  
  // GSTIN validation (Indian)
  static String? gstin(final String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional
    }
    final gstinRegex = RegExp(r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$');
    if (!gstinRegex.hasMatch(value.trim().toUpperCase())) {
      return 'Enter a valid GSTIN';
    }
    return null;
  }
  
  // Amount validation (paise)
  static String? amount(final int? value, {final bool allowZero = true, final bool allowNegative = false}) {
    if (value == null) {
      return 'Amount is required';
    }
    if (!allowZero && value == 0) {
      return 'Amount must be greater than zero';
    }
    if (!allowNegative && value < 0) {
      return 'Amount cannot be negative';
    }
    return null;
  }
  
  // Positive integer
  static String? positiveInteger(final int? value, {final String fieldName = 'Value', final bool allowZero = false}) {
    if (value == null) {
      return '$fieldName is required';
    }
    if (value < (allowZero ? 0 : 1)) {
      return '$fieldName must be ${allowZero ? 'zero or positive' : 'positive'}';
    }
    return null;
  }
  
  // Date validation
  static String? date(final DateTime? value, {final bool allowFuture = true, final bool allowPast = true}) {
    if (value == null) {
      return 'Date is required';
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final checkDate = DateTime(value.year, value.month, value.day);
    
    if (!allowFuture && checkDate.isAfter(today)) {
      return 'Date cannot be in the future';
    }
    if (!allowPast && checkDate.isBefore(today)) {
      return 'Date cannot be in the past';
    }
    return null;
  }
  
  // Date range validation
  static String? dateRange(final DateTime? start, final DateTime? end) {
    if (start == null) {
      return 'Start date is required';
    }
    if (end == null) {
      return 'End date is required';
    }
    if (start.isAfter(end)) {
      return 'Start date cannot be after end date';
    }
    return null;
  }
  
  // File validation
  static String? file(final String? fileName, final int? fileSize, {final List<String>? allowedExtensions, final int? maxSizeBytes}) {
    if (fileName == null || fileName.isEmpty) {
      return 'No file selected';
    }
    
    final extension = fileName.split('.').last.toLowerCase();
    final allowed = allowedExtensions ?? AppConstants.allowedFileExtensions;
    if (!allowed.contains(extension)) {
      return 'File type not allowed. Allowed: ${allowed.join(', ')}';
    }
    
    if (fileSize != null && maxSizeBytes != null && fileSize > maxSizeBytes) {
      final maxMB = maxSizeBytes / (1024 * 1024);
      return 'File size exceeds ${maxMB.toInt()}MB limit';
    }
    
    return null;
  }
  
  // URL validation
  static String? url(final String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional
    }
    try {
      final uri = Uri.parse(value.trim());
      if (!uri.hasScheme || (!uri.scheme.startsWith('http'))) {
        return 'Enter a valid URL';
      }
    } catch (e) {
      return 'Enter a valid URL';
    }
    return null;
  }
  
  // Pincode validation (Indian)
  static String? pincode(final String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional
    }
    if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) {
      return 'Enter a valid 6-digit PIN code';
    }
    return null;
  }
  
  // Combine multiple validators
  static String? combine(final String? value, final List<String? Function(String?)> validators) {
    for (final validator in validators) {
      final error = validator(value);
      if (error != null) return error;
    }
    return null;
  }
  
  // Min length
  static String? minLength(final String? value, final int minLength, {final String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    if (value.trim().length < minLength) {
      return '$fieldName must be at least $minLength characters';
    }
    return null;
  }
  
  // Max length
  static String? maxLength(final String? value, final int maxLength, {final String fieldName = 'This field'}) {
    if (value != null && value.trim().length > maxLength) {
      return '$fieldName must be less than $maxLength characters';
    }
    return null;
  }
}