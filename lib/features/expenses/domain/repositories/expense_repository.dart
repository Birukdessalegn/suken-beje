import 'package:suken_beje/features/expenses/domain/entities/expense.dart';

abstract interface class ExpenseRepository {
  Stream<List<Expense>> watchExpenses(String shopId);

  Future<Expense> createExpense(Expense expense);

  Future<void> updateExpense(Expense expense);

  Future<void> deleteExpense({
    required String shopId,
    required String expenseId,
  });
}
