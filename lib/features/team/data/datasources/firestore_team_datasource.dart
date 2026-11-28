import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/config/firebase/firebase_config.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/team/data/models/audit_log_model.dart';
import 'package:suken_beje/features/team/data/models/shop_invitation_model.dart';
import 'package:suken_beje/features/team/data/models/team_member_model.dart';
import 'package:suken_beje/features/team/domain/entities/shop_invitation.dart';
import 'package:uuid/uuid.dart';

class FirestoreTeamDataSource {
  FirestoreTeamDataSource({
    FirebaseFirestore? firestore,
    Uuid? uuid,
  })  : _firestoreOverride = firestore,
        _uuid = uuid ?? const Uuid();

  final FirebaseFirestore? _firestoreOverride;
  final Uuid _uuid;

  FirebaseFirestore get _firestore {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      throw StateError('Firebase is not initialized.');
    }
    return _firestoreOverride ?? FirebaseFirestore.instance;
  }

  DocumentReference<Map<String, dynamic>> _shopRef(String shopId) =>
      _firestore.collection(AppConstants.shopsCollection).doc(shopId);

  CollectionReference<Map<String, dynamic>> _membersRef(String shopId) =>
      _shopRef(shopId).collection(AppConstants.membersSubcollection);

  CollectionReference<Map<String, dynamic>> _invitationsRef(String shopId) =>
      _shopRef(shopId).collection(AppConstants.invitationsSubcollection);

  CollectionReference<Map<String, dynamic>> _auditRef(String shopId) =>
      _shopRef(shopId).collection(AppConstants.auditLogsSubcollection);

  Stream<List<TeamMemberModel>> watchMembers(String shopId) {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      return Stream.value(const []);
    }
    return _membersRef(shopId).snapshots().map(
          (snap) => snap.docs
              .map((doc) => TeamMemberModel.fromFirestore(doc, shopId: shopId))
              .toList()
            ..sort((a, b) => a.joinedAt.compareTo(b.joinedAt)),
        );
  }

  Stream<List<ShopInvitationModel>> watchInvitations(String shopId) {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      return Stream.value(const []);
    }
    return _invitationsRef(shopId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => ShopInvitationModel.fromFirestore(doc))
              .toList(),
        );
  }

  Stream<List<AuditLogModel>> watchAuditLogs(String shopId) {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      return Stream.value(const []);
    }
    return _auditRef(shopId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => AuditLogModel.fromFirestore(doc, shopId: shopId))
              .toList(),
        );
  }

  Future<ShopInvitationModel> createInvitation({
    required String shopId,
    required ShopRole role,
    required String invitedBy,
    String? phoneNumber,
    String? email,
  }) async {
    final now = DateTimeUtils.nowUtc();
    final expiresAt = now.add(const Duration(days: 7));
    final id = _uuid.v4();

    final invitation = ShopInvitationModel(
      id: id,
      shopId: shopId,
      phoneNumber:
          phoneNumber?.trim().isEmpty ?? true ? null : phoneNumber!.trim(),
      email: email?.trim().isEmpty ?? true ? null : email!.trim().toLowerCase(),
      role: role,
      status: InvitationStatus.pending,
      invitedBy: invitedBy,
      expiresAt: expiresAt,
      createdAt: now,
      updatedAt: now,
    );

    final batch = _firestore.batch();
    batch.set(_invitationsRef(shopId).doc(id), invitation.toFirestore());
    batch.set(_auditRef(shopId).doc(), {
      'action': 'team_invitation_sent',
      'entityType': 'invitation',
      'entityId': id,
      'actorId': invitedBy,
      'details': {
        'role': role.value,
        'recipient': invitation.recipientLabel,
      },
      'createdAt': Timestamp.fromDate(now),
    });

    await batch.commit();
    return invitation;
  }

  Future<void> revokeInvitation({
    required String shopId,
    required String invitationId,
    required String actorId,
  }) async {
    final now = DateTimeUtils.nowUtc();
    final batch = _firestore.batch();
    batch.update(_invitationsRef(shopId).doc(invitationId), {
      'status': InvitationStatus.revoked.value,
      'updatedAt': Timestamp.fromDate(now),
    });
    batch.set(_auditRef(shopId).doc(), {
      'action': 'team_invitation_revoked',
      'entityType': 'invitation',
      'entityId': invitationId,
      'actorId': actorId,
      'createdAt': Timestamp.fromDate(now),
    });
    await batch.commit();
  }

  Future<void> updateMemberRole({
    required String shopId,
    required String memberUid,
    required ShopRole newRole,
    required String actorId,
  }) async {
    final now = DateTimeUtils.nowUtc();
    final batch = _firestore.batch();
    batch.update(_membersRef(shopId).doc(memberUid), {
      'role': newRole.value,
      'updatedAt': Timestamp.fromDate(now),
    });
    batch.set(_auditRef(shopId).doc(), {
      'action': 'member_role_updated',
      'entityType': 'member',
      'entityId': memberUid,
      'actorId': actorId,
      'details': {'newRole': newRole.value},
      'createdAt': Timestamp.fromDate(now),
    });
    await batch.commit();
  }

  Future<void> setMemberActive({
    required String shopId,
    required String memberUid,
    required bool isActive,
    required String actorId,
  }) async {
    final now = DateTimeUtils.nowUtc();
    final batch = _firestore.batch();
    batch.update(_membersRef(shopId).doc(memberUid), {
      'isActive': isActive,
      'updatedAt': Timestamp.fromDate(now),
    });
    batch.set(_auditRef(shopId).doc(), {
      'action': isActive ? 'member_activated' : 'member_deactivated',
      'entityType': 'member',
      'entityId': memberUid,
      'actorId': actorId,
      'createdAt': Timestamp.fromDate(now),
    });
    await batch.commit();
  }

  Stream<List<ShopInvitationModel>> watchPendingInvitationsForUser({
    String? phoneNumber,
    String? email,
  }) {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      return Stream.value(const []);
    }
    if ((phoneNumber == null || phoneNumber.isEmpty) &&
        (email == null || email.isEmpty)) {
      return Stream.value(const []);
    }

    final query = (phoneNumber != null && phoneNumber.isNotEmpty)
        ? _firestore
            .collectionGroup(AppConstants.invitationsSubcollection)
            .where('phoneNumber', isEqualTo: phoneNumber)
            .where('status', isEqualTo: InvitationStatus.pending.value)
        : _firestore
            .collectionGroup(AppConstants.invitationsSubcollection)
            .where('email', isEqualTo: email!.trim().toLowerCase())
            .where('status', isEqualTo: InvitationStatus.pending.value);

    return query.snapshots().asyncMap((snap) async {
      final results = <ShopInvitationModel>[];
      for (final doc in snap.docs) {
        String? shopName;
        final shopRef = doc.reference.parent.parent;
        if (shopRef != null) {
          try {
            final shopSnap = await shopRef.get();
            shopName = shopSnap.data()?['name'] as String?;
          } catch (_) {
            // Shop name is optional if shop read is restricted prior to acceptance.
          }
        }
        results.add(ShopInvitationModel.fromFirestore(doc, shopName: shopName));
      }
      return results;
    });
  }

  Future<void> acceptInvitation({
    required ShopInvitation invitation,
    required String uid,
    required String displayName,
    String? phoneNumber,
    String? email,
  }) async {
    final now = DateTimeUtils.nowUtc();
    final batch = _firestore.batch();

    batch.set(_membersRef(invitation.shopId).doc(uid), {
      'uid': uid,
      'role': invitation.role.value,
      'isActive': true,
      if (displayName.trim().isNotEmpty) 'displayName': displayName.trim(),
      if (phoneNumber != null && phoneNumber.trim().isNotEmpty)
        'phoneNumber': phoneNumber.trim(),
      if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
      'invitedBy': invitation.invitedBy,
      'invitationId': invitation.id,
      'joinedAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    });

    batch.update(_invitationsRef(invitation.shopId).doc(invitation.id), {
      'status': InvitationStatus.accepted.value,
      'updatedAt': Timestamp.fromDate(now),
    });

    batch.set(_auditRef(invitation.shopId).doc(), {
      'action': 'team_invitation_accepted',
      'entityType': 'member',
      'entityId': uid,
      'actorId': uid,
      'details': {'role': invitation.role.value},
      'createdAt': Timestamp.fromDate(now),
    });

    await batch.commit();
  }
}
