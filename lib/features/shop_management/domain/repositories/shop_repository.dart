import 'package:suken_beje/features/shop_management/domain/entities/shop.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop_type.dart';

/// Contract for multi-shop creation, querying, and membership lookup.
abstract interface class ShopRepository {
  /// Fetches all shops where [uid] is an active member.
  Future<List<Shop>> getUserShops(String uid);

  /// Fetches the membership record for [uid] in [shopId].
  Future<ShopMember?> getMembership({
    required String shopId,
    required String uid,
  });

  /// Atomically creates a shop, assigns [ownerId] as `owner`,
  /// seeds default categories & settings from [ShopTypeConfig],
  /// and sets it as the user's active shop.
  Future<Shop> createShop({
    required String ownerId,
    required String name,
    required ShopType shopType,
    String? address,
  });
}
