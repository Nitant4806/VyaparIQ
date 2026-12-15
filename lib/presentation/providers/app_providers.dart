import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import '../../core/errors/failure.dart';
import '../../data/models/business_model.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/analytics_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/business_repository.dart';
import '../../data/repositories/report_repository.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../data/services/analytics_service.dart';
import '../../data/services/import_service.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/pdf_service.dart';
import '../../di/injection.dart';

// Repository Providers
final authRepositoryProvider = Provider<AuthRepository>((final ref) => getIt<AuthRepository>());
final businessRepositoryProvider = Provider<BusinessRepository>((final ref) => getIt<BusinessRepository>());
final transactionRepositoryProvider = Provider<TransactionRepository>((final ref) => getIt<TransactionRepository>());
final reportRepositoryProvider = Provider<ReportRepository>((final ref) => getIt<ReportRepository>());
final analyticsRepositoryProvider = Provider<AnalyticsRepository>((final ref) => getIt<AnalyticsRepository>());

// Service Providers
final analyticsServiceProvider = Provider<AnalyticsService>((final ref) => getIt<AnalyticsService>());
final pdfServiceProvider = Provider<PdfService>((final ref) => getIt<PdfService>());
final importServiceProvider = Provider<ImportService>((final ref) => getIt<ImportService>());
final notificationServiceProvider = Provider<NotificationService>((final ref) => getIt<NotificationService>());

// Auth version notifier for router refresh
class AuthVersionNotifier extends ChangeNotifier {
  int _version = 0;
  int get version => _version;
  
  void bump() {
    _version++;
    notifyListeners();
  }
}

final authVersionProvider = Provider<AuthVersionNotifier>((final ref) {
  final notifier = AuthVersionNotifier();
  ref.onDispose(notifier.dispose);
  return notifier;
});

// App State Providers
final themeModeProvider = StateProvider<ThemeMode>((final ref) => ThemeMode.system);
final localeProvider = StateProvider<Locale>((final ref) => const Locale('en'));

final currentUserProvider = StateProvider<UserModel?>((final ref) => null);
final currentBusinessProvider = StateProvider<BusinessModel?>((final ref) => null);
final userRoleProvider = StateProvider<String>((final ref) => 'shopkeeper');

final isLoadingProvider = StateProvider<bool>((final ref) => false);
final errorProvider = StateProvider<String?>((final ref) => null);

// Auth State Notifier
class AuthStateNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthRepository _authRepository;
  final AuthVersionNotifier _authVersion;
  
  AuthStateNotifier(this._authRepository, this._authVersion) : super(const AsyncValue.loading()) {
    _checkAuthState();
  }
  
  void _bumpVersion() {
    _authVersion.bump();
  }
  
  Future<void> _checkAuthState() async {
    final result = await _authRepository.getCurrentUser();
    state = result.fold(
      (final failure) => const AsyncValue.data(null),
      AsyncValue.data,
    );
    _bumpVersion();
  }
  
  Future<void> signIn(final String email, final String password) async {
    state = const AsyncValue.loading();
    final result = await _authRepository.signInWithEmail(email, password);
    state = result.fold(
      (final failure) => AsyncValue.error(failure, StackTrace.current),
      AsyncValue.data,
    );
    result.fold(
      (final failure) => throw failure,
      (final _) {},
    );
    _bumpVersion();
  }
  
  Future<void> signOut() async {
    await _authRepository.signOut();
    state = const AsyncValue.data(null);
    _bumpVersion();
  }
  
  void updateUser(final UserModel user) {
    state = AsyncValue.data(user);
    _bumpVersion();
  }

  Future<void> sendOtp(final String phone) async {
    state = const AsyncValue.loading();
    final result = await _authRepository.sendOtp(phone);
    state = result.fold(
      (final failure) => AsyncValue.error(failure, StackTrace.current),
      (final _) => const AsyncValue.data(null),
    );
    result.fold(
      (final failure) => throw failure,
      (final _) {},
    );
  }

  Future<void> verifyOtp(final String phone, final String otp) async {
    state = const AsyncValue.loading();
    final result = await _authRepository.verifyOtp(phone, otp);
    Failure? verifyFailure;
    result.fold(
      (final failure) {
        verifyFailure = failure;
        state = AsyncValue.error(failure, StackTrace.current);
      },
      (final _) {},
    );
    if (verifyFailure != null) {
      throw verifyFailure!;
    }
    await _checkAuthState();
  }

  Future<void> resetPassword(final String email) async {
    state = const AsyncValue.loading();
    final result = await _authRepository.resetPassword(email);
    state = result.fold(
      (final failure) => AsyncValue.error(failure, StackTrace.current),
      (final _) => const AsyncValue.data(null),
    );
    result.fold(
      (final failure) => throw failure,
      (final _) {},
    );
  }
}

final authStateProvider = StateNotifierProvider<AuthStateNotifier, AsyncValue<UserModel?>>((final ref) {
  return AuthStateNotifier(
    ref.watch(authRepositoryProvider),
    ref.watch(authVersionProvider),
  );
});

// Business State Notifier
class BusinessStateNotifier extends StateNotifier<AsyncValue<List<BusinessModel>>> {
  final BusinessRepository _businessRepository;
  
  BusinessStateNotifier(this._businessRepository) : super(const AsyncValue.loading());
  
  Future<void> loadBusinesses({final String? status}) async {
    state = const AsyncValue.loading();
    final result = await _businessRepository.getAllBusinesses(status: status);
    state = result.fold(
      (final failure) => AsyncValue.error(failure, StackTrace.current),
      AsyncValue.data,
    );
  }
  
  Future<void> loadUserBusinesses(final String userId) async {
    state = const AsyncValue.loading();
    final result = await _businessRepository.getBusinessesForUser(userId);
    state = result.fold(
      (final failure) => AsyncValue.error(failure, StackTrace.current),
      AsyncValue.data,
    );
  }
  
  Future<Result<BusinessModel>> createBusiness(final BusinessModel business) async {
    return _businessRepository.createBusiness(business);
  }
  
  Future<Result<BusinessModel>> updateBusiness(final String id, final Map<String, dynamic> updates) async {
    return _businessRepository.updateBusiness(id, updates);
  }
}

final businessStateProvider = StateNotifierProvider<BusinessStateNotifier, AsyncValue<List<BusinessModel>>>((final ref) {
  return BusinessStateNotifier(ref.watch(businessRepositoryProvider));
});

final selectedBusinessProvider = StateProvider<BusinessModel?>((final ref) => null);

// Connectivity Provider
final connectivityProvider = StreamProvider<bool>((final ref) async* {
  // Would use connectivity_plus to monitor network
  yield true;
});

