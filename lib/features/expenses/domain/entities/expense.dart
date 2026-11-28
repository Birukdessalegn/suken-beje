import 'package:equatable/equatable.dart';

/// Default expense categories for Ethiopian retail shops.
abstract final class ExpenseCategories {
  static const List<String> defaults = [
    'Rent',
    'Utilities',
    'Salaries',
    'Transport',
    'Supplies',
    'Marketing',
    'Maintenance',
  ];
}

/// Shop operating expense (`shops/{shopId}/expenses/{expenseId}`).
///
/// Money is stored in integer minor units (`100 cents = 1 ETB`).
class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.shopId,
    required this.title,
    required this.category,
    required this.amountMinor,
    this.notes,
    required this.incurredAt,
    required this.recordedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String shopId;
  final String title;
  final String category;
  final int amountMinor;
  final String? notes;
  final DateTime incurredAt;
  final String recordedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
        id,
        shopId,
        title,
        category,
        amountMinor,
        notes,
        incurredAt,
        recordedBy,
        createdAt,
        updatedAt,
      ];
}
