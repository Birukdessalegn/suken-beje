import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/sales/data/datasources/firestore_sales_datasource.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/features/sales/domain/repositories/sales_repository.dart';
import 'package:suken_beje/features/sync/data/services/offline_sync_service.dart';
import 'package:suken_beje/features/sync/domain/entities/sync_operation.dart';
import 'package:uuid/uuid.dart';

class ApiSalesRepository implements SalesRepository {
  ApiSalesRepository(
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
  Stream<List<Sale>> watchSales(String shopId) {
    return _api.watchTopic('sales_$shopId', () async {
      if (_api.token == null) return const <Sale>[];
      final list = await _api.get('/shops/$shopId/sales') as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map((json) => _saleFromJson(json, shopId))
          .toList();
    });
  }

  @override
  Future<Sale?> getSale(String shopId, String saleId) async {
    final list = await _api.get('/shops/$shopId/sales') as List<dynamic>;
    for (final raw in list.whereType<Map<String, dynamic>>()) {
      if (raw['id'] == saleId) return _saleFromJson(raw, shopId);
    }
    return null;
  }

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
      final saleId = _uuid.v4();
      final data = await _api.post(
        '/shops/$shopId/sales/checkout',
        body: {
          'id': saleId,
          'items': cartItems
              .map(
                (c) => {
                  'productId': c.product.id,
                  'productName': c.product.name,
                  'quantity': c.quantity,
                },
              )
              .toList(),
          'discountMinor': discountMinor,
          'paymentMethod': paymentMethod.value,
          'customerName': customerName,
          'notes': notes,
          'soldByName': soldByName,
        },
      ) as Map<String, dynamic>;

      _api.notifyChanged('sales_$shopId');
      _api.notifyChanged('products_$shopId');
      _api.notifyChanged('movements_$shopId');
      return _saleFromJson(data, shopId);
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

    final sale = Sale(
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
  }) async {
    await _api.post('/shops/$shopId/sales/$saleId/refund');
    _api.notifyChanged('sales_$shopId');
    _api.notifyChanged('products_$shopId');
    _api.notifyChanged('movements_$shopId');
  }

  Sale _saleFromJson(Map<String, dynamic> json, String shopId) {
    final rawItems = (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();

    final items = rawItems
        .map(
          (m) => SaleItem(
            productId: (m['product_id'] ?? m['productId'] ?? '') as String,
            productName:
                (m['product_name'] ?? m['productName'] ?? '') as String,
            unit: (m['unit'] as String?) ?? 'pcs',
            quantity: (m['quantity'] as num?)?.toDouble() ?? 0,
            sellingPriceMinor: int.tryParse(
                  (m['selling_price_minor'] ?? m['sellingPriceMinor'] ?? 0)
                      .toString(),
                ) ??
                0,
            costPriceMinor: int.tryParse(
                  (m['cost_price_minor'] ?? m['costPriceMinor'] ?? 0)
                      .toString(),
                ) ??
                0,
          ),
        )
        .toList();

    final createdAt =
        DateTime.tryParse(json['created_at'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    final updatedAt =
        DateTime.tryParse(json['updated_at'] as String? ?? '')?.toUtc() ??
            createdAt;

    return Sale(
      id: json['id'] as String,
      shopId: shopId,
      receiptNumber: (json['receipt_number'] as String?) ?? '',
      items: items,
      subtotalMinor:
          int.tryParse(json['subtotal_minor']?.toString() ?? '') ?? 0,
      discountMinor:
          int.tryParse(json['discount_minor']?.toString() ?? '') ?? 0,
      totalAmountMinor:
          int.tryParse(json['total_amount_minor']?.toString() ?? '') ?? 0,
      totalCogsMinor:
          int.tryParse(json['total_cogs_minor']?.toString() ?? '') ?? 0,
      grossProfitMinor:
          int.tryParse(json['gross_profit_minor']?.toString() ?? '') ?? 0,
      paymentMethod: PaymentMethod.fromString(
        (json['payment_method'] as String?) ?? 'cash',
      ),
      customerName: json['customer_name'] as String?,
      notes: json['notes'] as String?,
      soldBy: (json['sold_by'] as String?) ?? '',
      soldByName: json['sold_by_name'] as String?,
      status: SaleStatus.fromString((json['status'] as String?) ?? 'completed'),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
