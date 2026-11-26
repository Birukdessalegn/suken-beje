import 'package:equatable/equatable.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop_type.dart';

/// Domain entity representing a shop in Suken Beje.
class Shop extends Equatable {
  const Shop({
    required this.id,
    required this.name,
    required this.shopType,
    this.address,
    required this.ownerId,
    required this.defaultLowStockThreshold,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final ShopType shopType;
  final String? address;
  final String ownerId;
  final int defaultLowStockThreshold;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
        id,
        name,
        shopType,
        address,
        ownerId,
        defaultLowStockThreshold,
        createdAt,
        updatedAt,
      ];
}

/// Domain entity representing a user's membership and role in a specific shop.
class ShopMember extends Equatable {
  const ShopMember({
    required this.uid,
    required this.shopId,
    required this.role,
    required this.isActive,
    required this.joinedAt,
  });

  final String uid;
  final String shopId;
  final ShopRole role;
  final bool isActive;
  final DateTime joinedAt;

  @override
  List<Object?> get props => [uid, shopId, role, isActive, joinedAt];
}
