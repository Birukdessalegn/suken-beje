import 'dart:typed_data';

import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/domain/entities/stock_movement.dart';
import 'package:suken_beje/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:suken_beje/features/sync/data/services/offline_sync_service.dart';
import 'package:suken_beje/features/sync/domain/entities/sync_operation.dart';
import 'package:uuid/uuid.dart';

class ApiInventoryRepository implements InventoryRepository {
  ApiInventoryRepository(
    this._api, {
    bool Function()? isOnline,
    Future<void> Function(SyncOperation operation)? enqueueOffline,
    Uuid? uuid,
  })  : _isOnline = isOnline,
        _enqueueOffline = enqueueOffline,
        _uuid = uuid ?? const Uuid();

  final ApiClient _api;
  final bool Function()? _isOnline;
  final Future<void> Function(SyncOperation operation)? _enqueueOffline;
  final Uuid _uuid;

  @override
  Stream<List<Product>> watchProducts(String shopId) {
    return _api.watchTopic('products_$shopId', () async {
      if (_api.token == null) return const <Product>[];
      final list = await _api.get('/shops/$shopId/products') as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map((json) => _productFromJson(json, shopId))
          .toList();
    });
  }

  @override
  Future<Product?> getProduct(String shopId, String productId) async {
    final list = await _api.get('/shops/$shopId/products') as List<dynamic>;
    for (final raw in list.whereType<Map<String, dynamic>>()) {
      if (raw['id'] == productId) return _productFromJson(raw, shopId);
    }
    return null;
  }

  @override
  Future<Product> createProduct({
    required Product product,
    required String actorId,
  }) async {
    final data = await _api.post(
      '/shops/${product.shopId}/products',
      body: _productToJson(product),
    ) as Map<String, dynamic>;
    _api.notifyChanged('products_${product.shopId}');
    _api.notifyChanged('movements_${product.shopId}');
    return _productFromJson(data, product.shopId);
  }

  @override
  Future<void> updateProduct(Product product) async {
    await _api.put(
      '/shops/${product.shopId}/products/${product.id}',
      body: _productToJson(product),
    );
    _api.notifyChanged('products_${product.shopId}');
  }

  @override
  Future<void> deleteProduct({
    required String shopId,
    required String productId,
  }) async {
    await _api.delete('/shops/$shopId/products/$productId');
    _api.notifyChanged('products_$shopId');
  }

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
    final movementId = _uuid.v4();
    if (!online && _enqueueOffline != null) {
      await _queueOfflineAdjustment(
        movementId: movementId,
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
      await _api.post(
        '/shops/$shopId/products/$productId/adjust-stock',
        body: {
          'movementId': movementId,
          'quantityDelta': quantityDelta,
          'type': type.value,
          'reason': reason,
        },
      );
      _api.notifyChanged('products_$shopId');
      _api.notifyChanged('movements_$shopId');
    } catch (e) {
      if (_enqueueOffline != null && OfflineSyncService.isOfflineError(e)) {
        await _queueOfflineAdjustment(
          movementId: movementId,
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
    required String movementId,
    required String shopId,
    required String productId,
    required double quantityDelta,
    required StockMovementType type,
    required String actorId,
    String? reason,
  }) async {
    final now = DateTimeUtils.nowUtc();
    await _enqueueOffline!(
      SyncOperation(
        id: movementId,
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
  }) {
    return _api.watchTopic('movements_$shopId', () async {
      if (_api.token == null) return const <StockMovement>[];
      final list = await _api.get(
        '/shops/$shopId/stock-movements',
        queryParameters:
            productId != null ? {'productId': productId} : const {},
      ) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map((json) => _movementFromJson(json, shopId))
          .toList();
    });
  }

  @override
  Future<String> uploadProductImage({
    required String shopId,
    required String productId,
    required Uint8List bytes,
    required String fileName,
  }) {
    return _api.uploadImage(
      '/shops/$shopId/uploads/product-image',
      bytes: bytes,
      fileName: fileName,
    );
  }

  Map<String, dynamic> _productToJson(Product p) {
    return {
      if (p.id.isNotEmpty) 'id': p.id,
      'name': p.name.trim(),
      'sku': p.sku,
      'categoryId': p.categoryId,
      'categoryName': p.categoryName,
      'brand': p.brand,
      'costPriceMinor': p.costPriceMinor,
      'sellingPriceMinor': p.sellingPriceMinor,
      'quantity': p.quantity,
      'minStock': p.minStock,
      'unit': p.unit,
      'imageUrl': p.imageUrl,
      'barcode': p.barcode,
      'variants': p.variants.map((v) => v.toMap()).toList(),
      'attributes': p.attributes,
      'expiryDate': p.expiryDate?.toUtc().toIso8601String(),
    };
  }

  Product _productFromJson(Map<String, dynamic> json, String shopId) {
    final createdAt =
        DateTime.tryParse(json['created_at'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    final updatedAt =
        DateTime.tryParse(json['updated_at'] as String? ?? '')?.toUtc() ??
            createdAt;
    final rawVariants = (json['variants'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((v) => ProductVariant.fromMap(Map<String, dynamic>.from(v)))
        .toList();

    return Product(
      id: json['id'] as String,
      shopId: shopId,
      name: (json['name'] as String?) ?? '',
      sku: json['sku'] as String?,
      categoryId: (json['category_id'] as String?) ?? '',
      categoryName: (json['category_name'] as String?) ?? '',
      brand: json['brand'] as String?,
      costPriceMinor:
          int.tryParse(json['cost_price_minor']?.toString() ?? '') ?? 0,
      sellingPriceMinor:
          int.tryParse(json['selling_price_minor']?.toString() ?? '') ?? 0,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      minStock: (json['min_stock'] as num?)?.toDouble() ?? 5,
      unit: (json['unit'] as String?) ?? 'pcs',
      imageUrl: json['image_url'] as String?,
      barcode: json['barcode'] as String?,
      variants: rawVariants,
      attributes: Map<String, String>.from(
        (json['attributes'] as Map? ?? const {}).map(
          (k, v) => MapEntry(k.toString(), v.toString()),
        ),
      ),
      expiryDate: json['expiry_date'] != null
          ? DateTime.tryParse(json['expiry_date'].toString())?.toUtc()
          : null,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  StockMovement _movementFromJson(Map<String, dynamic> json, String shopId) {
    final createdAt =
        DateTime.tryParse(json['created_at'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    return StockMovement(
      id: json['id'] as String,
      shopId: shopId,
      productId: (json['product_id'] as String?) ?? '',
      productName: (json['product_name'] as String?) ?? '',
      type: StockMovementType.fromString((json['type'] as String?) ?? 'adjustment'),
      quantityDelta: (json['quantity_delta'] as num?)?.toDouble() ?? 0,
      previousQuantity: (json['previous_quantity'] as num?)?.toDouble() ?? 0,
      newQuantity: (json['new_quantity'] as num?)?.toDouble() ?? 0,
      reason: json['reason'] as String?,
      actorId: (json['actor_id'] as String?) ?? '',
      createdAt: createdAt,
    );
  }
}
