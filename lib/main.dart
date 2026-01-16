import 'package:alsaqr/core/assets/app_assets.dart';
import 'package:alsaqr/core/env_keys/app_env_keys.dart';
import 'package:alsaqr/core/localization/app_locale.dart';
import 'package:alsaqr/core/router/app_routers.dart';
import 'package:alsaqr/core/shared_prefs/shared_prefs_provider.dart';
import 'package:alsaqr/core/themes/mode_provider/app_mode_provider.dart';
import 'package:alsaqr/core/themes/app_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: AppAssets.envPath);

  await Supabase.initialize(
    url: dotenv.env[AppEnvKeys.supabaseUrl]!,
    anonKey: dotenv.env[AppEnvKeys.supabaseAnonKey]!,
  );

  await EasyLocalization.ensureInitialized();

  // Initialize SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();

  // Request Location Permission on Start
  await Geolocator.requestPermission();

  runApp(
    EasyLocalization(
      fallbackLocale: const Locale(AppLocale.ar),
      saveLocale: true,
      supportedLocales: const [Locale(AppLocale.en), Locale(AppLocale.ar)],
      path: AppAssets.translationPath,
      child: ProviderScope(
        overrides: [
          // Override the provider with the initialized instance
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(appModeProvider);

    return ScreenUtilInit(
      designSize: const Size(375, 812), // iPhone 11 Pro design size
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp.router(
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          theme: AppThemes.lightTheme,
          darkTheme: AppThemes.darkTheme,
          themeMode: themeMode,
          routerConfig: ref.watch(appRouterProvider),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
