import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/features/team/domain/entities/audit_log_entry.dart';
import 'package:suken_beje/features/team/domain/entities/shop_invitation.dart';
import 'package:suken_beje/features/team/domain/entities/team_member.dart';
import 'package:suken_beje/features/team/domain/repositories/team_repository.dart';

class ApiTeamRepository implements TeamRepository {
  ApiTeamRepository(this._api);

  final ApiClient _api;

  @override
  Stream<List<TeamMember>> watchMembers(String shopId) {
    return _api.watchTopic('members_$shopId', () async {
      if (_api.token == null) return const <TeamMember>[];
      final list =
          await _api.get('/shops/$shopId/team/members') as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map((json) => _memberFromJson(json, shopId))
          .toList();
    });
  }

  @override
  Stream<List<ShopInvitation>> watchInvitations(String shopId) {
    return _api.watchTopic('invitations_$shopId', () async {
      if (_api.token == null) return const <ShopInvitation>[];
      final list =
          await _api.get('/shops/$shopId/team/invitations') as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(_invitationFromJson)
          .toList();
    });
  }

  @override
  Stream<List<AuditLogEntry>> watchAuditLogs(String shopId) {
    return _api.watchTopic('audit_$shopId', () async {
      if (_api.token == null) return const <AuditLogEntry>[];
      final list =
          await _api.get('/shops/$shopId/team/audit-logs') as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map((json) => _auditFromJson(json, shopId))
          .toList();
    });
  }

  @override
  Future<ShopInvitation> createInvitation({
    required String shopId,
    required ShopRole role,
    required String invitedBy,
    String? phoneNumber,
    String? email,
  }) async {
    final data = await _api.post(
      '/shops/$shopId/team/invitations',
      body: {
        'role': role.value,
        if (phoneNumber != null) 'phoneNumber': phoneNumber,
        if (email != null) 'email': email,
      },
    ) as Map<String, dynamic>;
    _api.notifyChanged('invitations_$shopId');
    _api.notifyChanged('audit_$shopId');
    return _invitationFromJson(data);
  }

  @override
  Future<void> revokeInvitation({
    required String shopId,
    required String invitationId,
    required String actorId,
  }) async {
    await _api.post('/shops/$shopId/team/invitations/$invitationId/revoke');
    _api.notifyChanged('invitations_$shopId');
  }

  @override
  Future<void> updateMemberRole({
    required String shopId,
    required String memberUid,
    required ShopRole newRole,
    required String actorId,
  }) async {
    await _api.put(
      '/shops/$shopId/team/members/$memberUid',
      body: {'role': newRole.value},
    );
    _api.notifyChanged('members_$shopId');
    _api.notifyChanged('audit_$shopId');
  }

  @override
  Future<void> setMemberActive({
    required String shopId,
    required String memberUid,
    required bool isActive,
    required String actorId,
  }) async {
    await _api.put(
      '/shops/$shopId/team/members/$memberUid',
      body: {'isActive': isActive},
    );
    _api.notifyChanged('members_$shopId');
    _api.notifyChanged('audit_$shopId');
  }

  @override
  Stream<List<ShopInvitation>> watchPendingInvitationsForUser({
    String? phoneNumber,
    String? email,
  }) {
    return _api.watchTopic('pending_invitations', () async {
      if (_api.token == null) return const <ShopInvitation>[];
      final list = await _api.get('/invitations/pending') as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(_invitationFromJson)
          .toList();
    });
  }

  @override
  Future<void> acceptInvitation({
    required ShopInvitation invitation,
    required String uid,
    required String displayName,
    String? phoneNumber,
    String? email,
  }) async {
    await _api.post(
      '/invitations/${invitation.id}/respond',
      body: {'accept': true},
    );
    _api.notifyChanged('pending_invitations');
    _api.notifyChanged('members_${invitation.shopId}');
  }

  TeamMember _memberFromJson(Map<String, dynamic> json, String shopId) {
    final joinedAt =
        DateTime.tryParse(json['joined_at'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    return TeamMember(
      uid: json['uid'] as String,
      shopId: shopId,
      role: ShopRole.fromString((json['role'] as String?) ?? 'sales_person'),
      isActive: (json['is_active'] as bool?) ?? true,
      joinedAt: joinedAt,
      displayName: json['display_name'] as String?,
      phoneNumber: json['phone_number'] as String?,
      email: json['email'] as String?,
    );
  }

  ShopInvitation _invitationFromJson(Map<String, dynamic> json) {
    final createdAt =
        DateTime.tryParse(json['created_at'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    final updatedAt =
        DateTime.tryParse(json['updated_at'] as String? ?? '')?.toUtc() ??
            createdAt;
    final expiresAt = json['expires_at'] != null
        ? (DateTime.tryParse(json['expires_at'].toString())?.toUtc() ??
            createdAt.add(const Duration(days: 7)))
        : createdAt.add(const Duration(days: 7));
    return ShopInvitation(
      id: json['id'] as String,
      shopId: (json['shop_id'] as String?) ?? '',
      shopName: (json['shop_name'] as String?) ?? '',
      phoneNumber: json['phone_number'] as String?,
      email: json['email'] as String?,
      role: ShopRole.fromString((json['role'] as String?) ?? 'sales_person'),
      invitedBy: (json['invited_by'] as String?) ?? '',
      status: InvitationStatus.fromString(
        (json['status'] as String?) ?? 'pending',
      ),
      expiresAt: expiresAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  AuditLogEntry _auditFromJson(Map<String, dynamic> json, String shopId) {
    final createdAt =
        DateTime.tryParse(json['created_at'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    return AuditLogEntry(
      id: json['id'] as String,
      shopId: shopId,
      actorId: (json['actor_id'] as String?) ?? '',
      action: (json['action'] as String?) ?? '',
      entityType: (json['entity_type'] as String?) ?? 'member',
      entityId:
          (json['entity_id'] ?? json['target_id'] ?? '') as String,
      details: Map<String, dynamic>.from(
        (json['details'] ?? json['metadata']) as Map? ?? const {},
      ),
      createdAt: createdAt,
    );
  }
}
