import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:suken_beje/firebase_options.dart';

/// Handles Firebase initialization and Firestore offline persistence setup.
///
/// To connect your own Firebase project, run `flutterfire configure` to
/// generate `firebase_options.dart` and pass `DefaultFirebaseOptions.currentPlatform`
/// to `Firebase.initializeApp()`, or place `google-services.json` (Android) and
/// `GoogleService-Info.plist` (iOS) in the respective platform directories.
abstract final class FirebaseConfig {
  static bool _isInitialized = false;
  static String? _initializationError;

  static bool get isInitialized => _isInitialized;
  static String? get initializationError => _initializationError;

  static Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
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
