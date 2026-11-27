import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/features/team/domain/entities/audit_log_entry.dart';
import 'package:suken_beje/features/team/domain/entities/shop_invitation.dart';
import 'package:suken_beje/features/team/domain/entities/team_member.dart';

abstract interface class TeamRepository {
  Stream<List<TeamMember>> watchMembers(String shopId);

  Stream<List<ShopInvitation>> watchInvitations(String shopId);

  Stream<List<AuditLogEntry>> watchAuditLogs(String shopId);

  Future<ShopInvitation> createInvitation({
    required String shopId,
    required ShopRole role,
    required String invitedBy,
    String? phoneNumber,
    String? email,
  });

  Future<void> revokeInvitation({
    required String shopId,
    required String invitationId,
    required String actorId,
  });

  Future<void> updateMemberRole({
    required String shopId,
    required String memberUid,
    required ShopRole newRole,
    required String actorId,
  });

  Future<void> setMemberActive({
    required String shopId,
    required String memberUid,
    required bool isActive,
    required String actorId,
  });

  Stream<List<ShopInvitation>> watchPendingInvitationsForUser({
    String? phoneNumber,
    String? email,
  });

  Future<void> acceptInvitation({
    required ShopInvitation invitation,
    required String uid,
    required String displayName,
    String? phoneNumber,
    String? email,
  });
}
