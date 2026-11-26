import 'dart:typed_data';

import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/domain/entities/stock_movement.dart';

abstract interface class InventoryRepository {
  Stream<List<Product>> watchProducts(String shopId);

  Future<Product?> getProduct(String shopId, String productId);

  Future<Product> createProduct({
    required Product product,
    required String actorId,
  });

  Future<void> updateProduct(Product product);

  Future<void> deleteProduct({
    required String shopId,
    required String productId,
  });

  Future<void> adjustStock({
    required String shopId,
    required String productId,
    required double quantityDelta,
    required StockMovementType type,
    required String actorId,
    String? reason,
  });

  Stream<List<StockMovement>> watchStockMovements(
    String shopId, {
    String? productId,
  });

  Future<String> uploadProductImage({
    required String shopId,
    required String productId,
    required Uint8List bytes,
    required String fileName,
  });
}
