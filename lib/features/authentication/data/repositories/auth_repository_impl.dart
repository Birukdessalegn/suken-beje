import 'package:suken_beje/features/authentication/data/datasources/firebase_auth_datasource.dart';
import 'package:suken_beje/features/authentication/domain/entities/app_user.dart';
import 'package:suken_beje/features/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);

  final FirebaseAuthDataSource _dataSource;

  @override
  Stream<String?> authStateChanges() => _dataSource.authStateChanges();

  @override
  String? get currentUid => _dataSource.currentUid;

  @override
  List<String> getLinkedProviderIds() => _dataSource.getLinkedProviderIds();

  @override
  Future<AppUser?> getUserProfile(String uid) =>
      _dataSource.getUserProfile(uid);

  @override
  Future<AppUser> saveUserProfile({
    required String uid,
    required String fullName,
    String? phoneNumber,
    String? email,
    String? activeShopId,
    String preferredLocale = 'en',
  }) {
    return _dataSource.saveUserProfile(
      uid: uid,
      fullName: fullName,
      phoneNumber: phoneNumber,
      email: email,
      activeShopId: activeShopId,
      preferredLocale: preferredLocale,
    );
  }

  @override
  Future<void> updateActiveShop(String uid, String shopId) =>
      _dataSource.updateActiveShop(uid, shopId);

  @override
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String errorMessage) onVerificationFailed,
    required void Function(String uid) onAutoVerified,
    int? forceResendingToken,
  }) {
    return _dataSource.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      onCodeSent: onCodeSent,
      onVerificationFailed: onVerificationFailed,
      onAutoVerified: onAutoVerified,
      forceResendingToken: forceResendingToken,
    );
  }

  @override
  Future<String> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) {
    return _dataSource.verifyOtp(
      verificationId: verificationId,
      smsCode: smsCode,
    );
  }

  @override
  Future<String> signInWithGoogle() => _dataSource.signInWithGoogle();

  @override
  Future<void> linkGoogleAccount() => _dataSource.linkGoogleAccount();

  @override
  Future<void> linkPhoneCredential({
    required String verificationId,
    required String smsCode,
  }) {
    return _dataSource.linkPhoneCredential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
  }

  @override
  Future<void> signOut() => _dataSource.signOut();
}
