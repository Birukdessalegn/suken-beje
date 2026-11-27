import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';

class SaleModel extends Sale {
  const SaleModel({
    required super.id,
    required super.shopId,
    required super.receiptNumber,
    required super.items,
    required super.subtotalMinor,
    required super.discountMinor,
    required super.totalAmountMinor,
    required super.totalCogsMinor,
    required super.grossProfitMinor,
    required super.paymentMethod,
    super.customerName,
    super.notes,
    required super.soldBy,
    super.soldByName,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
  });

  factory SaleModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String shopId,
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawItems = (data['items'] as List<dynamic>?) ?? const [];

    return SaleModel(
      id: doc.id,
      shopId: shopId,
      receiptNumber: (data['receiptNumber'] as String?) ?? doc.id,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(SaleItem.fromMap)
          .toList(),
      subtotalMinor: (data['subtotalMinor'] as num?)?.toInt() ?? 0,
      discountMinor: (data['discountMinor'] as num?)?.toInt() ?? 0,
      totalAmountMinor: (data['totalAmountMinor'] as num?)?.toInt() ?? 0,
      totalCogsMinor: (data['totalCogsMinor'] as num?)?.toInt() ?? 0,
      grossProfitMinor: (data['grossProfitMinor'] as num?)?.toInt() ?? 0,
      paymentMethod: PaymentMethod.fromString(
        (data['paymentMethod'] as String?) ?? 'cash',
      ),
      customerName: data['customerName'] as String?,
      notes: data['notes'] as String?,
      soldBy: (data['soldBy'] as String?) ?? '',
      soldByName: data['soldByName'] as String?,
      status: SaleStatus.fromString((data['status'] as String?) ?? 'completed'),
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'receiptNumber': receiptNumber,
      'items': items.map((i) => i.toMap()).toList(),
      'subtotalMinor': subtotalMinor,
      'discountMinor': discountMinor,
      'totalAmountMinor': totalAmountMinor,
      'totalCogsMinor': totalCogsMinor,
      'grossProfitMinor': grossProfitMinor,
      'paymentMethod': paymentMethod.value,
      if (customerName != null && customerName!.trim().isNotEmpty)
        'customerName': customerName!.trim(),
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      'soldBy': soldBy,
      if (soldByName != null && soldByName!.trim().isNotEmpty)
        'soldByName': soldByName!.trim(),
      'status': status.value,
      'createdAt': Timestamp.fromDate(createdAt.toUtc()),
      'updatedAt': Timestamp.fromDate(updatedAt.toUtc()),
    };
  }

  static DateTime _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate().toUtc();
    return DateTime.now().toUtc();
  }
}
