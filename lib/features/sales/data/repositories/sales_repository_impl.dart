import 'package:suken_beje/features/sales/data/datasources/firestore_sales_datasource.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/features/sales/domain/repositories/sales_repository.dart';

class SalesRepositoryImpl implements SalesRepository {
  SalesRepositoryImpl(this._dataSource);

  final FirestoreSalesDataSource _dataSource;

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
  }) {
    return _dataSource.checkout(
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
