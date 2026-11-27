import 'package:equatable/equatable.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';

enum PaymentMethod {
  cash('cash', 'Cash'),
  telebirr('telebirr', 'Telebirr'),
  bankTransfer('bank_transfer', 'Bank Transfer'),
  other('other', 'Other');

  const PaymentMethod(this.value, this.displayName);

  final String value;
  final String displayName;

  static PaymentMethod fromString(String value) {
    return PaymentMethod.values.firstWhere(
      (m) => m.value == value,
      orElse: () => PaymentMethod.cash,
    );
  }
}

enum SaleStatus {
  completed('completed', 'Completed'),
  refunded('refunded', 'Refunded'),
  voided('voided', 'Voided');

  const SaleStatus(this.value, this.displayName);

  final String value;
  final String displayName;

  static SaleStatus fromString(String value) {
    return SaleStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => SaleStatus.completed,
    );
  }
}

/// Line item inside a completed or refunded [Sale], storing an immutable
/// snapshot of both selling price and cost price at the time of sale.
class SaleItem extends Equatable {
  const SaleItem({
    required this.productId,
    required this.productName,
    required this.unit,
    required this.quantity,
    required this.sellingPriceMinor,
    required this.costPriceMinor,
  });

  final String productId;
  final String productName;
  final String unit;
  final double quantity;

  /// Unit selling price in integer minor units (cents) at sale time.
  final int sellingPriceMinor;

  /// Unit cost price snapshot in integer minor units (cents) at sale time.
  final int costPriceMinor;

  int get lineRevenueMinor => (sellingPriceMinor * quantity).round();
  int get lineCogsMinor => (costPriceMinor * quantity).round();
  int get lineGrossProfitMinor => lineRevenueMinor - lineCogsMinor;

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'productName': productName,
        'unit': unit,
        'quantity': quantity,
        'sellingPriceMinor': sellingPriceMinor,
        'costPriceMinor': costPriceMinor,
      };

  factory SaleItem.fromMap(Map<String, dynamic> map) {
    return SaleItem(
      productId: (map['productId'] as String?) ?? '',
      productName: (map['productName'] as String?) ?? '',
      unit: (map['unit'] as String?) ?? 'pcs',
      quantity: (map['quantity'] as num?)?.toDouble() ?? 0,
      sellingPriceMinor: (map['sellingPriceMinor'] as num?)?.toInt() ?? 0,
      costPriceMinor: (map['costPriceMinor'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        productId,
        productName,
        unit,
        quantity,
        sellingPriceMinor,
        costPriceMinor,
      ];
}

/// Domain entity representing a POS sale transaction.
class Sale extends Equatable {
  const Sale({
    required this.id,
    required this.shopId,
    required this.receiptNumber,
    required this.items,
    required this.subtotalMinor,
    required this.discountMinor,
    required this.totalAmountMinor,
    required this.totalCogsMinor,
    required this.grossProfitMinor,
    required this.paymentMethod,
    this.customerName,
    this.notes,
    required this.soldBy,
    this.soldByName,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String shopId;
  final String receiptNumber;
  final List<SaleItem> items;
  final int subtotalMinor;
  final int discountMinor;
  final int totalAmountMinor;
  final int totalCogsMinor;
  final int grossProfitMinor;
  final PaymentMethod paymentMethod;
  final String? customerName;
  final String? notes;
  final String soldBy;
  final String? soldByName;
  final SaleStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isRefunded => status == SaleStatus.refunded;

  @override
  List<Object?> get props => [
        id,
        shopId,
        receiptNumber,
        items,
        subtotalMinor,
        discountMinor,
        totalAmountMinor,
        totalCogsMinor,
        grossProfitMinor,
        paymentMethod,
        customerName,
        notes,
        soldBy,
        soldByName,
        status,
        createdAt,
        updatedAt,
      ];
}

/// Shopping cart item held in memory before checkout.
class CartItem extends Equatable {
  const CartItem({
    required this.product,
    required this.quantity,
  });

  final Product product;
  final double quantity;

  int get lineSubtotalMinor => (product.sellingPriceMinor * quantity).round();

  CartItem copyWith({double? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [product, quantity];
}
