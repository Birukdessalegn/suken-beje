import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/config/firebase/firebase_config.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/inventory/data/models/stock_movement_model.dart';
import 'package:suken_beje/features/inventory/domain/entities/stock_movement.dart';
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

/// Executes queued [SyncOperation]s against Firestore with idempotency keys
/// and graceful multi-device stock conflict handling.
class OfflineSyncService {
  OfflineSyncService({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _firestore {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      throw StateError('Firebase is not initialized.');
    }
    return _firestoreOverride ?? FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>> _salesRef(String shopId) =>
      _firestore
          .collection(AppConstants.shopsCollection)
          .doc(shopId)
          .collection(AppConstants.salesSubcollection);

  CollectionReference<Map<String, dynamic>> _productsRef(String shopId) =>
      _firestore
          .collection(AppConstants.shopsCollection)
          .doc(shopId)
          .collection(AppConstants.productsSubcollection);

  CollectionReference<Map<String, dynamic>> _movementsRef(String shopId) =>
      _firestore
          .collection(AppConstants.shopsCollection)
          .doc(shopId)
          .collection(AppConstants.stockMovementsSubcollection);

  /// Returns `true` when [error] is caused by missing network/connectivity
  /// rather than a permanent business/validation failure.
  static bool isOfflineError(Object error) {
    if (error is SocketException) return true;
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

  /// Replays a single [SyncOperation] idempotently.
  Future<SyncResult> processOperation(SyncOperation operation) async {
    switch (operation.type) {
      case SyncOperationType.saleCheckout:
        return _syncSaleCheckout(operation);
      case SyncOperationType.stockAdjustment:
        return _syncStockAdjustment(operation);
    }
  }

  Future<SyncResult> _syncSaleCheckout(SyncOperation operation) async {
    final shopId = operation.shopId;
    final payload = operation.payload;
    final saleId = operation.id;

    // Idempotency check: if sale already exists on server, do not re-apply.
    final existingSale = await _salesRef(shopId).doc(saleId).get();
    if (existingSale.exists) {
      return const SyncResult();
    }

    final sale = saleFromJson(payload, shopId: shopId);
    final now = DateTimeUtils.nowUtc();
    String? conflictMessage;

    await _firestore.runTransaction((tx) async {
      final serverSale = await tx.get(_salesRef(shopId).doc(saleId));
      if (serverSale.exists) return;

      final Map<String, DocumentSnapshot<Map<String, dynamic>>> productSnaps =
          {};
      for (final item in sale.items) {
        productSnaps[item.productId] =
            await tx.get(_productsRef(shopId).doc(item.productId));
      }

      tx.set(_salesRef(shopId).doc(saleId), sale.toFirestore());

      for (final item in sale.items) {
        final snap = productSnaps[item.productId];
        if (snap == null || !snap.exists) {
          conflictMessage =
              'Product "${item.productName}" was deleted before offline sale ${sale.receiptNumber} synced.';
          continue;
        }

        final prevQty = (snap.data()!['quantity'] as num?)?.toDouble() ?? 0;
        final newQty = prevQty - item.quantity;
        var reason = 'Sale ${sale.receiptNumber} (synced)';
        if (newQty < 0) {
          conflictMessage =
              'Stock conflict for "${item.productName}" (${newQty.toStringAsFixed(1)} ${item.unit}) after syncing ${sale.receiptNumber}.';
          reason = '$reason [Stock conflict]';
        }

        tx.update(_productsRef(shopId).doc(item.productId), {
          'quantity': newQty,
          'updatedAt': Timestamp.fromDate(now),
        });

        final movementId = '${saleId}_${item.productId}';
        final movement = StockMovementModel(
          id: movementId,
          shopId: shopId,
          productId: item.productId,
          productName: item.productName,
          type: StockMovementType.sale,
          quantityDelta: -item.quantity,
          previousQuantity: prevQty,
          newQuantity: newQty,
          reason: reason,
          actorId: sale.soldBy,
          createdAt: sale.createdAt,
        );
        tx.set(_movementsRef(shopId).doc(movementId), movement.toFirestore());
      }
    });

    return SyncResult(
      hadConflict: conflictMessage != null,
      conflictMessage: conflictMessage,
    );
  }

  Future<SyncResult> _syncStockAdjustment(SyncOperation operation) async {
    final shopId = operation.shopId;
    final payload = operation.payload;
    final movementId = operation.id;

    // Idempotency check: if movement already exists, skip re-applying delta.
    final existingMovement =
        await _movementsRef(shopId).doc(movementId).get();
    if (existingMovement.exists) {
      return const SyncResult();
    }

    final productId = payload['productId'] as String;
    final productName = payload['productName'] as String? ?? '';
    final quantityDelta = (payload['quantityDelta'] as num).toDouble();
    final type = StockMovementType.fromString(
      payload['movementType'] as String? ?? 'adjustment',
    );
    final actorId = payload['actorId'] as String;
    final reason = payload['reason'] as String?;
    final createdAt =
        DateTime.tryParse(payload['createdAt'] as String? ?? '')?.toUtc() ??
            operation.createdAt;
    final now = DateTimeUtils.nowUtc();

    String? conflictMessage;

    await _firestore.runTransaction((tx) async {
      final existing = await tx.get(_movementsRef(shopId).doc(movementId));
      if (existing.exists) return;

      final productRef = _productsRef(shopId).doc(productId);
      final snap = await tx.get(productRef);
      if (!snap.exists) {
        throw StateError('Product "$productName" no longer exists.');
      }

      final prevQty = (snap.data()?['quantity'] as num?)?.toDouble() ?? 0;
      final newQty = prevQty + quantityDelta;
      var effectiveReason = reason;
      if (newQty < 0) {
        conflictMessage =
            'Stock for "$productName" went negative (${newQty.toStringAsFixed(1)}) after offline adjustment.';
        effectiveReason =
            '${reason ?? 'Offline adjustment'} [Stock conflict]';
      }

      tx.update(productRef, {
        'quantity': newQty,
        'updatedAt': Timestamp.fromDate(now),
      });

      final movement = StockMovementModel(
        id: movementId,
        shopId: shopId,
        productId: productId,
        productName: (snap.data()?['name'] as String?) ?? productName,
        type: type,
        quantityDelta: quantityDelta,
        previousQuantity: prevQty,
        newQuantity: newQty,
        reason: effectiveReason,
        actorId: actorId,
        createdAt: createdAt,
      );
      tx.set(_movementsRef(shopId).doc(movementId), movement.toFirestore());
    });

    return SyncResult(
      hadConflict: conflictMessage != null,
      conflictMessage: conflictMessage,
    );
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
