import 'package:equatable/equatable.dart';

/// Domain entity representing an operating expense for a shop.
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

  /// Stored in integer minor units (100 cents = 1 ETB).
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
