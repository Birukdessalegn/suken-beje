import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense_reminder.dart';

abstract interface class ExpenseRepository {
  Stream<List<Expense>> watchExpenses(String shopId);

  Future<Expense> createExpense(Expense expense);

  Future<void> updateExpense(Expense expense);

  Future<void> deleteExpense({
    required String shopId,
    required String expenseId,
  });

  Stream<List<ExpenseReminder>> watchExpenseReminders(String shopId);

  Future<ExpenseReminder> saveExpenseReminder(ExpenseReminder reminder);

  Future<void> deleteExpenseReminder({
    required String shopId,
    required String reminderId,
  });

  Future<void> markReminderPaid({
    required ExpenseReminder reminder,
    required String recordedBy,
  });
}
