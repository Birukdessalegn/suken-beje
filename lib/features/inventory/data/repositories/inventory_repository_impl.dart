import 'dart:typed_data';

import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/inventory/data/datasources/firestore_inventory_datasource.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/domain/entities/stock_movement.dart';
import 'package:suken_beje/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:suken_beje/features/sync/data/services/offline_sync_service.dart';
import 'package:suken_beje/features/sync/domain/entities/sync_operation.dart';
import 'package:uuid/uuid.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(
    this._dataSource, {
    bool Function()? isOnline,
    Future<void> Function(SyncOperation operation)? enqueueOffline,
    Uuid? uuid,
  })  : _isOnline = isOnline,
        _enqueueOffline = enqueueOffline,
        _uuid = uuid ?? const Uuid();

  final FirestoreInventoryDataSource _dataSource;
  final bool Function()? _isOnline;
  final Future<void> Function(SyncOperation operation)? _enqueueOffline;
  final Uuid _uuid;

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
  }) async {
    final online = _isOnline?.call() ?? true;
    if (!online && _enqueueOffline != null) {
      await _queueOfflineAdjustment(
        shopId: shopId,
        productId: productId,
        quantityDelta: quantityDelta,
        type: type,
        actorId: actorId,
        reason: reason,
      );
      return;
    }

    try {
      await _dataSource.adjustStock(
        shopId: shopId,
        productId: productId,
        quantityDelta: quantityDelta,
        type: type,
        actorId: actorId,
        reason: reason,
      );
    } catch (e) {
      if (_enqueueOffline != null && OfflineSyncService.isOfflineError(e)) {
        await _queueOfflineAdjustment(
          shopId: shopId,
          productId: productId,
          quantityDelta: quantityDelta,
          type: type,
          actorId: actorId,
          reason: reason,
        );
        return;
      }
      rethrow;
    }
  }

  Future<void> _queueOfflineAdjustment({
    required String shopId,
    required String productId,
    required double quantityDelta,
    required StockMovementType type,
    required String actorId,
    String? reason,
  }) async {
    final now = DateTimeUtils.nowUtc();
    final opId = _uuid.v4();
    await _enqueueOffline!(
      SyncOperation(
        id: opId,
        shopId: shopId,
        type: SyncOperationType.stockAdjustment,
        payload: {
          'productId': productId,
          'productName': reason ?? 'Stock adjustment',
          'quantityDelta': quantityDelta,
          'movementType': type.value,
          'actorId': actorId,
          'reason': reason,
          'createdAt': now.toIso8601String(),
        },
        createdAt: now,
      ),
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
