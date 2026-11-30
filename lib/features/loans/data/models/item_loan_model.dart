import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/features/loans/domain/entities/item_loan.dart';

class ItemLoanModel extends ItemLoan {
  const ItemLoanModel({
    required super.id,
    required super.shopId,
    required super.productId,
    required super.productName,
    required super.unit,
    required super.quantity,
    required super.costPriceMinor,
    required super.agreedUnitPriceMinor,
    required super.agreedTotalMinor,
    required super.borrowerShopName,
    super.borrowerPhone,
    super.notes,
    required super.status,
    required super.lentBy,
    super.lentByName,
    super.paymentMethod,
    super.saleId,
    required super.lentAt,
    super.settledAt,
    required super.updatedAt,
  });

  factory ItemLoanModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String shopId,
  }) {
    final data = doc.data() ?? {};
    final lentAt = (data['lentAt'] as Timestamp?)?.toDate().toUtc() ??
        DateTime.now().toUtc();
    final updatedAt =
        (data['updatedAt'] as Timestamp?)?.toDate().toUtc() ?? lentAt;
    final settledAt = (data['settledAt'] as Timestamp?)?.toDate().toUtc();

    return ItemLoanModel(
      id: doc.id,
      shopId: shopId,
      productId: (data['productId'] as String?) ?? '',
      productName: (data['productName'] as String?) ?? '',
      unit: (data['unit'] as String?) ?? 'pcs',
      quantity: (data['quantity'] as num?)?.toDouble() ?? 0,
      costPriceMinor: (data['costPriceMinor'] as num?)?.toInt() ?? 0,
      agreedUnitPriceMinor:
          (data['agreedUnitPriceMinor'] as num?)?.toInt() ?? 0,
      agreedTotalMinor: (data['agreedTotalMinor'] as num?)?.toInt() ?? 0,
      borrowerShopName: (data['borrowerShopName'] as String?) ?? '',
      borrowerPhone: data['borrowerPhone'] as String?,
      notes: data['notes'] as String?,
      status: LoanStatus.fromString((data['status'] as String?) ?? 'lent'),
      lentBy: (data['lentBy'] as String?) ?? '',
      lentByName: data['lentByName'] as String?,
      paymentMethod: data['paymentMethod'] as String?,
      saleId: data['saleId'] as String?,
      lentAt: lentAt,
      settledAt: settledAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'shopId': shopId,
      'productId': productId,
      'productName': productName,
      'unit': unit,
      'quantity': quantity,
      'costPriceMinor': costPriceMinor,
      'agreedUnitPriceMinor': agreedUnitPriceMinor,
      'agreedTotalMinor': agreedTotalMinor,
      'borrowerShopName': borrowerShopName,
      if (borrowerPhone != null && borrowerPhone!.isNotEmpty)
        'borrowerPhone': borrowerPhone,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
      'status': status.value,
      'lentBy': lentBy,
      if (lentByName != null && lentByName!.isNotEmpty) 'lentByName': lentByName,
      if (paymentMethod != null) 'paymentMethod': paymentMethod,
      if (saleId != null) 'saleId': saleId,
      'lentAt': Timestamp.fromDate(lentAt),
      if (settledAt != null) 'settledAt': Timestamp.fromDate(settledAt!),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
