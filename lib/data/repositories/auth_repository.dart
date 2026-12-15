import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exceptions.dart';
import '../../core/errors/failure.dart';
import '../models/user_model.dart';

abstract class AuthRepository {
  Future<Result<UserModel>> signInWithEmail(final String email, final String password);
  Future<Result<UserModel>> signInWithOtp(final String phone);
  Future<Result<void>> verifyOtp(final String phone, final String otp);
  Future<Result<void>> sendOtp(final String phone);
  Future<Result<void>> signOut();
  Future<Result<UserModel>> getCurrentUser();
  Future<Result<UserModel>> updateProfile({
    final String? fullName,
    final String? phone,
  });
  Future<Result<void>> resetPassword(final String email);
  Future<Result<void>> updatePassword(final String newPassword);
  Stream<AuthState> get authStateChanges;
  Future<Result<String>> getUserRole();
  Future<Result<bool>> isAdmin();
}

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseClient _client;
  
  AuthRepositoryImpl(this._client);
  
  @override
  Future<Result<UserModel>> signInWithEmail(final String email, final String password) async {
    return runCatching(() async {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user == null) {
        throw const InvalidCredentialsException();
      }
      
      final userData = await _getUserData(response.user!.id);
      return userData;
    });
  }
  
  String _normalizeIndianPhone(final String rawPhone) {
    final trimmed = rawPhone.trim();
    final digits = trimmed.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.length == 10) {
      return '+91$digits';
    }
    if (digits.length == 12 && digits.startsWith('91')) {
      return '+$digits';
    }
    return trimmed;
  }

  @override
  Future<Result<UserModel>> signInWithOtp(final String phone) async {
    return runCatching(() async {
      final normalizedPhone = _normalizeIndianPhone(phone);
      try {
        await _client.auth.signInWithOtp(
          phone: normalizedPhone,
          shouldCreateUser: false,
        );
      } on AuthApiException catch (e) {
        throw AuthException(
          e.statusCode == '422' || e.message.toLowerCase().contains('otp')
              ? 'Phone OTP is not enabled or no account matches $normalizedPhone. Please sign in with Email & Password.'
              : e.message,
          code: e.code,
          originalError: e,
        );
      }
      // OTP has been sent; no user object exists until the OTP is verified.
      throw const AuthException('OTP sent. Verify the code to sign in.', code: 'OTP_SENT');
    });
  }
  
  @override
  Future<Result<void>> verifyOtp(final String phone, final String otp) async {
    return runCatching(() async {
      final normalizedPhone = _normalizeIndianPhone(phone);
      final response = await (_client.auth as dynamic).verifyOtp(
        phone: normalizedPhone,
        token: otp.trim(),
        type: OtpType.sms,
      );
      
      if (response.user == null) {
        throw const InvalidCredentialsException();
      }
      await _getUserData(response.user!.id as String);
    });
  }
  
  @override
  Future<Result<void>> sendOtp(final String phone) async {
    return runCatching(() async {
      final normalizedPhone = _normalizeIndianPhone(phone);
      try {
        await _client.auth.signInWithOtp(
          phone: normalizedPhone,
          shouldCreateUser: false,
        );
      } on AuthApiException catch (e) {
        throw AuthException(
          e.statusCode == '422' || e.message.toLowerCase().contains('otp')
              ? 'Phone OTP is not enabled or no account matches $normalizedPhone. Please sign in with Email & Password.'
              : e.message,
          code: e.code,
          originalError: e,
        );
      }
    });
  }
  
  @override
  Future<Result<void>> signOut() async {
    return runCatching(() async {
      await _client.auth.signOut();
    });
  }
  
  @override
  Future<Result<UserModel>> getCurrentUser() async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const SessionExpiredException();
      }
      return _getUserData(user.id);
    });
  }
  
  @override
  Future<Result<UserModel>> updateProfile({
    final String? fullName,
    final String? phone,
  }) async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const SessionExpiredException();
      }
      
      final updates = <String, dynamic>{};
      if (fullName != null) updates['full_name'] = fullName;
      if (phone != null) updates['phone'] = phone;
      
      if (updates.isNotEmpty) {
        await _client.from('users').update(updates).eq('id', user.id);
      }
      
      return _getUserData(user.id);
    });
  }
  
  @override
  Future<Result<void>> resetPassword(final String email) async {
    return runCatching(() async {
      await _client.auth.resetPasswordForEmail(email);
    });
  }
  
  @override
  Future<Result<void>> updatePassword(final String newPassword) async {
    return runCatching(() async {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
    });
  }
  
  @override
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
  
  @override
  Future<Result<String>> getUserRole() async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) throw const SessionExpiredException();
      
      final response = await _client
          .from('users')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();
      
      return response?['role'] as String? ?? 'shopkeeper';
    });
  }
  
  @override
  Future<Result<bool>> isAdmin() async {
    return runCatching(() async {
      final role = await getUserRole();
      return role.fold(
        (final failure) => false,
        (final role) => role == 'admin',
      );
    });
  }
  
  Future<UserModel> _getUserData(final String userId) async {
    final response = await _client
        .from('users')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) {
      throw const AuthException(
        'No profile found for this account. Ask the administrator to provision your account, or re-run the user sync migration (20241116000003).',
        code: 'PROFILE_NOT_FOUND',
      );
    }

    final accountStatus = response['account_status'] as String? ?? 'active';
    if (accountStatus != 'active') {
      await _client.auth.signOut();
      throw const AuthException(
        'Your account is inactive or suspended. Please contact your administrator.',
        code: 'ACCOUNT_DISABLED',
      );
    }

    return UserModel(
      id: response['id'] as String,
      fullName: response['full_name'] as String? ?? '',
      email: response['email'] as String? ?? _client.auth.currentUser?.email,
      phone: response['phone'] as String?,
      role: response['role'] as String? ?? AppConstants.roleShopkeeper,
      accountStatus: accountStatus,
      createdAt: response['created_at'] != null
          ? DateTime.parse(response['created_at'] as String)
          : DateTime.now(),
      updatedAt: response['updated_at'] != null
          ? DateTime.parse(response['updated_at'] as String)
          : DateTime.now(),
    );
  }
}