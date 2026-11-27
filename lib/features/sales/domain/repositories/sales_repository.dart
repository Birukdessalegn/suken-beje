import 'package:suken_beje/features/sales/domain/entities/sale.dart';

abstract interface class SalesRepository {
  Stream<List<Sale>> watchSales(String shopId);

  Future<Sale?> getSale(String shopId, String saleId);

  /// Atomically validates stock, creates the sale with cost-price snapshots,
  /// deducts product quantities, and writes `stock_movements` records.
  Future<Sale> checkout({
    required String shopId,
    required List<CartItem> cartItems,
    required int discountMinor,
    required PaymentMethod paymentMethod,
    required String soldBy,
    String? soldByName,
    String? customerName,
    String? notes,
  });

  /// Atomically marks a completed sale as refunded, restores product stock,
  /// and writes `return` stock movement records.
  Future<void> refundSale({
    required String shopId,
    required String saleId,
    required String actorId,
  });
}
