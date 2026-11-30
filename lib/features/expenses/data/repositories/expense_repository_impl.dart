import 'package:suken_beje/features/expenses/data/datasources/firestore_expense_datasource.dart';
import 'package:suken_beje/features/expenses/data/models/expense_model.dart';
import 'package:suken_beje/features/expenses/data/models/expense_reminder_model.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense_reminder.dart';
import 'package:suken_beje/features/expenses/domain/repositories/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl(this._datasource);

  final FirestoreExpenseDataSource _datasource;

  @override
  Stream<List<Expense>> watchExpenses(String shopId) =>
      _datasource.watchExpenses(shopId);

  @override
  Future<Expense> createExpense(Expense expense) =>
      _datasource.createExpense(ExpenseModel.fromEntity(expense));

  @override
  Future<void> updateExpense(Expense expense) =>
      _datasource.updateExpense(ExpenseModel.fromEntity(expense));

  @override
  Future<void> deleteExpense({
    required String shopId,
    required String expenseId,
  }) {
    return _datasource.deleteExpense(shopId: shopId, expenseId: expenseId);
  }

  @override
  Stream<List<ExpenseReminder>> watchExpenseReminders(String shopId) =>
      _datasource.watchExpenseReminders(shopId);

  @override
  Future<ExpenseReminder> saveExpenseReminder(ExpenseReminder reminder) =>
      _datasource.saveExpenseReminder(
        ExpenseReminderModel.fromEntity(reminder),
      );

  @override
  Future<void> deleteExpenseReminder({
    required String shopId,
    required String reminderId,
  }) {
    return _datasource.deleteExpenseReminder(
      shopId: shopId,
      reminderId: reminderId,
    );
  }

  @override
  Future<void> markReminderPaid({
    required ExpenseReminder reminder,
    required String recordedBy,
  }) {
    return _datasource.markReminderPaid(
      reminder: reminder,
      recordedBy: recordedBy,
    );
  }
}
