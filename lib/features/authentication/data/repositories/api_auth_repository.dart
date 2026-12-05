import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/core/utils/error_formatter.dart';
import 'package:suken_beje/features/authentication/data/datasources/api_auth_datasource.dart';
import 'package:suken_beje/features/authentication/data/datasources/firebase_auth_datasource.dart';
import 'package:suken_beje/features/authentication/domain/entities/app_user.dart';
import 'package:suken_beje/features/authentication/domain/repositories/auth_repository.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(ApiClient api) : _ds = ApiAuthDataSource(api);

  final ApiAuthDataSource _ds;

  @override
  Stream<String?> authStateChanges() => _ds.authStateChanges();

  @override
  String? get currentUid => _ds.currentUid;

  @override
  List<String> getLinkedProviderIds() => _ds.getLinkedProviderIds();

  @override
  Future<AppUser?> getUserProfile(String uid) => _ds.getUserProfile(uid);

  @override
  Future<AppUser> saveUserProfile({
    required String uid,
    required String fullName,
    String? phoneNumber,
    String? email,
    String? activeShopId,
    String preferredLocale = 'en',
  }) {
    return _ds.saveUserProfile(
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
      _ds.updateActiveShop(uid, shopId);

  Future<void> sendEmailOtp(String email) => _ds.sendEmailOtp(email);

  Future<String> verifyEmailOtp({
    required String email,
    required String code,
  }) =>
      _ds.verifyEmailOtp(email: email, code: code);

  Future<String> verifyInvitationCode({
    String? email,
    String? phoneNumber,
    required String code,
  }) =>
      _ds.verifyInvitationCode(
        email: email,
        phoneNumber: phoneNumber,
        code: code,
      );

  Future<void> linkEmailVerify({
    required String email,
    required String code,
  }) =>
      _ds.linkEmailWithOtp(email: email, code: code);

  @override
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String errorMessage) onVerificationFailed,
    required void Function(String uid) onAutoVerified,
    int? forceResendingToken,
  }) async {
    try {
      await _ds.sendSmsOtp(phoneNumber);
      onCodeSent(phoneNumber, null);
    } catch (e) {
      onVerificationFailed(ErrorFormatter.friendlyMessage(e));
    }
  }

  @override
  Future<String> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) {
    return _ds.verifySmsOtp(phoneNumber: verificationId, code: smsCode);
  }

  @override
  Future<String> signInWithGoogle() {
    throw const AuthDataException(
      'Please sign in using Email OTP or Phone Number.',
    );
  }

  @override
  Future<void> linkGoogleAccount() {
    throw const AuthDataException(
      'Please link your email using Email OTP.',
    );
  }

  @override
  Future<void> linkPhoneCredential({
    required String verificationId,
    required String smsCode,
  }) {
    return _ds.linkPhoneWithOtp(phoneNumber: verificationId, code: smsCode);
  }

  @override
  Future<void> signOut() => _ds.signOut();
}
