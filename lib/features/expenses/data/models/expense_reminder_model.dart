import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense_reminder.dart';

class ExpenseReminderModel extends ExpenseReminder {
  const ExpenseReminderModel({
    required super.id,
    required super.shopId,
    required super.title,
    required super.category,
    required super.amountMinor,
    required super.dayOfMonth,
    required super.nextDueDate,
    super.isActive = true,
    super.lastPaidYearMonth,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ExpenseReminderModel.fromEntity(ExpenseReminder entity) {
    return ExpenseReminderModel(
      id: entity.id,
      shopId: entity.shopId,
      title: entity.title,
      category: entity.category,
      amountMinor: entity.amountMinor,
      dayOfMonth: entity.dayOfMonth,
      nextDueDate: entity.nextDueDate,
      isActive: entity.isActive,
      lastPaidYearMonth: entity.lastPaidYearMonth,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory ExpenseReminderModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String shopId,
  }) {
    final data = doc.data() ?? {};
    final createdAt =
        (data['createdAt'] as Timestamp?)?.toDate().toUtc() ??
            DateTime.now().toUtc();
    final updatedAt =
        (data['updatedAt'] as Timestamp?)?.toDate().toUtc() ?? createdAt;
    final dayOfMonth = ((data['dayOfMonth'] as num?)?.toInt() ?? 1).clamp(1, 31);
    final rawDue = (data['nextDueDate'] as Timestamp?)?.toDate();
    final now = DateTime.now();
    final nextDueDate = rawDue != null
        ? DateTime(rawDue.year, rawDue.month, rawDue.day)
        : DateTime(
            now.year,
            now.month,
            dayOfMonth.clamp(1, DateTime(now.year, now.month + 1, 0).day),
          );

    return ExpenseReminderModel(
      id: doc.id,
      shopId: shopId,
      title: (data['title'] as String?) ?? '',
      category: (data['category'] as String?) ?? 'Rent',
      amountMinor: (data['amountMinor'] as num?)?.toInt() ?? 0,
      dayOfMonth: dayOfMonth,
      nextDueDate: nextDueDate,
      isActive: (data['isActive'] as bool?) ?? true,
      lastPaidYearMonth: data['lastPaidYearMonth'] as String?,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'shopId': shopId,
      'title': title,
      'category': category,
      'amountMinor': amountMinor,
      'dayOfMonth': dayOfMonth,
      'nextDueDate': Timestamp.fromDate(nextDueDate),
      'isActive': isActive,
      if (lastPaidYearMonth != null) 'lastPaidYearMonth': lastPaidYearMonth,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
