import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/config/firebase/firebase_config.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/inventory/data/models/stock_movement_model.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/domain/entities/stock_movement.dart';
import 'package:suken_beje/features/loans/data/models/item_loan_model.dart';
import 'package:suken_beje/features/loans/domain/entities/item_loan.dart';
import 'package:suken_beje/features/sales/data/models/sale_model.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:uuid/uuid.dart';

class FirestoreLoanDataSource {
  FirestoreLoanDataSource({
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

  CollectionReference<Map<String, dynamic>> _loansRef(String shopId) =>
      _firestore
          .collection(AppConstants.shopsCollection)
          .doc(shopId)
          .collection(AppConstants.loansSubcollection);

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

  CollectionReference<Map<String, dynamic>> _salesRef(String shopId) =>
      _firestore
          .collection(AppConstants.shopsCollection)
          .doc(shopId)
          .collection(AppConstants.salesSubcollection);

  Stream<List<ItemLoanModel>> watchLoans(String shopId) {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      return Stream.value(const []);
    }
    return _loansRef(shopId)
        .orderBy('lentAt', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => ItemLoanModel.fromFirestore(doc, shopId: shopId))
              .toList(),
        );
  }

  Future<ItemLoanModel> lendItem({
    required String shopId,
    required Product product,
    required double quantity,
    required int agreedUnitPriceMinor,
    required String borrowerShopName,
    String? borrowerPhone,
    String? notes,
    required String lentBy,
    String? lentByName,
  }) async {
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be greater than zero.');
    }

    final now = DateTimeUtils.nowUtc();
    final loanId = _uuid.v4();
    final productRef = _productsRef(shopId).doc(product.id);
    final loanRef = _loansRef(shopId).doc(loanId);
    final movementRef = _movementsRef(shopId).doc();

    late ItemLoanModel createdLoan;

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(productRef);
      if (!snap.exists) {
        throw StateError('Product not found.');
      }
      final currentQty = (snap.data()?['quantity'] as num?)?.toDouble() ?? 0;
      if (currentQty < quantity) {
        throw StateError('Not enough stock available for ${product.name}.');
      }
      final newQty = currentQty - quantity;
      final agreedTotalMinor = (quantity * agreedUnitPriceMinor).round();

      createdLoan = ItemLoanModel(
        id: loanId,
        shopId: shopId,
        productId: product.id,
        productName: product.name,
        unit: product.unit,
        quantity: quantity,
        costPriceMinor: product.costPriceMinor,
        agreedUnitPriceMinor: agreedUnitPriceMinor,
        agreedTotalMinor: agreedTotalMinor,
        borrowerShopName: borrowerShopName.trim(),
        borrowerPhone: borrowerPhone?.trim(),
        notes: notes?.trim(),
        status: LoanStatus.lent,
        lentBy: lentBy,
        lentByName: lentByName,
        lentAt: now,
        updatedAt: now,
      );

      tx.update(productRef, {
        'quantity': newQty,
        'updatedAt': Timestamp.fromDate(now),
      });
      tx.set(loanRef, createdLoan.toFirestore());
      tx.set(
        movementRef,
        StockMovementModel(
          id: movementRef.id,
          shopId: shopId,
          productId: product.id,
          productName: product.name,
          type: StockMovementType.adjustment,
          quantityDelta: -quantity,
          previousQuantity: currentQty,
          newQuantity: newQty,
          reason: 'Lent to ${borrowerShopName.trim()}',
          actorId: lentBy,
          createdAt: now,
        ).toFirestore(),
      );
    });

    return createdLoan;
  }

  /// Marks a lent item as paid at the agreed deal price and creates a
  /// completed Sale record without double-deducting stock.
  Future<void> markAsPaid({
    required ItemLoan loan,
    required PaymentMethod paymentMethod,
    required String actorId,
    String? actorName,
  }) async {
    final now = DateTimeUtils.nowUtc();
    final loanRef = _loansRef(loan.shopId).doc(loan.id);
    final saleId = _uuid.v4();
    final receiptNumber =
        'LN-${now.millisecondsSinceEpoch.toString().substring(7)}';

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(loanRef);
      if (!snap.exists) {
        throw StateError('Loan record not found.');
      }
      final current = ItemLoanModel.fromFirestore(snap, shopId: loan.shopId);
      if (!current.isLent) {
        throw StateError('Loan is already ${current.status.displayName}.');
      }

      final saleItem = SaleItem(
        productId: current.productId,
        productName: current.productName,
        unit: current.unit,
        quantity: current.quantity,
        sellingPriceMinor: current.agreedUnitPriceMinor,
        costPriceMinor: current.costPriceMinor,
      );
      final totalRevenue = current.agreedTotalMinor;
      final totalCogs = saleItem.lineCogsMinor;

      final sale = SaleModel(
        id: saleId,
        shopId: current.shopId,
        receiptNumber: receiptNumber,
        items: [saleItem],
        subtotalMinor: totalRevenue,
        discountMinor: 0,
        totalAmountMinor: totalRevenue,
        totalCogsMinor: totalCogs,
        grossProfitMinor: totalRevenue - totalCogs,
        paymentMethod: paymentMethod,
        customerName: current.borrowerShopName,
        notes: 'Neighbor loan settled (${current.borrowerShopName})',
        soldBy: actorId,
        soldByName: actorName,
        status: SaleStatus.completed,
        createdAt: now,
        updatedAt: now,
      );

      tx.set(_salesRef(current.shopId).doc(saleId), sale.toFirestore());
      tx.update(loanRef, {
        'status': LoanStatus.paid.value,
        'paymentMethod': paymentMethod.value,
        'saleId': saleId,
        'settledAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });
    });
  }

  /// Marks a lent item as returned and restores its quantity back to inventory.
  Future<void> markAsReturned({
    required ItemLoan loan,
    required String actorId,
  }) async {
    final now = DateTimeUtils.nowUtc();
    final loanRef = _loansRef(loan.shopId).doc(loan.id);
    final productRef = _productsRef(loan.shopId).doc(loan.productId);
    final movementRef = _movementsRef(loan.shopId).doc();

    await _firestore.runTransaction((tx) async {
      final loanSnap = await tx.get(loanRef);
      if (!loanSnap.exists) {
        throw StateError('Loan record not found.');
      }
      final current =
          ItemLoanModel.fromFirestore(loanSnap, shopId: loan.shopId);
      if (!current.isLent) {
        throw StateError('Loan is already ${current.status.displayName}.');
      }

      final productSnap = await tx.get(productRef);
      if (productSnap.exists) {
        final prevQty =
            (productSnap.data()?['quantity'] as num?)?.toDouble() ?? 0;
        final newQty = prevQty + current.quantity;

        tx.update(productRef, {
          'quantity': newQty,
          'updatedAt': Timestamp.fromDate(now),
        });
        tx.set(
          movementRef,
          StockMovementModel(
            id: movementRef.id,
            shopId: current.shopId,
            productId: current.productId,
            productName: current.productName,
            type: StockMovementType.returnItem,
            quantityDelta: current.quantity,
            previousQuantity: prevQty,
            newQuantity: newQty,
            reason: 'Returned by ${current.borrowerShopName}',
            actorId: actorId,
            createdAt: now,
          ).toFirestore(),
        );
      }

      tx.update(loanRef, {
        'status': LoanStatus.returned.value,
        'settledAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });
    });
  }
}
