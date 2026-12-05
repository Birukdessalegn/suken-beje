import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/features/authentication/domain/entities/app_user.dart';

class ApiAuthDataSource {
  ApiAuthDataSource(this._api);

  final ApiClient _api;
  AppUser? _cachedUser;

  Stream<String?> authStateChanges() => _api.authStateChanges;

  String? get currentUid => _api.currentUid;

  List<String> getLinkedProviderIds() {
    final ids = <String>[];
    if (_cachedUser?.phoneNumber != null &&
        _cachedUser!.phoneNumber!.isNotEmpty) {
      ids.add('phone');
    }
    if (_cachedUser?.email != null && _cachedUser!.email!.isNotEmpty) {
      ids.add('email');
    }
    return ids;
  }

  Future<AppUser?> getUserProfile(String uid) async {
    if (_api.token == null) return null;
    try {
      final data = await _api.get('/auth/me') as Map<String, dynamic>;
      final user = _userFromJson(data);
      _cachedUser = user;
      return user;
    } on ApiException catch (e) {
      if (e.statusCode == 404 || e.statusCode == 401) return null;
      rethrow;
    }
  }

  Future<AppUser> saveUserProfile({
    required String uid,
    required String fullName,
    String? phoneNumber,
    String? email,
    String? activeShopId,
    String preferredLocale = 'en',
  }) async {
    final data = await _api.put(
      '/auth/me',
      body: {
        'fullName': fullName,
        if (phoneNumber != null) 'phoneNumber': phoneNumber,
        if (email != null) 'email': email,
        if (activeShopId != null) 'activeShopId': activeShopId,
        'preferredLocale': preferredLocale,
      },
    ) as Map<String, dynamic>;
    final user = _userFromJson(data);
    _cachedUser = user;
    return user;
  }

  Future<void> updateActiveShop(String uid, String shopId) async {
    await _api.put('/auth/me', body: {'activeShopId': shopId});
  }

  Future<void> sendEmailOtp(String email) async {
    await _api.post('/auth/email-otp/send', body: {'email': email.trim()});
  }

  Future<String> verifyEmailOtp({
    required String email,
    required String code,
  }) async {
    final data = await _api.post(
      '/auth/email-otp/verify',
      body: {'email': email.trim(), 'code': code.trim()},
    ) as Map<String, dynamic>;
    final token = data['token'] as String;
    final user = _userFromJson(data['user'] as Map<String, dynamic>);
    _cachedUser = user;
    await _api.saveSession(token: token, uid: user.uid);
    return user.uid;
  }

  Future<String> verifyInvitationCode({
    String? email,
    String? phoneNumber,
    required String code,
  }) async {
    final data = await _api.post(
      '/invitations/verify-code',
      body: {
        if (email != null) 'email': email.trim().toLowerCase(),
        if (phoneNumber != null) 'phoneNumber': phoneNumber.trim(),
        'code': code.trim(),
      },
    ) as Map<String, dynamic>;
    final token = data['token'] as String;
    final user = _userFromJson(data['user'] as Map<String, dynamic>);
    _cachedUser = user;
    await _api.saveSession(token: token, uid: user.uid);
    return data['shopId'] as String;
  }

  Future<void> sendSmsOtp(String phoneNumber) async {
    await _api.post(
      '/auth/sms-otp/send',
      body: {'phoneNumber': phoneNumber.trim()},
    );
  }

  Future<String> verifySmsOtp({
    required String phoneNumber,
    required String code,
  }) async {
    final data = await _api.post(
      '/auth/sms-otp/verify',
      body: {'phoneNumber': phoneNumber.trim(), 'code': code.trim()},
    ) as Map<String, dynamic>;
    final token = data['token'] as String;
    final user = _userFromJson(data['user'] as Map<String, dynamic>);
    _cachedUser = user;
    await _api.saveSession(token: token, uid: user.uid);
    return user.uid;
  }

  Future<void> linkEmailWithOtp({
    required String email,
    required String code,
  }) async {
    final data = await _api.post(
      '/auth/link-email/verify',
      body: {'email': email.trim(), 'code': code.trim()},
    ) as Map<String, dynamic>;
    _cachedUser = _userFromJson(data);
  }

  Future<void> linkPhoneWithOtp({
    required String phoneNumber,
    required String code,
  }) async {
    final data = await _api.post(
      '/auth/link-phone/verify',
      body: {'phoneNumber': phoneNumber.trim(), 'code': code.trim()},
    ) as Map<String, dynamic>;
    _cachedUser = _userFromJson(data);
  }

  Future<void> signOut() async {
    _cachedUser = null;
    await _api.clearSession();
  }

  AppUser _userFromJson(Map<String, dynamic> json) {
    final createdAt =
        DateTime.tryParse(json['created_at'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    final updatedAt =
        DateTime.tryParse(json['updated_at'] as String? ?? '')?.toUtc() ??
            createdAt;
    return AppUser(
      uid: json['uid'] as String,
      fullName: (json['full_name'] as String?) ?? '',
      phoneNumber: json['phone_number'] as String?,
      email: json['email'] as String?,
      activeShopId: json['active_shop_id'] as String?,
      preferredLocale: (json['preferred_locale'] as String?) ?? 'en',
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
