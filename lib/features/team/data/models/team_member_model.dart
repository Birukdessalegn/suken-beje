import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/features/team/domain/entities/team_member.dart';

class TeamMemberModel extends TeamMember {
  const TeamMemberModel({
    required super.uid,
    required super.shopId,
    required super.role,
    required super.isActive,
    super.displayName,
    super.phoneNumber,
    super.email,
    super.invitedBy,
    required super.joinedAt,
    super.updatedAt,
  });

  factory TeamMemberModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String shopId,
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    return TeamMemberModel(
      uid: doc.id,
      shopId: shopId,
      role: ShopRole.fromString((data['role'] as String?) ?? 'sales_person'),
      isActive: (data['isActive'] as bool?) ?? true,
      displayName: data['displayName'] as String?,
      phoneNumber: data['phoneNumber'] as String?,
      email: data['email'] as String?,
      invitedBy: data['invitedBy'] as String?,
      joinedAt: _parseTs(data['joinedAt']),
      updatedAt: data['updatedAt'] is Timestamp
          ? (data['updatedAt'] as Timestamp).toDate().toUtc()
          : null,
    );
  }

  static DateTime _parseTs(dynamic value) {
    if (value is Timestamp) return value.toDate().toUtc();
    return DateTime.now().toUtc();
  }
}
