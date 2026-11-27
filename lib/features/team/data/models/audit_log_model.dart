import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/features/team/domain/entities/audit_log_entry.dart';

class AuditLogModel extends AuditLogEntry {
  const AuditLogModel({
    required super.id,
    required super.shopId,
    required super.action,
    required super.entityType,
    required super.entityId,
    required super.actorId,
    super.details,
    required super.createdAt,
  });

  factory AuditLogModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String shopId,
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    return AuditLogModel(
      id: doc.id,
      shopId: shopId,
      action: (data['action'] as String?) ?? '',
      entityType: (data['entityType'] as String?) ?? '',
      entityId: (data['entityId'] as String?) ?? '',
      actorId: (data['actorId'] as String?) ?? '',
      details: (data['details'] as Map<String, dynamic>?) ?? const {},
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate().toUtc()
          : DateTime.now().toUtc(),
    );
  }
}
