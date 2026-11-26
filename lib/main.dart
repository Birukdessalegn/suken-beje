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

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const SukenBejeApp(),
    ),
  );
}
