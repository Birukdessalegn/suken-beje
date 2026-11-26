import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/features/inventory/domain/entities/stock_movement.dart';

class StockMovementModel extends StockMovement {
  const StockMovementModel({
    required super.id,
    required super.shopId,
    required super.productId,
    required super.productName,
    required super.type,
    required super.quantityDelta,
    required super.previousQuantity,
    required super.newQuantity,
    super.reason,
    required super.actorId,
    required super.createdAt,
  });

  factory StockMovementModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String shopId,
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    return StockMovementModel(
      id: doc.id,
      shopId: shopId,
      productId: (data['productId'] as String?) ?? '',
      productName: (data['productName'] as String?) ?? '',
      type: StockMovementType.fromString((data['type'] as String?) ?? 'adjustment'),
      quantityDelta: (data['quantityDelta'] as num?)?.toDouble() ?? 0,
      previousQuantity: (data['previousQuantity'] as num?)?.toDouble() ?? 0,
      newQuantity: (data['newQuantity'] as num?)?.toDouble() ?? 0,
      reason: data['reason'] as String?,
      actorId: (data['actorId'] as String?) ?? '',
      createdAt: _parseTimestamp(data['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'productName': productName,
      'type': type.value,
      'quantityDelta': quantityDelta,
      'previousQuantity': previousQuantity,
      'newQuantity': newQuantity,
      if (reason != null && reason!.trim().isNotEmpty) 'reason': reason!.trim(),
      'actorId': actorId,
      'createdAt': Timestamp.fromDate(createdAt.toUtc()),
    };
  }

  static DateTime _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate().toUtc();
    return DateTime.now().toUtc();
  }
}
