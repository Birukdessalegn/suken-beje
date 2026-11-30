import 'package:equatable/equatable.dart';

enum LoanStatus {
  lent('lent', 'Lent'),
  paid('paid', 'Paid'),
  returned('returned', 'Returned');

  const LoanStatus(this.value, this.displayName);

  final String value;
  final String displayName;

  static LoanStatus fromString(String value) {
    return LoanStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => LoanStatus.lent,
    );
  }
}

/// Tracks an item lent to a neighboring shop at an agreed deal price.
class ItemLoan extends Equatable {
  const ItemLoan({
    required this.id,
    required this.shopId,
    required this.productId,
    required this.productName,
    required this.unit,
    required this.quantity,
    required this.costPriceMinor,
    required this.agreedUnitPriceMinor,
    required this.agreedTotalMinor,
    required this.borrowerShopName,
    this.borrowerPhone,
    this.notes,
    required this.status,
    required this.lentBy,
    this.lentByName,
    this.paymentMethod,
    this.saleId,
    required this.lentAt,
    this.settledAt,
    required this.updatedAt,
  });

  final String id;
  final String shopId;
  final String productId;
  final String productName;
  final String unit;
  final double quantity;
  final int costPriceMinor;
  final int agreedUnitPriceMinor;
  final int agreedTotalMinor;
  final String borrowerShopName;
  final String? borrowerPhone;
  final String? notes;
  final LoanStatus status;
  final String lentBy;
  final String? lentByName;
  final String? paymentMethod;
  final String? saleId;
  final DateTime lentAt;
  final DateTime? settledAt;
  final DateTime updatedAt;

  bool get isLent => status == LoanStatus.lent;
  bool get isPaid => status == LoanStatus.paid;
  bool get isReturned => status == LoanStatus.returned;

  @override
  List<Object?> get props => [
        id,
        shopId,
        productId,
        productName,
        unit,
        quantity,
        costPriceMinor,
        agreedUnitPriceMinor,
        agreedTotalMinor,
        borrowerShopName,
        borrowerPhone,
        notes,
        status,
        lentBy,
        lentByName,
        paymentMethod,
        saleId,
        lentAt,
        settledAt,
        updatedAt,
      ];
}
