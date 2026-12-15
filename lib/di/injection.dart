import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/network/supabase_client.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/business_repository.dart';
import '../data/repositories/transaction_repository.dart';
import '../data/repositories/report_repository.dart';
import '../data/repositories/analytics_repository.dart';
import '../data/services/analytics_service.dart';
import '../data/services/pdf_service.dart';
import '../data/services/import_service.dart';
import '../data/services/notification_service.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Core
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);
  getIt.registerLazySingleton<SupabaseClient>(() => SupabaseConfig.client);
  getIt.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());
  
  // Repositories
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(getIt()));
  getIt.registerLazySingleton<BusinessRepository>(() => BusinessRepositoryImpl(getIt()));
  getIt.registerLazySingleton<TransactionRepository>(() => TransactionRepositoryImpl(getIt()));
  getIt.registerLazySingleton<ReportRepository>(() => ReportRepositoryImpl(getIt()));
  getIt.registerLazySingleton<AnalyticsRepository>(() => AnalyticsRepositoryImpl(getIt()));
  
  // Services
  getIt.registerLazySingleton<AnalyticsService>(() => AnalyticsServiceImpl(getIt()));
  getIt.registerLazySingleton<PdfService>(() => PdfServiceImpl(getIt()));
  getIt.registerLazySingleton<ImportService>(() => ImportServiceImpl(getIt()));
  getIt.registerLazySingleton<NotificationService>(() => NotificationServiceImpl(getIt()));
}
