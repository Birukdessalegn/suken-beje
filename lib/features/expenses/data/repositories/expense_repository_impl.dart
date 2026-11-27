import 'package:suken_beje/features/expenses/data/datasources/firestore_expense_datasource.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/expenses/domain/repositories/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl(this._dataSource);

  final FirestoreExpenseDataSource _dataSource;

  @override
  Stream<List<Expense>> watchExpenses(String shopId) =>
      _dataSource.watchExpenses(shopId);

  @override
  Future<Expense> createExpense({
    required String shopId,
    required String title,
    required String category,
    required int amountMinor,
    required DateTime incurredAt,
    required String recordedBy,
    String? notes,
  }) {
    return _dataSource.createExpense(
      shopId: shopId,
      title: title,
      category: category,
      amountMinor: amountMinor,
      incurredAt: incurredAt,
      recordedBy: recordedBy,
      notes: notes,
    );
  }

  @override
  Future<void> deleteExpense({
    required String shopId,
    required String expenseId,
  }) {
    return _dataSource.deleteExpense(shopId: shopId, expenseId: expenseId);
  }
}
