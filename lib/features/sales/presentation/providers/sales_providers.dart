import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/sales/data/datasources/firestore_sales_datasource.dart';
import 'package:suken_beje/features/sales/data/repositories/sales_repository_impl.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/features/sales/domain/repositories/sales_repository.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/features/sync/presentation/providers/sync_providers.dart';

final firestoreSalesDataSourceProvider =
    Provider<FirestoreSalesDataSource>((ref) {
  return FirestoreSalesDataSource();
});

final salesRepositoryProvider = Provider<SalesRepository>((ref) {
  return SalesRepositoryImpl(
    ref.watch(firestoreSalesDataSourceProvider),
    isOnline: () => ref.read(syncControllerProvider).isOnline,
    enqueueOffline: (op) => ref.read(syncControllerProvider.notifier).enqueue(op),
  );
});

/// Real-time stream of sales for the active shop.
final shopSalesProvider = StreamProvider<List<Sale>>((ref) {
  final shop = ref.watch(activeShopProvider);
  if (shop == null) return Stream.value(const []);
  return ref.watch(salesRepositoryProvider).watchSales(shop.id);
});

/// Sales visible to the current user (Sales Person sees only their own sales),
/// merged with any pending offline sales so receipts & totals update immediately.
final visibleSalesProvider = Provider<List<Sale>>((ref) {
  final syncedSales = ref.watch(shopSalesProvider).valueOrNull ?? const [];
  final pendingOffline = ref.watch(pendingOfflineSalesProvider);
  final syncedIds = syncedSales.map((s) => s.id).toSet();
  final sales = <Sale>[
    ...pendingOffline.where((s) => !syncedIds.contains(s.id)),
    ...syncedSales,
  ];

  final member = ref.watch(activeMembershipProvider).valueOrNull;
  final uid = ref.watch(authStateProvider).valueOrNull;

  if (member != null &&
      !PermissionChecker.hasPermission(member.role, AppPermission.viewAllSales)) {
    return sales.where((s) => s.soldBy == uid).toList();
  }
  return sales;
});

final canViewProfitProvider = Provider<bool>((ref) {
  final member = ref.watch(activeMembershipProvider).valueOrNull;
  if (member == null) return true;
  return PermissionChecker.hasPermission(
    member.role,
    AppPermission.viewProfitReports,
  );
});

/// Cart state for the Point of Sale screen.
class CartState {
  const CartState({
    this.items = const [],
    this.discountMinor = 0,
  });

  final List<CartItem> items;
  final int discountMinor;

  int get subtotalMinor =>
      items.fold<int>(0, (sum, item) => sum + item.lineSubtotalMinor);

  int get clampedDiscountMinor => discountMinor.clamp(0, subtotalMinor);

  int get totalMinor => subtotalMinor - clampedDiscountMinor;

  int get itemCount => items.length;

  CartState copyWith({
    List<CartItem>? items,
    int? discountMinor,
  }) {
    return CartState(
      items: items ?? this.items,
      discountMinor: discountMinor ?? this.discountMinor,
    );
  }
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(const CartState());

  /// Adds 1 unit of [product] (or increments if already in cart),
  /// respecting available stock. Returns `false` if stock limit reached.
  bool addProduct(Product product) {
    if (product.quantity <= 0) return false;
    final index = state.items.indexWhere((i) => i.product.id == product.id);
    if (index == -1) {
      final initialQty = product.quantity >= 1 ? 1.0 : product.quantity;
      state = state.copyWith(
        items: [...state.items, CartItem(product: product, quantity: initialQty)],
      );
      return true;
    }

    final existing = state.items[index];
    final nextQty = existing.quantity + 1;
    if (nextQty > product.quantity) return false;

    final updated = [...state.items];
    updated[index] = existing.copyWith(quantity: nextQty);
    state = state.copyWith(items: updated);
    return true;
  }

  bool updateQuantity(String productId, double newQuantity) {
    final index = state.items.indexWhere((i) => i.product.id == productId);
    if (index == -1) return false;

    if (newQuantity <= 0) {
      removeItem(productId);
      return true;
    }

    final item = state.items[index];
    if (newQuantity > item.product.quantity) return false;

    final updated = [...state.items];
    updated[index] = item.copyWith(quantity: newQuantity);
    state = state.copyWith(items: updated);
    return true;
  }

  void removeItem(String productId) {
    state = state.copyWith(
      items: state.items.where((i) => i.product.id != productId).toList(),
    );
  }

  void setDiscountMinor(int discountMinor) {
    state = state.copyWith(discountMinor: discountMinor < 0 ? 0 : discountMinor);
  }

  void clear() {
    state = const CartState();
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier();
});
