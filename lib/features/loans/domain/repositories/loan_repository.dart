import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/loans/domain/entities/item_loan.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';

abstract class LoanRepository {
  Stream<List<ItemLoan>> watchLoans(String shopId);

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
  });

  Future<void> markAsPaid({
    required ItemLoan loan,
    required PaymentMethod paymentMethod,
    required String actorId,
    String? actorName,
  });

  Future<void> markAsReturned({
    required ItemLoan loan,
    required String actorId,
  });
}
