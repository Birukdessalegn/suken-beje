import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.shopId,
    required super.title,
    required super.category,
    required super.amountMinor,
    super.notes,
    required super.incurredAt,
    required super.recordedBy,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ExpenseModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String shopId,
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    return ExpenseModel(
      id: doc.id,
      shopId: shopId,
      title: (data['title'] as String?) ?? '',
      category: (data['category'] as String?) ?? 'General',
      amountMinor: (data['amountMinor'] as num?)?.toInt() ?? 0,
      notes: data['notes'] as String?,
      incurredAt: _parseTimestamp(data['incurredAt']),
      recordedBy: (data['recordedBy'] as String?) ?? '',
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title.trim(),
      'category': category.trim(),
      'amountMinor': amountMinor,
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      'incurredAt': Timestamp.fromDate(incurredAt.toUtc()),
      'recordedBy': recordedBy,
      'createdAt': Timestamp.fromDate(createdAt.toUtc()),
      'updatedAt': Timestamp.fromDate(updatedAt.toUtc()),
    };
  }

  static DateTime _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate().toUtc();
    return DateTime.now().toUtc();
  }
}
