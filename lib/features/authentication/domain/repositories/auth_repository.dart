import 'package:suken_beje/features/authentication/domain/entities/app_user.dart';

/// Contract for authentication, account linking, and user profile operations.
abstract interface class AuthRepository {
  /// Stream of the currently authenticated user ID, or `null` if signed out.
  Stream<String?> authStateChanges();

  /// Returns the current authenticated user ID synchronously, if any.
  String? get currentUid;

  /// Returns the provider IDs linked to the current Firebase user (e.g. `phone`, `google.com`).
  List<String> getLinkedProviderIds();

  /// Fetches the user profile from Firestore `users/{uid}`.
  Future<AppUser?> getUserProfile(String uid);

  /// Creates or updates the user profile in Firestore `users/{uid}`.
  Future<AppUser> saveUserProfile({
    required String uid,
    required String fullName,
    String? phoneNumber,
    String? email,
    String? activeShopId,
    String preferredLocale = 'en',
  });

  /// Updates the user's last active shop ID.
  Future<void> updateActiveShop(String uid, String shopId);

  /// Starts Firebase Phone Authentication and delivers callbacks.
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String errorMessage) onVerificationFailed,
    required void Function(String uid) onAutoVerified,
    int? forceResendingToken,
  });

  /// Verifies an SMS OTP code and signs in. Returns the authenticated `uid`.
  Future<String> verifyOtp({
    required String verificationId,
    required String smsCode,
  });

  /// Signs in with Google, handling account-exists-with-different-credential safely.
  Future<String> signInWithGoogle();

  /// Links a Google account to the currently signed-in user.
  Future<void> linkGoogleAccount();

  /// Links a Phone credential to the currently signed-in user.
  Future<void> linkPhoneCredential({
    required String verificationId,
    required String smsCode,
  });

  /// Signs out from Firebase and Google Sign-In.
  Future<void> signOut();
}
