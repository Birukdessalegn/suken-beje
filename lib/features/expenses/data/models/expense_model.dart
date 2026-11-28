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

  factory ExpenseModel.fromEntity(Expense e) {
    return ExpenseModel(
      id: e.id,
      shopId: e.shopId,
      title: e.title,
      category: e.category,
      amountMinor: e.amountMinor,
      notes: e.notes,
      incurredAt: e.incurredAt,
      recordedBy: e.recordedBy,
      createdAt: e.createdAt,
      updatedAt: e.updatedAt,
    );
  }

  factory ExpenseModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String shopId,
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    return ExpenseModel(
      id: doc.id,
      shopId: shopId,
      title: (data['title'] as String?) ?? '',
      category: (data['category'] as String?) ?? 'Other',
      amountMinor: (data['amountMinor'] as num?)?.toInt() ?? 0,
      notes: data['notes'] as String?,
      incurredAt: _parseTs(data['incurredAt']),
      recordedBy: (data['recordedBy'] as String?) ?? '',
      createdAt: _parseTs(data['createdAt']),
      updatedAt: _parseTs(data['updatedAt']),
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

  static DateTime _parseTs(dynamic value) {
    if (value is Timestamp) return value.toDate().toUtc();
    return DateTime.now().toUtc();
  }
}
