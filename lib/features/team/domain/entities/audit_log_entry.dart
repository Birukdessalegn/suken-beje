import 'package:equatable/equatable.dart';

/// Append-only audit log entry (`shops/{shopId}/audit_logs/{logId}`).
class AuditLogEntry extends Equatable {
  const AuditLogEntry({
    required this.id,
    required this.shopId,
    required this.action,
    required this.entityType,
    required this.entityId,
    required this.actorId,
    this.details = const {},
    required this.createdAt,
  });

  final String id;
  final String shopId;
  final String action;
  final String entityType;
  final String entityId;
  final String actorId;
  final Map<String, dynamic> details;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        shopId,
        action,
        entityType,
        entityId,
        actorId,
        details,
        createdAt,
      ];
}
