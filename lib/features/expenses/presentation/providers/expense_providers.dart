import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/features/expenses/data/datasources/firestore_expense_datasource.dart';
import 'package:suken_beje/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense_reminder.dart';
import 'package:suken_beje/features/expenses/domain/repositories/expense_repository.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';

final firestoreExpenseDataSourceProvider =
    Provider<FirestoreExpenseDataSource>((ref) {
  return FirestoreExpenseDataSource();
});

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepositoryImpl(ref.watch(firestoreExpenseDataSourceProvider));
});

final canManageExpensesProvider = Provider<bool>((ref) {
  final membership = ref.watch(activeMembershipProvider).valueOrNull;
  if (membership == null) return false;
  return PermissionChecker.hasPermission(
    membership.role,
    AppPermission.manageExpenses,
  );
});

final shopExpensesProvider = StreamProvider<List<Expense>>((ref) {
  final shop = ref.watch(activeShopProvider);
  final canManage = ref.watch(canManageExpensesProvider);
  if (shop == null || !canManage) return Stream.value(const []);
  return ref.watch(expenseRepositoryProvider).watchExpenses(shop.id);
});

final shopExpenseRemindersProvider = StreamProvider<List<ExpenseReminder>>((ref) {
  final shop = ref.watch(activeShopProvider);
  final canManage = ref.watch(canManageExpensesProvider);
  if (shop == null || !canManage) return Stream.value(const []);
  return ref.watch(expenseRepositoryProvider).watchExpenseReminders(shop.id);
});
