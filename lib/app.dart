import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/routing/app_router.dart';
import 'package:suken_beje/core/theme/app_theme.dart';
import 'package:suken_beje/features/authentication/presentation/widgets/biometric_lock_gate.dart';
import 'package:suken_beje/generated/app_localizations.dart';

class SukenBejeApp extends ConsumerWidget {
  const SukenBejeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'Suken Beje',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightThemeForLocale(locale.languageCode),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
      builder: (context, child) => BiometricLockGate(
        router: router,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
