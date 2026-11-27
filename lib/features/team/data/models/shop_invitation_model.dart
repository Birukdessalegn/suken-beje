import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/features/team/domain/entities/shop_invitation.dart';

class ShopInvitationModel extends ShopInvitation {
  const ShopInvitationModel({
    required super.id,
    required super.shopId,
    super.shopName,
    super.email,
    super.phoneNumber,
    required super.role,
    required super.status,
    required super.invitedBy,
    required super.expiresAt,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ShopInvitationModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    String? shopName,
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    final shopId = doc.reference.parent.parent?.id ?? '';
    return ShopInvitationModel(
      id: doc.id,
      shopId: shopId,
      shopName: shopName,
      email: data['email'] as String?,
      phoneNumber: data['phoneNumber'] as String?,
      role: ShopRole.fromString((data['role'] as String?) ?? 'sales_person'),
      status: InvitationStatus.fromString(data['status'] as String?),
      invitedBy: (data['invitedBy'] as String?) ?? '',
      expiresAt: _parseTs(data['expiresAt']),
      createdAt: _parseTs(data['createdAt']),
      updatedAt: _parseTs(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      if (email != null && email!.trim().isNotEmpty) 'email': email!.trim(),
      if (phoneNumber != null && phoneNumber!.trim().isNotEmpty)
        'phoneNumber': phoneNumber!.trim(),
      'role': role.value,
      'status': status.value,
      'invitedBy': invitedBy,
      'expiresAt': Timestamp.fromDate(expiresAt.toUtc()),
      'createdAt': Timestamp.fromDate(createdAt.toUtc()),
      'updatedAt': Timestamp.fromDate(updatedAt.toUtc()),
    };
  }

  static DateTime _parseTs(dynamic value) {
    if (value is Timestamp) return value.toDate().toUtc();
    return DateTime.now().toUtc();
  }
}
