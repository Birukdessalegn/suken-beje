import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:suken_beje/firebase_options.dart';

/// Handles Firebase initialization and Firestore offline persistence setup.
abstract final class FirebaseConfig {
  static bool _isInitialized = false;
  static String? _initializationError;

  static bool get isInitialized => _isInitialized;
  static String? get initializationError => _initializationError;

  static Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      if (Firebase.apps.isEmpty) {
        try {
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
            // On Android, google-services.json + com.google.gms.google-services
            // already provides native [DEFAULT] config; calling initializeApp()
            // without options avoids duplicate-app conflicts on release builds.
            await Firebase.initializeApp();
          } else {
            await Firebase.initializeApp(
              options: DefaultFirebaseOptions.currentPlatform,
            );
          }
        } catch (e) {
          final msg = e.toString().toLowerCase();
          if (!msg.contains('duplicate-app') && !msg.contains('already exists')) {
            rethrow;
          }
        }
      }

      try {
        FirebaseFirestore.instance.settings = const Settings(
          persistenceEnabled: true,
          cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Firestore settings warning: $e');
        }
      }

      _isInitialized = true;
      _initializationError = null;
    } catch (e, stack) {
      _isInitialized = false;
      _initializationError = e.toString();
      if (kDebugMode) {
        debugPrint('Firebase initialization failed: $e\n$stack');
      }
    }
  }
}
