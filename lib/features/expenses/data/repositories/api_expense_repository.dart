import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense_reminder.dart';
import 'package:suken_beje/features/expenses/domain/repositories/expense_repository.dart';

class ApiExpenseRepository implements ExpenseRepository {
  ApiExpenseRepository(this._api);

  final ApiClient _api;

  @override
  Stream<List<Expense>> watchExpenses(String shopId) {
    return _api.watchTopic('expenses_$shopId', () async {
      if (_api.token == null) return const <Expense>[];
      final list = await _api.get('/shops/$shopId/expenses') as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map((json) => _expenseFromJson(json, shopId))
          .toList();
    });
  }

  @override
  Future<Expense> createExpense(Expense expense) async {
    final data = await _api.post(
      '/shops/${expense.shopId}/expenses',
      body: {
        'id': expense.id,
        'title': expense.title,
        'category': expense.category,
        'amountMinor': expense.amountMinor,
        'notes': expense.notes,
        'incurredAt': expense.incurredAt.toUtc().toIso8601String(),
      },
    ) as Map<String, dynamic>;
    _api.notifyChanged('expenses_${expense.shopId}');
    return _expenseFromJson(data, expense.shopId);
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    await _api.put(
      '/shops/${expense.shopId}/expenses/${expense.id}',
      body: {
        'title': expense.title,
        'category': expense.category,
        'amountMinor': expense.amountMinor,
        'notes': expense.notes,
        'incurredAt': expense.incurredAt.toUtc().toIso8601String(),
      },
    );
    _api.notifyChanged('expenses_${expense.shopId}');
  }

  @override
  Future<void> deleteExpense({
    required String shopId,
    required String expenseId,
  }) async {
    await _api.delete('/shops/$shopId/expenses/$expenseId');
    _api.notifyChanged('expenses_$shopId');
  }

  @override
  Stream<List<ExpenseReminder>> watchExpenseReminders(String shopId) {
    return _api.watchTopic('reminders_$shopId', () async {
      if (_api.token == null) return const <ExpenseReminder>[];
      final list =
          await _api.get('/shops/$shopId/expenses/reminders') as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map((json) => _reminderFromJson(json, shopId))
          .toList();
    });
  }

  @override
  Future<ExpenseReminder> saveExpenseReminder(ExpenseReminder reminder) async {
    final data = await _api.post(
      '/shops/${reminder.shopId}/expenses/reminders',
      body: {
        'id': reminder.id,
        'title': reminder.title,
        'category': reminder.category,
        'amountMinor': reminder.amountMinor,
        'dayOfMonth': reminder.dayOfMonth,
        'nextDueDate': reminder.nextDueDate.toIso8601String().split('T').first,
        'isActive': reminder.isActive,
        'lastPaidYearMonth': reminder.lastPaidYearMonth,
      },
    ) as Map<String, dynamic>;
    _api.notifyChanged('reminders_${reminder.shopId}');
    return _reminderFromJson(data, reminder.shopId);
  }

  @override
  Future<void> deleteExpenseReminder({
    required String shopId,
    required String reminderId,
  }) async {
    await _api.delete('/shops/$shopId/expenses/reminders/$reminderId');
    _api.notifyChanged('reminders_$shopId');
  }

  @override
  Future<void> markReminderPaid({
    required ExpenseReminder reminder,
    required String recordedBy,
  }) async {
    final nowAddis = DateTimeUtils.toAddisAbaba(DateTimeUtils.nowUtc());
    final yearMonth = ExpenseReminder.yearMonthKey(nowAddis);
    final nextDue = ExpenseReminder.addOneMonth(
      reminder.nextDueDate,
      preferredDay: reminder.dayOfMonth,
    );

    await _api.post(
      '/shops/${reminder.shopId}/expenses/reminders/${reminder.id}/mark-paid',
      body: {
        'yearMonth': yearMonth,
        'nextDueDate': nextDue.toIso8601String().split('T').first,
      },
    );
    _api.notifyChanged('expenses_${reminder.shopId}');
    _api.notifyChanged('reminders_${reminder.shopId}');
  }

  Expense _expenseFromJson(Map<String, dynamic> json, String shopId) {
    final incurredAt =
        DateTime.tryParse(json['incurred_at'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    final createdAt =
        DateTime.tryParse(json['created_at'] as String? ?? '')?.toUtc() ??
            incurredAt;
    final updatedAt =
        DateTime.tryParse(json['updated_at'] as String? ?? '')?.toUtc() ??
            createdAt;
    return Expense(
      id: json['id'] as String,
      shopId: shopId,
      title: (json['title'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'Rent',
      amountMinor: int.tryParse(json['amount_minor']?.toString() ?? '') ?? 0,
      notes: json['notes'] as String?,
      incurredAt: incurredAt,
      recordedBy: (json['recorded_by'] as String?) ?? '',
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  ExpenseReminder _reminderFromJson(Map<String, dynamic> json, String shopId) {
    final createdAt =
        DateTime.tryParse(json['created_at'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    final updatedAt =
        DateTime.tryParse(json['updated_at'] as String? ?? '')?.toUtc() ??
            createdAt;
    final rawDue = DateTime.tryParse(json['next_due_date']?.toString() ?? '');
    final nextDue = rawDue != null
        ? DateTime(rawDue.year, rawDue.month, rawDue.day)
        : DateTime.now();

    return ExpenseReminder(
      id: json['id'] as String,
      shopId: shopId,
      title: (json['title'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'Rent',
      amountMinor: int.tryParse(json['amount_minor']?.toString() ?? '') ?? 0,
      dayOfMonth: (json['day_of_month'] as num?)?.toInt() ?? nextDue.day,
      nextDueDate: nextDue,
      isActive: (json['is_active'] as bool?) ?? true,
      lastPaidYearMonth: json['last_paid_year_month'] as String?,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
