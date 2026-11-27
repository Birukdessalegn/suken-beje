import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/config/firebase/firebase_config.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/inventory/data/models/stock_movement_model.dart';
import 'package:suken_beje/features/inventory/domain/entities/stock_movement.dart';
import 'package:suken_beje/features/sales/data/models/sale_model.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:uuid/uuid.dart';

class InsufficientStockException implements Exception {
  const InsufficientStockException(this.productName);
  final String productName;

  @override
  String toString() => 'Not enough stock available for $productName';
}

class FirestoreSalesDataSource {
  FirestoreSalesDataSource({
    FirebaseFirestore? firestore,
    Uuid? uuid,
  })  : _firestoreOverride = firestore,
        _uuid = uuid ?? const Uuid();

  final FirebaseFirestore? _firestoreOverride;
  final Uuid _uuid;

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

  Stream<List<SaleModel>> watchSales(String shopId) {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      return Stream.value(const []);
    }
    return _salesRef(shopId)
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => SaleModel.fromFirestore(doc, shopId: shopId))
              .toList(),
        );
  }

  Future<SaleModel?> getSale(String shopId, String saleId) async {
    final doc = await _salesRef(shopId).doc(saleId).get();
    if (!doc.exists) return null;
    return SaleModel.fromFirestore(doc, shopId: shopId);
  }

  Future<SaleModel> checkout({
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

    final now = DateTimeUtils.nowUtc();
    final saleId = _uuid.v4();
    final receiptNumber =
        'SB-${now.millisecondsSinceEpoch.toString().substring(7)}';

    late SaleModel createdSale;

    await _firestore.runTransaction((tx) async {
      // 1. Read all product documents before performing any writes
      final Map<String, DocumentSnapshot<Map<String, dynamic>>> productSnaps =
          {};
      for (final item in cartItems) {
        final ref = _productsRef(shopId).doc(item.product.id);
        productSnaps[item.product.id] = await tx.get(ref);
      }

      // 2. Validate availability & compute authoritative totals using server prices
      final List<SaleItem> saleItems = [];
      int subtotalMinor = 0;
      int totalCogsMinor = 0;

      for (final item in cartItems) {
        final snap = productSnaps[item.product.id]!;
        if (!snap.exists) {
          throw InsufficientStockException(item.product.name);
        }
        final data = snap.data()!;
        final availableQty = (data['quantity'] as num?)?.toDouble() ?? 0;
        final productName = (data['name'] as String?) ?? item.product.name;
        final unit = (data['unit'] as String?) ?? item.product.unit;
        final sellingPriceMinor =
            (data['sellingPriceMinor'] as num?)?.toInt() ??
                item.product.sellingPriceMinor;
        final costPriceMinor = (data['costPriceMinor'] as num?)?.toInt() ??
            item.product.costPriceMinor;

        if (availableQty < item.quantity) {
          throw InsufficientStockException(productName);
        }

        final saleItem = SaleItem(
          productId: item.product.id,
          productName: productName,
          unit: unit,
          quantity: item.quantity,
          sellingPriceMinor: sellingPriceMinor,
          costPriceMinor: costPriceMinor,
        );

        saleItems.add(saleItem);
        subtotalMinor += saleItem.lineRevenueMinor;
        totalCogsMinor += saleItem.lineCogsMinor;
      }

      final clampedDiscount =
          discountMinor.clamp(0, subtotalMinor);
      final totalAmountMinor = subtotalMinor - clampedDiscount;
      final grossProfitMinor = totalAmountMinor - totalCogsMinor;

      createdSale = SaleModel(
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

      // 3. Write sale document
      tx.set(_salesRef(shopId).doc(saleId), createdSale.toFirestore());

      // 4. Deduct stock & record stock movements
      for (final item in cartItems) {
        final snap = productSnaps[item.product.id]!;
        final prevQty = (snap.data()!['quantity'] as num?)?.toDouble() ?? 0;
        final newQty = prevQty - item.quantity;

        tx.update(_productsRef(shopId).doc(item.product.id), {
          'quantity': newQty,
          'updatedAt': Timestamp.fromDate(now),
        });

        final movementRef = _movementsRef(shopId).doc();
        final movement = StockMovementModel(
          id: movementRef.id,
          shopId: shopId,
          productId: item.product.id,
          productName: item.product.name,
          type: StockMovementType.sale,
          quantityDelta: -item.quantity,
          previousQuantity: prevQty,
          newQuantity: newQty,
          reason: 'Sale $receiptNumber',
          actorId: soldBy,
          createdAt: now,
        );
        tx.set(movementRef, movement.toFirestore());
      }
    });

    return createdSale;
  }

  Future<void> refundSale({
    required String shopId,
    required String saleId,
    required String actorId,
  }) async {
    final now = DateTimeUtils.nowUtc();

    await _firestore.runTransaction((tx) async {
      final saleRef = _salesRef(shopId).doc(saleId);
      final saleSnap = await tx.get(saleRef);
      if (!saleSnap.exists) {
        throw StateError('Sale not found.');
      }

      final sale = SaleModel.fromFirestore(saleSnap, shopId: shopId);
      if (sale.isRefunded) {
        throw StateError('Sale has already been refunded.');
      }

      final Map<String, DocumentSnapshot<Map<String, dynamic>>> productSnaps =
          {};
      for (final item in sale.items) {
        productSnaps[item.productId] =
            await tx.get(_productsRef(shopId).doc(item.productId));
      }

      tx.update(saleRef, {
        'status': SaleStatus.refunded.value,
        'updatedAt': Timestamp.fromDate(now),
      });

      for (final item in sale.items) {
        final snap = productSnaps[item.productId];
        if (snap == null || !snap.exists) continue;
        final prevQty = (snap.data()!['quantity'] as num?)?.toDouble() ?? 0;
        final newQty = prevQty + item.quantity;

        tx.update(_productsRef(shopId).doc(item.productId), {
          'quantity': newQty,
          'updatedAt': Timestamp.fromDate(now),
        });

        final movementRef = _movementsRef(shopId).doc();
        final movement = StockMovementModel(
          id: movementRef.id,
          shopId: shopId,
          productId: item.productId,
          productName: item.productName,
          type: StockMovementType.returnItem,
          quantityDelta: item.quantity,
          previousQuantity: prevQty,
          newQuantity: newQty,
          reason: 'Refund ${sale.receiptNumber}',
          actorId: actorId,
          createdAt: now,
        );
        tx.set(movementRef, movement.toFirestore());
      }
    });
  }
}
