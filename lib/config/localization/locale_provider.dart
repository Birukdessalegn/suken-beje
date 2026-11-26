import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/core/constants/app_constants.dart';

/// Supported application locales.
enum AppLocale {
  english('en', 'English'),
  amharic('am', 'አማርኛ');

  const AppLocale(this.code, this.displayName);

  final String code;
  final String displayName;

  Locale get locale => Locale(code);

  static AppLocale fromCode(String? code) {
    return AppLocale.values.firstWhere(
      (item) => item.code == code,
      orElse: () => AppLocale.english,
    );
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier(this._prefs)
      : super(
          AppLocale.fromCode(_prefs.getString(AppConstants.prefLocaleCode))
              .locale,
        );

  final SharedPreferences _prefs;

  Future<void> setLocale(AppLocale appLocale) async {
    state = appLocale.locale;
    await _prefs.setString(AppConstants.prefLocaleCode, appLocale.code);
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocaleNotifier(prefs);
});
