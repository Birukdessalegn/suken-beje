import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/loans/domain/entities/item_loan.dart';
import 'package:suken_beje/features/loans/domain/repositories/loan_repository.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';

class ApiLoanRepository implements LoanRepository {
  ApiLoanRepository(this._api);

  final ApiClient _api;

  @override
  Stream<List<ItemLoan>> watchLoans(String shopId) {
    return _api.watchTopic('loans_$shopId', () async {
      if (_api.token == null) return const <ItemLoan>[];
      final list = await _api.get('/shops/$shopId/loans') as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map((json) => _fromJson(json, shopId))
          .toList();
    });
  }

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
  }) async {
    final data = await _api.post(
      '/shops/$shopId/loans',
      body: {
        'productId': product.id,
        'quantity': quantity,
        'agreedUnitPriceMinor': agreedUnitPriceMinor,
        'borrowerShopName': borrowerShopName.trim(),
        'borrowerPhone': borrowerPhone?.trim(),
        'notes': notes?.trim(),
        'lentByName': lentByName,
      },
    ) as Map<String, dynamic>;
    _api.notifyChanged('loans_$shopId');
    _api.notifyChanged('products_$shopId');
    _api.notifyChanged('movements_$shopId');
    return _fromJson(data, shopId);
  }

  @override
  Future<void> markAsPaid({
    required ItemLoan loan,
    required PaymentMethod paymentMethod,
    required String actorId,
    String? actorName,
  }) async {
    await _api.post(
      '/shops/${loan.shopId}/loans/${loan.id}/mark-paid',
      body: {
        'paymentMethod': paymentMethod.value,
        'actorName': actorName,
      },
    );
    _api.notifyChanged('loans_${loan.shopId}');
    _api.notifyChanged('sales_${loan.shopId}');
  }

  @override
  Future<void> markAsReturned({
    required ItemLoan loan,
    required String actorId,
  }) async {
    await _api.post('/shops/${loan.shopId}/loans/${loan.id}/mark-returned');
    _api.notifyChanged('loans_${loan.shopId}');
    _api.notifyChanged('products_${loan.shopId}');
    _api.notifyChanged('movements_${loan.shopId}');
  }

  ItemLoan _fromJson(Map<String, dynamic> json, String shopId) {
    final lentAt =
        DateTime.tryParse(json['lent_at'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    final updatedAt =
        DateTime.tryParse(json['updated_at'] as String? ?? '')?.toUtc() ??
            lentAt;
    final settledAt = json['settled_at'] != null
        ? DateTime.tryParse(json['settled_at'].toString())?.toUtc()
        : null;

    return ItemLoan(
      id: json['id'] as String,
      shopId: shopId,
      productId: (json['product_id'] as String?) ?? '',
      productName: (json['product_name'] as String?) ?? '',
      unit: (json['unit'] as String?) ?? 'pcs',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      costPriceMinor:
          int.tryParse(json['cost_price_minor']?.toString() ?? '') ?? 0,
      agreedUnitPriceMinor:
          int.tryParse(json['agreed_unit_price_minor']?.toString() ?? '') ?? 0,
      agreedTotalMinor:
          int.tryParse(json['agreed_total_minor']?.toString() ?? '') ?? 0,
      borrowerShopName: (json['borrower_shop_name'] as String?) ?? '',
      borrowerPhone: json['borrower_phone'] as String?,
      notes: json['notes'] as String?,
      status: LoanStatus.fromString((json['status'] as String?) ?? 'lent'),
      lentBy: (json['lent_by'] as String?) ?? '',
      lentByName: json['lent_by_name'] as String?,
      paymentMethod: json['payment_method'] as String?,
      saleId: json['sale_id'] as String?,
      lentAt: lentAt,
      settledAt: settledAt,
      updatedAt: updatedAt,
    );
  }
}
