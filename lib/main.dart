import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/constants/app_constants.dart';
import 'core/l10n/app_localizations.dart';
import 'core/network/supabase_client.dart';
import 'core/theme/app_theme.dart';
import 'di/injection.dart';
import 'presentation/providers/app_providers.dart';
import 'presentation/routes/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  
  // Initialize Supabase
  await SupabaseConfig.initialize();
  
  // Initialize Firebase (gracefully skip if not configured yet)
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase configuration files (google-services.json / GoogleService-Info.plist) not present
  }
  
  // Initialize dependencies
  await configureDependencies();
  
  runApp(const ProviderScope(child: VyaparIQApp()));
}

class VyaparIQApp extends ConsumerWidget {
  const VyaparIQApp({super.key});

  static final ThemeData _lightTheme = AppTheme.lightTheme.copyWith(
    textTheme: GoogleFonts.plusJakartaSansTextTheme(AppTheme.lightTheme.textTheme),
  );
  static final ThemeData _darkTheme = AppTheme.darkTheme.copyWith(
    textTheme: GoogleFonts.plusJakartaSansTextTheme(AppTheme.darkTheme.textTheme),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        GlobalWidgetsLocalizations.delegate,
        FallbackCupertinoLocalizationsDelegate(),
      ],
      routerConfig: router,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(MediaQuery.of(context).textScaler.scale(1.0).clamp(0.85, 1.15)),
          ),
          child: child!,
        );
      },
    );
  }
}
