import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop_type.dart';
import 'package:suken_beje/features/shop_management/domain/repositories/shop_repository.dart';

class ApiShopRepository implements ShopRepository {
  ApiShopRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Shop>> getUserShops(String uid) async {
    if (_api.token == null) return const [];
    final list = await _api.get('/shops') as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(_shopFromJson)
        .toList();
  }

  @override
  Future<ShopMember?> getMembership({
    required String shopId,
    required String uid,
  }) async {
    if (_api.token == null) return null;
    final list = await _api.get('/shops/$shopId/team/members') as List<dynamic>;
    for (final raw in list.whereType<Map<String, dynamic>>()) {
      if (raw['uid'] == uid) {
        final joinedAt =
            DateTime.tryParse(raw['joined_at'] as String? ?? '')?.toUtc() ??
                DateTime.now().toUtc();
        return ShopMember(
          uid: raw['uid'] as String,
          shopId: shopId,
          role: ShopRole.fromString((raw['role'] as String?) ?? 'sales_person'),
          isActive: (raw['is_active'] as bool?) ?? true,
          joinedAt: joinedAt,
        );
      }
    }
    return null;
  }

  @override
  Future<Shop> createShop({
    required String ownerId,
    required String name,
    required ShopType shopType,
    String? address,
  }) async {
    final config = ShopTypeConfig.getTemplate(shopType);
    final data = await _api.post(
      '/shops',
      body: {
        'name': name.trim(),
        'shopType': shopType.value,
        if (address != null && address.trim().isNotEmpty)
          'address': address.trim(),
        'defaultLowStockThreshold': config.defaultLowStockThreshold,
        'defaultCategories': config.defaultCategories,
      },
    ) as Map<String, dynamic>;
    return _shopFromJson(data);
  }

  Shop _shopFromJson(Map<String, dynamic> json) {
    final createdAt =
        DateTime.tryParse(json['created_at'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    final updatedAt =
        DateTime.tryParse(json['updated_at'] as String? ?? '')?.toUtc() ??
            createdAt;
    return Shop(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? '',
      shopType: ShopType.fromString((json['shop_type'] as String?) ?? 'other'),
      ownerId: (json['owner_id'] as String?) ?? '',
      address: json['address'] as String?,
      defaultLowStockThreshold:
          (json['default_low_stock_threshold'] as num?)?.toInt() ?? 5,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
