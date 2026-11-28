import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/features/inventory/data/datasources/firestore_inventory_datasource.dart';
import 'package:suken_beje/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/domain/entities/stock_movement.dart';
import 'package:suken_beje/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/features/sync/presentation/providers/sync_providers.dart';

final firestoreInventoryDataSourceProvider =
    Provider<FirestoreInventoryDataSource>((ref) {
  return FirestoreInventoryDataSource();
});

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return InventoryRepositoryImpl(
    ref.watch(firestoreInventoryDataSourceProvider),
    isOnline: () => ref.read(syncControllerProvider).isOnline,
    enqueueOffline: (op) => ref.read(syncControllerProvider.notifier).enqueue(op),
  );
});

/// Real-time stream of products for the active shop.
final shopProductsProvider = StreamProvider<List<Product>>((ref) {
  final shop = ref.watch(activeShopProvider);
  if (shop == null) return Stream.value(const []);
  return ref.watch(inventoryRepositoryProvider).watchProducts(shop.id);
});

/// Real-time stream of stock movements for a specific product (or shop).
final productStockMovementsProvider =
    StreamProvider.family<List<StockMovement>, String?>((ref, productId) {
  final shop = ref.watch(activeShopProvider);
  if (shop == null) return Stream.value(const []);
  return ref
      .watch(inventoryRepositoryProvider)
      .watchStockMovements(shop.id, productId: productId);
});

// UI Filter States
final inventorySearchQueryProvider = StateProvider<String>((ref) => '');
final inventoryCategoryFilterProvider = StateProvider<String?>((ref) => null);
final inventoryLowStockOnlyProvider = StateProvider<bool>((ref) => false);

/// Pure filter helper for unit testing and UI presentation.
List<Product> filterProducts({
  required List<Product> products,
  required String query,
  String? categoryId,
  required bool lowStockOnly,
}) {
  final q = query.trim().toLowerCase();
  return products.where((product) {
    if (categoryId != null && product.categoryId != categoryId) {
      return false;
    }
    if (lowStockOnly && !product.isLowStock) {
      return false;
    }
    if (q.isNotEmpty) {
      final matchesName = product.name.toLowerCase().contains(q);
      final matchesSku = (product.sku ?? '').toLowerCase().contains(q);
      final matchesBarcode = (product.barcode ?? '').toLowerCase().contains(q);
      final matchesBrand = (product.brand ?? '').toLowerCase().contains(q);
      if (!matchesName && !matchesSku && !matchesBarcode && !matchesBrand) {
        return false;
      }
    }
    return true;
  }).toList();
}

final filteredProductsProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(shopProductsProvider).valueOrNull ?? const [];
  final query = ref.watch(inventorySearchQueryProvider);
  final categoryId = ref.watch(inventoryCategoryFilterProvider);
  final lowStockOnly = ref.watch(inventoryLowStockOnlyProvider);

  return filterProducts(
    products: products,
    query: query,
    categoryId: categoryId,
    lowStockOnly: lowStockOnly,
  );
});

/// Role-based permission helpers for inventory UI.
final canManageInventoryProvider = Provider<bool>((ref) {
  final member = ref.watch(activeMembershipProvider).valueOrNull;
  if (member == null) return true; // Default for offline/owner onboarding
  return PermissionChecker.hasPermission(
    member.role,
    AppPermission.manageInventory,
  );
});

final canViewCostPriceProvider = Provider<bool>((ref) {
  final member = ref.watch(activeMembershipProvider).valueOrNull;
  if (member == null) return true;
  return PermissionChecker.hasPermission(
    member.role,
    AppPermission.viewCostPrices,
  );
});
