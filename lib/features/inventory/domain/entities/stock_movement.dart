import 'package:equatable/equatable.dart';

enum StockMovementType {
  initial('initial', 'Initial Stock'),
  restock('restock', 'Restock'),
  adjustment('adjustment', 'Adjustment'),
  sale('sale', 'Sale'),
  returnItem('return', 'Return');

  const StockMovementType(this.value, this.displayName);

  final String value;
  final String displayName;

  static StockMovementType fromString(String value) {
    return StockMovementType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => StockMovementType.adjustment,
    );
  }
}

/// Immutable ledger record of a product's stock quantity change.
class StockMovement extends Equatable {
  const StockMovement({
    required this.id,
    required this.shopId,
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantityDelta,
    required this.previousQuantity,
    required this.newQuantity,
    this.reason,
    required this.actorId,
    required this.createdAt,
  });

  final String id;
  final String shopId;
  final String productId;
  final String productName;
  final StockMovementType type;
  final double quantityDelta;
  final double previousQuantity;
  final double newQuantity;
  final String? reason;
  final String actorId;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        shopId,
        productId,
        productName,
        type,
        quantityDelta,
        previousQuantity,
        newQuantity,
        reason,
        actorId,
        createdAt,
      ];
}
