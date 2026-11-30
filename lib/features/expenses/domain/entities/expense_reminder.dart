import 'package:equatable/equatable.dart';

/// Monthly recurring operating expense reminder (e.g. Shop Rent, Electric Bill).
class ExpenseReminder extends Equatable {
  const ExpenseReminder({
    required this.id,
    required this.shopId,
    required this.title,
    required this.category,
    required this.amountMinor,
    required this.dayOfMonth,
    required this.nextDueDate,
    this.isActive = true,
    this.lastPaidYearMonth,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String shopId;
  final String title;
  final String category;
  final int amountMinor;

  /// Preferred billing day of the month (1..31).
  final int dayOfMonth;

  /// Next scheduled due date (day, month, year).
  final DateTime nextDueDate;
  final bool isActive;
  final String? lastPaidYearMonth;
  final DateTime createdAt;
  final DateTime updatedAt;

  static String yearMonthKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}';

  /// Advances [date] by 1 calendar month while preserving [preferredDay]
  /// when possible (clamping to the last day of shorter months).
  static DateTime addOneMonth(DateTime date, {int? preferredDay}) {
    final targetDay = preferredDay ?? date.day;
    final nextMonth = date.month == 12 ? 1 : date.month + 1;
    final nextYear = date.month == 12 ? date.year + 1 : date.year;
    final daysInNextMonth = DateTime(nextYear, nextMonth + 1, 0).day;
    final clampedDay = targetDay.clamp(1, daysInNextMonth);
    return DateTime(nextYear, nextMonth, clampedDay);
  }

  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  bool isPaidForMonth(DateTime nowLocal) =>
      lastPaidYearMonth == yearMonthKey(nowLocal);

  /// True if active, not yet paid for [nextDueDate]'s month, and today is on
  /// or after `nextDueDate - leadDays`.
  bool isDueOrUpcoming(DateTime nowLocal, {int leadDays = 3}) {
    if (!isActive || isPaidForMonth(nowLocal)) return false;
    final today = _dateOnly(nowLocal);
    final triggerDate = _dateOnly(nextDueDate).subtract(Duration(days: leadDays));
    return !today.isBefore(triggerDate);
  }

  bool isOverdue(DateTime nowLocal) {
    if (!isActive || isPaidForMonth(nowLocal)) return false;
    return _dateOnly(nowLocal).isAfter(_dateOnly(nextDueDate));
  }

  @override
  List<Object?> get props => [
        id,
        shopId,
        title,
        category,
        amountMinor,
        dayOfMonth,
        nextDueDate,
        isActive,
        lastPaidYearMonth,
        createdAt,
        updatedAt,
      ];
}
