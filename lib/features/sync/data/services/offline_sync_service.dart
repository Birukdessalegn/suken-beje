import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/features/sales/data/models/sale_model.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/features/sync/domain/entities/sync_operation.dart';

class SyncResult {
  const SyncResult({
    this.hadConflict = false,
    this.conflictMessage,
  });

  final bool hadConflict;
  final String? conflictMessage;
}

/// Executes queued [SyncOperation]s against the REST API with idempotency keys
/// and graceful multi-device stock conflict handling.
class OfflineSyncService {
  OfflineSyncService({ApiClient? api}) : _api = api;

  final ApiClient? _api;

  /// Returns `true` when [error] is caused by missing network/connectivity
  /// rather than a permanent business/validation failure.
  static bool isOfflineError(Object error) {
    if (error is SocketException) return true;
    if (error is ApiException) {
      return error.statusCode == null ||
          error.statusCode == 502 ||
          error.statusCode == 503 ||
          error.statusCode == 504;
    }
    if (error is FirebaseException) {
      return error.code == 'unavailable' ||
          error.code == 'deadline-exceeded' ||
          error.code == 'aborted' ||
          error.code == 'network-request-failed';
    }
    final msg = error.toString().toLowerCase();
    return msg.contains('unavailable') ||
        msg.contains('network') ||
        msg.contains('offline') ||
        msg.contains('socketexception');
  }

  /// Replays a single [SyncOperation] idempotently against the REST API.
  Future<SyncResult> processOperation(SyncOperation operation) async {
    final api = _api;
    if (api == null) {
      throw StateError('API client is not configured for sync.');
    }

    switch (operation.type) {
      case SyncOperationType.saleCheckout:
        return _syncSaleCheckout(api, operation);
      case SyncOperationType.stockAdjustment:
        return _syncStockAdjustment(api, operation);
    }
  }

  Future<SyncResult> _syncSaleCheckout(
    ApiClient api,
    SyncOperation operation,
  ) async {
    final shopId = operation.shopId;
    final sale = saleFromJson(operation.payload, shopId: shopId);

    await api.post(
      '/shops/$shopId/sales/checkout',
      body: {
        'id': sale.id,
        'receiptNumber': sale.receiptNumber,
        'items': sale.items
            .map(
              (i) => {
                'productId': i.productId,
                'productName': i.productName,
                'quantity': i.quantity,
              },
            )
            .toList(),
        'discountMinor': sale.discountMinor,
        'paymentMethod': sale.paymentMethod.value,
        'customerName': sale.customerName,
        'notes': sale.notes,
        'soldByName': sale.soldByName,
        'allowNegativeOnSync': true,
      },
    );

    api.notifyChanged('sales_$shopId');
    api.notifyChanged('products_$shopId');
    api.notifyChanged('movements_$shopId');
    return const SyncResult();
  }

  Future<SyncResult> _syncStockAdjustment(
    ApiClient api,
    SyncOperation operation,
  ) async {
    final shopId = operation.shopId;
    final payload = operation.payload;

    await api.post(
      '/shops/$shopId/products/${payload['productId']}/adjust-stock',
      body: {
        'movementId': operation.id,
        'quantityDelta': payload['quantityDelta'],
        'type': payload['movementType'] ?? 'adjustment',
        'reason': payload['reason'],
        'allowNegativeOnSync': true,
      },
    );

    api.notifyChanged('products_$shopId');
    api.notifyChanged('movements_$shopId');
    return const SyncResult();
  }

  static Map<String, dynamic> saleToJson(Sale sale) {
    return {
      'id': sale.id,
      'shopId': sale.shopId,
      'receiptNumber': sale.receiptNumber,
      'items': sale.items
          .map(
            (i) => {
              'productId': i.productId,
              'productName': i.productName,
              'unit': i.unit,
              'quantity': i.quantity,
              'sellingPriceMinor': i.sellingPriceMinor,
              'costPriceMinor': i.costPriceMinor,
            },
          )
          .toList(),
      'subtotalMinor': sale.subtotalMinor,
      'discountMinor': sale.discountMinor,
      'totalAmountMinor': sale.totalAmountMinor,
      'totalCogsMinor': sale.totalCogsMinor,
      'grossProfitMinor': sale.grossProfitMinor,
      'paymentMethod': sale.paymentMethod.value,
      'customerName': sale.customerName,
      'notes': sale.notes,
      'soldBy': sale.soldBy,
      'soldByName': sale.soldByName,
      'status': sale.status.value,
      'createdAt': sale.createdAt.toUtc().toIso8601String(),
      'updatedAt': sale.updatedAt.toUtc().toIso8601String(),
    };
  }

  static SaleModel saleFromJson(
    Map<String, dynamic> json, {
    required String shopId,
  }) {
    final rawItems = (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
    final items = rawItems
        .map(
          (m) => SaleItem(
            productId: m['productId'] as String? ?? '',
            productName: m['productName'] as String? ?? '',
            unit: m['unit'] as String? ?? 'pcs',
            quantity: (m['quantity'] as num?)?.toDouble() ?? 0,
            sellingPriceMinor: (m['sellingPriceMinor'] as num?)?.toInt() ?? 0,
            costPriceMinor: (m['costPriceMinor'] as num?)?.toInt() ?? 0,
          ),
        )
        .toList();

    final createdAt =
        DateTime.tryParse(json['createdAt'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    final updatedAt =
        DateTime.tryParse(json['updatedAt'] as String? ?? '')?.toUtc() ??
            createdAt;

    return SaleModel(
      id: json['id'] as String? ?? '',
      shopId: shopId,
      receiptNumber: json['receiptNumber'] as String? ?? '',
      items: items,
      subtotalMinor: (json['subtotalMinor'] as num?)?.toInt() ?? 0,
      discountMinor: (json['discountMinor'] as num?)?.toInt() ?? 0,
      totalAmountMinor: (json['totalAmountMinor'] as num?)?.toInt() ?? 0,
      totalCogsMinor: (json['totalCogsMinor'] as num?)?.toInt() ?? 0,
      grossProfitMinor: (json['grossProfitMinor'] as num?)?.toInt() ?? 0,
      paymentMethod:
          PaymentMethod.fromString(json['paymentMethod'] as String? ?? 'cash'),
      customerName: json['customerName'] as String?,
      notes: json['notes'] as String?,
      soldBy: json['soldBy'] as String? ?? '',
      soldByName: json['soldByName'] as String?,
      status: SaleStatus.fromString(json['status'] as String? ?? 'completed'),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
