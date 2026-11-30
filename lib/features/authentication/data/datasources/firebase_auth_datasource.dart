import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:suken_beje/config/firebase/firebase_config.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/authentication/data/models/app_user_model.dart';

/// Exception thrown by [FirebaseAuthDataSource] with user-friendly messages.
class AuthDataException implements Exception {
  const AuthDataException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Remote data source wrapping FirebaseAuth, GoogleSignIn, and Firestore `users`.
class FirebaseAuthDataSource {
  FirebaseAuthDataSource({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuthOverride = firebaseAuth,
        _firestoreOverride = firestore,
        _googleSignInOverride = googleSignIn;

  final FirebaseAuth? _firebaseAuthOverride;
  final FirebaseFirestore? _firestoreOverride;
  final GoogleSignIn? _googleSignInOverride;
  GoogleSignIn? _lazyGoogleSignIn;

  GoogleSignIn get _googleSignIn =>
      _googleSignInOverride ?? (_lazyGoogleSignIn ??= GoogleSignIn());

  FirebaseAuth get _auth {
    if (!FirebaseConfig.isInitialized && _firebaseAuthOverride == null) {
      final detail = FirebaseConfig.initializationError;
      throw AuthDataException(
        detail != null && detail.isNotEmpty
            ? 'Firebase init error: $detail'
            : 'Firebase is not configured yet. Please complete Firebase setup.',
        code: 'firebase-not-initialized',
      );
    }
    return _firebaseAuthOverride ?? FirebaseAuth.instance;
  }

  FirebaseFirestore get _firestore {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      final detail = FirebaseConfig.initializationError;
      throw AuthDataException(
        detail != null && detail.isNotEmpty
            ? 'Firebase init error: $detail'
            : 'Firebase is not configured yet. Please complete Firebase setup.',
        code: 'firebase-not-initialized',
      );
    }
    return _firestoreOverride ?? FirebaseFirestore.instance;
  }

  Stream<String?> authStateChanges() {
    if (!FirebaseConfig.isInitialized && _firebaseAuthOverride == null) {
      return Stream<String?>.value(null);
    }
    return _auth.authStateChanges().map((user) => user?.uid);
  }

  String? get currentUid {
    if (!FirebaseConfig.isInitialized && _firebaseAuthOverride == null) {
      return null;
    }
    return _auth.currentUser?.uid;
  }

  List<String> getLinkedProviderIds() {
    if (!FirebaseConfig.isInitialized && _firebaseAuthOverride == null) {
      return const [];
    }
    final user = _auth.currentUser;
    if (user == null) return const [];
    return user.providerData.map((info) => info.providerId).toList();
  }

  Future<AppUserModel?> getUserProfile(String uid) async {
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .get();
    if (!doc.exists) return null;
    return AppUserModel.fromFirestore(doc);
  }

  Future<AppUserModel> saveUserProfile({
    required String uid,
    required String fullName,
    String? phoneNumber,
    String? email,
    String? activeShopId,
    String preferredLocale = 'en',
  }) async {
    final now = DateTimeUtils.nowUtc();
    final existing = await getUserProfile(uid);
    final authUser = _auth.currentUser;

    final model = AppUserModel(
      uid: uid,
      fullName: fullName.trim(),
      phoneNumber: phoneNumber ?? existing?.phoneNumber ?? authUser?.phoneNumber,
      email: email ?? existing?.email ?? authUser?.email,
      activeShopId: activeShopId ?? existing?.activeShopId,
      preferredLocale: preferredLocale,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .set(model.toFirestore(isNew: existing == null), SetOptions(merge: true));

    return model;
  }

  Future<void> updateActiveShop(String uid, String shopId) async {
    await _firestore.collection(AppConstants.usersCollection).doc(uid).set(
      {
        'activeShopId': shopId,
        'updatedAt': Timestamp.fromDate(DateTimeUtils.nowUtc()),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String errorMessage) onVerificationFailed,
    required void Function(String uid) onAutoVerified,
    int? forceResendingToken,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      forceResendingToken: forceResendingToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        try {
          final result = await _auth.signInWithCredential(credential);
          final uid = result.user?.uid;
          if (uid != null) {
            onAutoVerified(uid);
          }
        } on FirebaseAuthException catch (e) {
          onVerificationFailed(_mapAuthError(e));
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        onVerificationFailed(_mapAuthError(e));
      },
      codeSent: onCodeSent,
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<String> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );
      final userCred = await _auth.signInWithCredential(credential);
      final uid = userCred.user?.uid;
      if (uid == null) {
        throw const AuthDataException('Authentication succeeded without a user ID.');
      }
      return uid;
    } on FirebaseAuthException catch (e) {
      throw AuthDataException(_mapAuthError(e), code: e.code);
    } on PlatformException catch (e) {
      throw AuthDataException(_mapPlatformAuthError(e), code: e.code);
    }
  }

  Future<String> signInWithGoogle() async {
    try {
      final UserCredential userCred;
      if (kIsWeb) {
        userCred = await _auth.signInWithPopup(GoogleAuthProvider());
      } else {
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          throw const AuthDataException(
            'Google sign-in was cancelled.',
            code: 'cancelled',
          );
        }
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        userCred = await _auth.signInWithCredential(credential);
      }

      final uid = userCred.user?.uid;
      if (uid == null) {
        throw const AuthDataException('Google sign-in returned no user ID.');
      }
      return uid;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'account-exists-with-different-credential') {
        throw const AuthDataException(
          'An account already exists with this email. Sign in with your phone number and link Google in Settings.',
          code: 'account-exists-with-different-credential',
        );
      }
      throw AuthDataException(_mapAuthError(e), code: e.code);
    } on PlatformException catch (e) {
      throw AuthDataException(_mapPlatformAuthError(e), code: e.code);
    }
  }

  Future<void> linkGoogleAccount() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw const AuthDataException('You must be signed in to link an account.');
    }

    try {
      String? linkedEmail;
      if (kIsWeb) {
        final result = await currentUser.linkWithPopup(GoogleAuthProvider());
        linkedEmail = result.user?.email;
      } else {
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          throw const AuthDataException(
            'Google sign-in was cancelled.',
            code: 'cancelled',
          );
        }
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        await currentUser.linkWithCredential(credential);
        linkedEmail = googleUser.email;
      }

      if (linkedEmail != null && linkedEmail.isNotEmpty) {
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(currentUser.uid)
            .set(
          {
            'email': linkedEmail,
            'updatedAt': Timestamp.fromDate(DateTimeUtils.nowUtc()),
          },
          SetOptions(merge: true),
        );
      }
    } on FirebaseAuthException catch (e) {
      throw AuthDataException(_mapAuthError(e), code: e.code);
    } on PlatformException catch (e) {
      throw AuthDataException(_mapPlatformAuthError(e), code: e.code);
    }
  }

  Future<void> linkPhoneCredential({
    required String verificationId,
    required String smsCode,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw const AuthDataException('You must be signed in to link a phone number.');
    }

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );
      final linked = await currentUser.linkWithCredential(credential);
      final phone = linked.user?.phoneNumber;
      if (phone != null) {
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(currentUser.uid)
            .set(
          {
            'phoneNumber': phone,
            'updatedAt': Timestamp.fromDate(DateTimeUtils.nowUtc()),
          },
          SetOptions(merge: true),
        );
      }
    } on FirebaseAuthException catch (e) {
      throw AuthDataException(_mapAuthError(e), code: e.code);
    } on PlatformException catch (e) {
      throw AuthDataException(_mapPlatformAuthError(e), code: e.code);
    }
  }

  Future<void> signOut() async {
    if (!kIsWeb && _lazyGoogleSignIn != null && await _lazyGoogleSignIn!.isSignedIn()) {
      await _lazyGoogleSignIn!.signOut();
    }
    await _auth.signOut();
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'user-disabled':
        return 'Your account is not registered. Please contact support.';
      case 'invalid-phone-number':
        return 'The phone number format is invalid.';
      case 'invalid-verification-code':
        return 'Invalid verification code. Please check and try again.';
      case 'session-expired':
        return 'The verification code has expired. Please request a new one.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'credential-already-in-use':
        return 'This account is already linked to another user.';
      case 'provider-already-linked':
        return 'This sign-in method is already linked to your account.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network and try again.';
      case 'requires-recent-login':
        return 'For your security, please sign out and sign in again before making this change.';
      default:
        return 'Authentication failed. Please try again or contact support.';
    }
  }

  String _mapPlatformAuthError(PlatformException e) {
    final code = e.code.toLowerCase();
    final msg = (e.message ?? '').toLowerCase();
    if (code == 'sign_in_canceled' || code == 'canceled') {
      return 'Google sign-in was cancelled.';
    }
    if (code.contains('network') || msg.contains('network')) {
      return 'No internet connection. Please check your network and try again.';
    }
    return 'Google sign-in could not be completed. Please try again or use your phone number.';
  }
}
