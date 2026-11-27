import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/features/team/data/datasources/firestore_team_datasource.dart';
import 'package:suken_beje/features/team/domain/entities/audit_log_entry.dart';
import 'package:suken_beje/features/team/domain/entities/shop_invitation.dart';
import 'package:suken_beje/features/team/domain/entities/team_member.dart';
import 'package:suken_beje/features/team/domain/repositories/team_repository.dart';

class TeamRepositoryImpl implements TeamRepository {
  TeamRepositoryImpl(this._datasource);

  final FirestoreTeamDataSource _datasource;

  @override
  Stream<List<TeamMember>> watchMembers(String shopId) =>
      _datasource.watchMembers(shopId);

  @override
  Stream<List<ShopInvitation>> watchInvitations(String shopId) =>
      _datasource.watchInvitations(shopId);

  @override
  Stream<List<AuditLogEntry>> watchAuditLogs(String shopId) =>
      _datasource.watchAuditLogs(shopId);

  @override
  Future<ShopInvitation> createInvitation({
    required String shopId,
    required ShopRole role,
    required String invitedBy,
    String? phoneNumber,
    String? email,
  }) {
    return _datasource.createInvitation(
      shopId: shopId,
      role: role,
      invitedBy: invitedBy,
      phoneNumber: phoneNumber,
      email: email,
    );
  }

  @override
  Future<void> revokeInvitation({
    required String shopId,
    required String invitationId,
    required String actorId,
  }) {
    return _datasource.revokeInvitation(
      shopId: shopId,
      invitationId: invitationId,
      actorId: actorId,
    );
  }

  @override
  Future<void> updateMemberRole({
    required String shopId,
    required String memberUid,
    required ShopRole newRole,
    required String actorId,
  }) {
    return _datasource.updateMemberRole(
      shopId: shopId,
      memberUid: memberUid,
      newRole: newRole,
      actorId: actorId,
    );
  }

  @override
  Future<void> setMemberActive({
    required String shopId,
    required String memberUid,
    required bool isActive,
    required String actorId,
  }) {
    return _datasource.setMemberActive(
      shopId: shopId,
      memberUid: memberUid,
      isActive: isActive,
      actorId: actorId,
    );
  }

  @override
  Stream<List<ShopInvitation>> watchPendingInvitationsForUser({
    String? phoneNumber,
    String? email,
  }) {
    return _datasource.watchPendingInvitationsForUser(
      phoneNumber: phoneNumber,
      email: email,
    );
  }

  @override
  Future<void> acceptInvitation({
    required ShopInvitation invitation,
    required String uid,
    required String displayName,
    String? phoneNumber,
    String? email,
  }) {
    return _datasource.acceptInvitation(
      invitation: invitation,
      uid: uid,
      displayName: displayName,
      phoneNumber: phoneNumber,
      email: email,
    );
  }
}
