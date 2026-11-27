import 'package:suken_beje/features/expenses/domain/entities/expense.dart';

abstract interface class ExpenseRepository {
  Stream<List<Expense>> watchExpenses(String shopId);

  Future<Expense> createExpense({
    required String shopId,
    required String title,
    required String category,
    required int amountMinor,
    required DateTime incurredAt,
    required String recordedBy,
    String? notes,
  });

  Future<void> deleteExpense({
    required String shopId,
    required String expenseId,
  });
}
