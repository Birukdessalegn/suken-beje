import 'dart:ui';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/app.dart';
import 'package:suken_beje/config/firebase/firebase_config.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DateTimeUtils.initialize();

  final sharedPreferences = await SharedPreferences.getInstance();
  await FirebaseConfig.initialize();

  if (!kIsWeb && FirebaseConfig.isInitialized) {
    FlutterError.onError = (errorDetails) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const SukenBejeApp(),
    ),
  );
}
