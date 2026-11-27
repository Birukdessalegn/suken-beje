import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:suken_beje/config/firebase/firebase_config.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/inventory/data/models/product_model.dart';
import 'package:suken_beje/features/inventory/data/models/stock_movement_model.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/domain/entities/stock_movement.dart';
import 'package:uuid/uuid.dart';

class FirestoreInventoryDataSource {
  FirestoreInventoryDataSource({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    Uuid? uuid,
  })  : _firestoreOverride = firestore,
        _storageOverride = storage,
        _uuid = uuid ?? const Uuid();

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseStorage? _storageOverride;
  final Uuid _uuid;

  FirebaseFirestore get _firestore {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      throw StateError('Firebase is not initialized.');
    }
    return _firestoreOverride ?? FirebaseFirestore.instance;
  }

  FirebaseStorage get _storage {
    if (!FirebaseConfig.isInitialized && _storageOverride == null) {
      throw StateError('Firebase is not initialized.');
    }
    return _storageOverride ?? FirebaseStorage.instance;
  }

  CollectionReference<Map<String, dynamic>> _productsRef(String shopId) {
    return _firestore
        .collection(AppConstants.shopsCollection)
        .doc(shopId)
        .collection(AppConstants.productsSubcollection);
  }

  CollectionReference<Map<String, dynamic>> _movementsRef(String shopId) {
    return _firestore
        .collection(AppConstants.shopsCollection)
        .doc(shopId)
        .collection(AppConstants.stockMovementsSubcollection);
  }

  Stream<List<ProductModel>> watchProducts(String shopId) {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      return Stream.value(const []);
    }
    return _productsRef(shopId).orderBy('name').snapshots().map(
          (snap) => snap.docs
              .map((doc) => ProductModel.fromFirestore(doc, shopId: shopId))
              .toList(),
        );
  }

  Future<ProductModel?> getProduct(String shopId, String productId) async {
    final doc = await _productsRef(shopId).doc(productId).get();
    if (!doc.exists) return null;
    return ProductModel.fromFirestore(doc, shopId: shopId);
  }

  Future<ProductModel> createProduct({
    required Product product,
    required String actorId,
  }) async {
    final now = DateTimeUtils.nowUtc();
    final productId = product.id.isEmpty ? _uuid.v4() : product.id;
    final model = ProductModel(
      id: productId,
      shopId: product.shopId,
      name: product.name,
      sku: product.sku,
      categoryId: product.categoryId,
      categoryName: product.categoryName,
      brand: product.brand,
      costPriceMinor: product.costPriceMinor,
      sellingPriceMinor: product.sellingPriceMinor,
      quantity: product.quantity,
      minStock: product.minStock,
      unit: product.unit,
      imageUrl: product.imageUrl,
      barcode: product.barcode,
      variants: product.variants,
      attributes: product.attributes,
      expiryDate: product.expiryDate,
      createdAt: now,
      updatedAt: now,
    );

    final batch = _firestore.batch();
    final productRef = _productsRef(product.shopId).doc(productId);
    batch.set(productRef, model.toFirestore(isNew: true));

    if (product.quantity > 0) {
      final movementRef = _movementsRef(product.shopId).doc();
      final movement = StockMovementModel(
        id: movementRef.id,
        shopId: product.shopId,
        productId: productId,
        productName: product.name.trim(),
        type: StockMovementType.initial,
        quantityDelta: product.quantity,
        previousQuantity: 0,
        newQuantity: product.quantity,
        reason: 'Initial product creation',
        actorId: actorId,
        createdAt: now,
      );
      batch.set(movementRef, movement.toFirestore());
    }

    await batch.commit();
    return model;
  }

  Future<void> updateProduct(Product product) async {
    final model = ProductModel.fromEntity(product);
    await _productsRef(product.shopId).doc(product.id).update(
          model.toFirestore(isNew: false),
        );
  }

  Future<void> deleteProduct({
    required String shopId,
    required String productId,
  }) async {
    await _productsRef(shopId).doc(productId).delete();
  }

  Future<void> adjustStock({
    required String shopId,
    required String productId,
    required double quantityDelta,
    required StockMovementType type,
    required String actorId,
    String? reason,
  }) async {
    final productRef = _productsRef(shopId).doc(productId);
    final movementRef = _movementsRef(shopId).doc();
    final now = DateTimeUtils.nowUtc();

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(productRef);
      if (!snap.exists) {
        throw StateError('Product not found.');
      }
      final currentQty = (snap.data()?['quantity'] as num?)?.toDouble() ?? 0;
      final productName = (snap.data()?['name'] as String?) ?? '';
      final newQty = currentQty + quantityDelta;
      if (newQty < 0) {
        throw StateError('Stock quantity cannot become negative.');
      }

      tx.update(productRef, {
        'quantity': newQty,
        'updatedAt': Timestamp.fromDate(now),
      });

      final movement = StockMovementModel(
        id: movementRef.id,
        shopId: shopId,
        productId: productId,
        productName: productName,
        type: type,
        quantityDelta: quantityDelta,
        previousQuantity: currentQty,
        newQuantity: newQty,
        reason: reason,
        actorId: actorId,
        createdAt: now,
      );
      tx.set(movementRef, movement.toFirestore());
    });
  }

  Stream<List<StockMovementModel>> watchStockMovements(
    String shopId, {
    String? productId,
  }) {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      return Stream.value(const []);
    }
    Query<Map<String, dynamic>> query = _movementsRef(shopId);
    if (productId != null) {
      query = query.where('productId', isEqualTo: productId).limit(100);
    } else {
      query = query.orderBy('createdAt', descending: true).limit(100);
    }
    return query.snapshots().map(
          (snap) => snap.docs
              .map(
                (doc) => StockMovementModel.fromFirestore(doc, shopId: shopId),
              )
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        );
  }

  Future<String> uploadProductImage({
    required String shopId,
    required String productId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final sanitized = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final ref = _storage.ref('shops/$shopId/products/$productId/$sanitized');
    final task = await ref.putData(bytes);
    return task.ref.getDownloadURL();
  }
}
