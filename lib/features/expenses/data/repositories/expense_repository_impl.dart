import 'package:suken_beje/features/expenses/data/datasources/firestore_expense_datasource.dart';
import 'package:suken_beje/features/expenses/data/models/expense_model.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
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
}
