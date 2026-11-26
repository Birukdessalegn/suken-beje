import 'dart:typed_data';

import 'package:suken_beje/features/inventory/data/datasources/firestore_inventory_datasource.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/domain/entities/stock_movement.dart';
import 'package:suken_beje/features/inventory/domain/repositories/inventory_repository.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(this._dataSource);

  final FirestoreInventoryDataSource _dataSource;

  @override
  Stream<List<Product>> watchProducts(String shopId) =>
      _dataSource.watchProducts(shopId);

  @override
  Future<Product?> getProduct(String shopId, String productId) =>
      _dataSource.getProduct(shopId, productId);

  @override
  Future<Product> createProduct({
    required Product product,
    required String actorId,
  }) =>
      _dataSource.createProduct(product: product, actorId: actorId);

  @override
  Future<void> updateProduct(Product product) =>
      _dataSource.updateProduct(product);

  @override
  Future<void> deleteProduct({
    required String shopId,
    required String productId,
  }) =>
      _dataSource.deleteProduct(shopId: shopId, productId: productId);

  @override
  Future<void> adjustStock({
    required String shopId,
    required String productId,
    required double quantityDelta,
    required StockMovementType type,
    required String actorId,
    String? reason,
  }) {
    return _dataSource.adjustStock(
      shopId: shopId,
      productId: productId,
      quantityDelta: quantityDelta,
      type: type,
      actorId: actorId,
      reason: reason,
    );
  }

  @override
  Stream<List<StockMovement>> watchStockMovements(
    String shopId, {
    String? productId,
  }) =>
      _dataSource.watchStockMovements(shopId, productId: productId);

  @override
  Future<String> uploadProductImage({
    required String shopId,
    required String productId,
    required Uint8List bytes,
    required String fileName,
  }) {
    return _dataSource.uploadProductImage(
      shopId: shopId,
      productId: productId,
      bytes: bytes,
      fileName: fileName,
    );
  }
}
