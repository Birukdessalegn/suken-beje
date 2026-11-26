import 'package:suken_beje/features/shop_management/data/datasources/firestore_shop_datasource.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop_type.dart';
import 'package:suken_beje/features/shop_management/domain/repositories/shop_repository.dart';

class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl(this._dataSource);

  final FirestoreShopDataSource _dataSource;

  @override
  Future<List<Shop>> getUserShops(String uid) => _dataSource.getUserShops(uid);

  @override
  Future<ShopMember?> getMembership({
    required String shopId,
    required String uid,
  }) {
    return _dataSource.getMembership(shopId: shopId, uid: uid);
  }

  @override
  Future<Shop> createShop({
    required String ownerId,
    required String name,
    required ShopType shopType,
    String? address,
  }) {
    return _dataSource.createShop(
      ownerId: ownerId,
      name: name,
      shopType: shopType,
      address: address,
    );
  }
}
