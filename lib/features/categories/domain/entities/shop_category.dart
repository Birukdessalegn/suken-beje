import 'package:equatable/equatable.dart';

/// Domain entity representing a product category within a shop.
class ShopCategory extends Equatable {
  const ShopCategory({
    required this.id,
    required this.shopId,
    required this.name,
    this.sortOrder = 0,
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String shopId;
  final String name;
  final int sortOrder;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
        id,
        shopId,
        name,
        sortOrder,
        isDefault,
        createdAt,
        updatedAt,
      ];
}
