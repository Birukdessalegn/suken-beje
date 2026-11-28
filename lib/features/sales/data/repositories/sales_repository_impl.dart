import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/sales/data/datasources/firestore_sales_datasource.dart';
import 'package:suken_beje/features/sales/data/models/sale_model.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/features/sales/domain/repositories/sales_repository.dart';
import 'package:suken_beje/features/sync/data/services/offline_sync_service.dart';
import 'package:suken_beje/features/sync/domain/entities/sync_operation.dart';
import 'package:uuid/uuid.dart';

class SalesRepositoryImpl implements SalesRepository {
  SalesRepositoryImpl(
    this._dataSource, {
    bool Function()? isOnline,
    Future<void> Function(SyncOperation operation)? enqueueOffline,
    Uuid? uuid,
  })  : _isOnline = isOnline,
        _enqueueOffline = enqueueOffline,
        _uuid = uuid ?? const Uuid();

  final FirestoreSalesDataSource _dataSource;
  final bool Function()? _isOnline;
  final Future<void> Function(SyncOperation operation)? _enqueueOffline;
  final Uuid _uuid;

  @override
  Stream<List<Sale>> watchSales(String shopId) =>
      _dataSource.watchSales(shopId);

  @override
  Future<Sale?> getSale(String shopId, String saleId) =>
      _dataSource.getSale(shopId, saleId);

  @override
  Future<Sale> checkout({
    required String shopId,
    required List<CartItem> cartItems,
    required int discountMinor,
    required PaymentMethod paymentMethod,
    required String soldBy,
    String? soldByName,
    String? customerName,
    String? notes,
  }) async {
    final online = _isOnline?.call() ?? true;
    if (!online && _enqueueOffline != null) {
      return _queueOfflineCheckout(
        shopId: shopId,
        cartItems: cartItems,
        discountMinor: discountMinor,
        paymentMethod: paymentMethod,
        soldBy: soldBy,
        soldByName: soldByName,
        customerName: customerName,
        notes: notes,
      );
    }

    try {
      return await _dataSource.checkout(
        shopId: shopId,
        cartItems: cartItems,
        discountMinor: discountMinor,
        paymentMethod: paymentMethod,
        soldBy: soldBy,
        soldByName: soldByName,
        customerName: customerName,
        notes: notes,
      );
    } catch (e) {
      if (_enqueueOffline != null && OfflineSyncService.isOfflineError(e)) {
        return _queueOfflineCheckout(
          shopId: shopId,
          cartItems: cartItems,
          discountMinor: discountMinor,
          paymentMethod: paymentMethod,
          soldBy: soldBy,
          soldByName: soldByName,
          customerName: customerName,
          notes: notes,
        );
      }
      rethrow;
    }
  }

  Future<Sale> _queueOfflineCheckout({
    required String shopId,
    required List<CartItem> cartItems,
    required int discountMinor,
    required PaymentMethod paymentMethod,
    required String soldBy,
    String? soldByName,
    String? customerName,
    String? notes,
  }) async {
    if (cartItems.isEmpty) {
      throw ArgumentError('Cannot checkout with an empty cart.');
    }

    for (final item in cartItems) {
      if (item.product.quantity < item.quantity) {
        throw InsufficientStockException(item.product.name);
      }
    }

    final now = DateTimeUtils.nowUtc();
    final saleId = _uuid.v4();
    final receiptNumber =
        'SB-${now.millisecondsSinceEpoch.toString().substring(7)}';

    final saleItems = cartItems
        .map(
          (item) => SaleItem(
            productId: item.product.id,
            productName: item.product.name,
            unit: item.product.unit,
            quantity: item.quantity,
            sellingPriceMinor: item.product.sellingPriceMinor,
            costPriceMinor: item.product.costPriceMinor,
          ),
        )
        .toList();

    final subtotalMinor =
        saleItems.fold<int>(0, (sum, i) => sum + i.lineRevenueMinor);
    final totalCogsMinor =
        saleItems.fold<int>(0, (sum, i) => sum + i.lineCogsMinor);
    final clampedDiscount = discountMinor.clamp(0, subtotalMinor);
    final totalAmountMinor = subtotalMinor - clampedDiscount;
    final grossProfitMinor = totalAmountMinor - totalCogsMinor;

    final sale = SaleModel(
      id: saleId,
      shopId: shopId,
      receiptNumber: receiptNumber,
      items: saleItems,
      subtotalMinor: subtotalMinor,
      discountMinor: clampedDiscount,
      totalAmountMinor: totalAmountMinor,
      totalCogsMinor: totalCogsMinor,
      grossProfitMinor: grossProfitMinor,
      paymentMethod: paymentMethod,
      customerName: customerName,
      notes: notes,
      soldBy: soldBy,
      soldByName: soldByName,
      status: SaleStatus.completed,
      createdAt: now,
      updatedAt: now,
    );

    await _enqueueOffline!(
      SyncOperation(
        id: saleId,
        shopId: shopId,
        type: SyncOperationType.saleCheckout,
        payload: OfflineSyncService.saleToJson(sale),
        createdAt: now,
      ),
    );

    return sale;
  }

  @override
  Future<void> refundSale({
    required String shopId,
    required String saleId,
    required String actorId,
  }) {
    return _dataSource.refundSale(
      shopId: shopId,
      saleId: saleId,
      actorId: actorId,
    );
  }
}
