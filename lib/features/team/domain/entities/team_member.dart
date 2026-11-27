import 'package:equatable/equatable.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';

/// Represents a shop team member (`shops/{shopId}/members/{uid}`).
class TeamMember extends Equatable {
  const TeamMember({
    required this.uid,
    required this.shopId,
    required this.role,
    required this.isActive,
    this.displayName,
    this.phoneNumber,
    this.email,
    this.invitedBy,
    required this.joinedAt,
    this.updatedAt,
  });

  final String uid;
  final String shopId;
  final ShopRole role;
  final bool isActive;
  final String? displayName;
  final String? phoneNumber;
  final String? email;
  final String? invitedBy;
  final DateTime joinedAt;
  final DateTime? updatedAt;

  String get bestLabel {
    if (displayName != null && displayName!.trim().isNotEmpty) {
      return displayName!.trim();
    }
    if (phoneNumber != null && phoneNumber!.trim().isNotEmpty) {
      return phoneNumber!.trim();
    }
    if (email != null && email!.trim().isNotEmpty) {
      return email!.trim();
    }
    return uid;
  }

  @override
  List<Object?> get props => [
        uid,
        shopId,
        role,
        isActive,
        displayName,
        phoneNumber,
        email,
        invitedBy,
        joinedAt,
        updatedAt,
      ];
}
