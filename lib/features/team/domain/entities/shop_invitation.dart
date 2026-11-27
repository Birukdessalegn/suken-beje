import 'package:equatable/equatable.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';

enum InvitationStatus {
  pending('pending'),
  accepted('accepted'),
  revoked('revoked'),
  expired('expired');

  const InvitationStatus(this.value);
  final String value;

  static InvitationStatus fromString(String? value) {
    return InvitationStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => InvitationStatus.pending,
    );
  }
}

/// Invitation to join a shop (`shops/{shopId}/invitations/{invitationId}`).
class ShopInvitation extends Equatable {
  const ShopInvitation({
    required this.id,
    required this.shopId,
    this.shopName,
    this.email,
    this.phoneNumber,
    required this.role,
    required this.status,
    required this.invitedBy,
    required this.expiresAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String shopId;
  final String? shopName;
  final String? email;
  final String? phoneNumber;
  final ShopRole role;
  final InvitationStatus status;
  final String invitedBy;
  final DateTime expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isExpired =>
      status == InvitationStatus.expired ||
      DateTime.now().toUtc().isAfter(expiresAt);

  String get recipientLabel => phoneNumber ?? email ?? 'Unknown';

  @override
  List<Object?> get props => [
        id,
        shopId,
        shopName,
        email,
        phoneNumber,
        role,
        status,
        invitedBy,
        expiresAt,
        createdAt,
        updatedAt,
      ];
}
