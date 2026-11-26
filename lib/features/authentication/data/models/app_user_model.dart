import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/features/authentication/domain/entities/app_user.dart';

/// Firestore data model for [AppUser].
class AppUserModel extends AppUser {
  const AppUserModel({
    required super.uid,
    required super.fullName,
    super.phoneNumber,
    super.email,
    super.activeShopId,
    super.preferredLocale,
    required super.createdAt,
    required super.updatedAt,
  });

  factory AppUserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return AppUserModel(
      uid: doc.id,
      fullName: (data['fullName'] as String?) ?? '',
      phoneNumber: data['phoneNumber'] as String?,
      email: data['email'] as String?,
      activeShopId: data['activeShopId'] as String?,
      preferredLocale: (data['preferredLocale'] as String?) ?? 'en',
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore({bool isNew = false}) {
    return {
      'fullName': fullName.trim(),
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (email != null) 'email': email,
      if (activeShopId != null) 'activeShopId': activeShopId,
      'preferredLocale': preferredLocale,
      if (isNew) 'createdAt': Timestamp.fromDate(createdAt.toUtc()),
      'updatedAt': Timestamp.fromDate(updatedAt.toUtc()),
    };
  }

  static DateTime _parseTimestamp(dynamic value) {
    if (value is Timestamp) {
      return value.toDate().toUtc();
    }
    return DateTime.now().toUtc();
  }
}
