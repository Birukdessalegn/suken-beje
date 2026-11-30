import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/loans/data/datasources/firestore_loan_datasource.dart';
import 'package:suken_beje/features/loans/domain/entities/item_loan.dart';
import 'package:suken_beje/features/loans/domain/repositories/loan_repository.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';

class LoanRepositoryImpl implements LoanRepository {
  LoanRepositoryImpl(this._dataSource);

  final FirestoreLoanDataSource _dataSource;

  @override
  Stream<List<ItemLoan>> watchLoans(String shopId) =>
      _dataSource.watchLoans(shopId);

  @override
  Future<ItemLoan> lendItem({
    required String shopId,
    required Product product,
    required double quantity,
    required int agreedUnitPriceMinor,
    required String borrowerShopName,
    String? borrowerPhone,
    String? notes,
    required String lentBy,
    String? lentByName,
  }) {
    return _dataSource.lendItem(
      shopId: shopId,
      product: product,
      quantity: quantity,
      agreedUnitPriceMinor: agreedUnitPriceMinor,
      borrowerShopName: borrowerShopName,
      borrowerPhone: borrowerPhone,
      notes: notes,
      lentBy: lentBy,
      lentByName: lentByName,
    );
  }

  @override
  Future<void> markAsPaid({
    required ItemLoan loan,
    required PaymentMethod paymentMethod,
    required String actorId,
    String? actorName,
  }) {
    return _dataSource.markAsPaid(
      loan: loan,
      paymentMethod: paymentMethod,
      actorId: actorId,
      actorName: actorName,
    );
  }

  @override
  Future<void> markAsReturned({
    required ItemLoan loan,
    required String actorId,
  }) {
    return _dataSource.markAsReturned(loan: loan, actorId: actorId);
  }
}
