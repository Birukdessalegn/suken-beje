import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/features/loans/data/repositories/api_loan_repository.dart';
import 'package:suken_beje/features/loans/domain/entities/item_loan.dart';
import 'package:suken_beje/features/loans/domain/repositories/loan_repository.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';

final loanRepositoryProvider = Provider<LoanRepository>((ref) {
  return ApiLoanRepository(ref.watch(apiClientProvider));
});

final shopLoansProvider = StreamProvider<List<ItemLoan>>((ref) {
  final shop = ref.watch(activeShopProvider);
  if (shop == null) return Stream.value(const []);
  return ref.watch(loanRepositoryProvider).watchLoans(shop.id);
});

final outstandingLoansTotalMinorProvider = Provider<int>((ref) {
  final loans = ref.watch(shopLoansProvider).valueOrNull ?? const [];
  return loans
      .where((l) => l.isLent)
      .fold<int>(0, (sum, l) => sum + l.agreedTotalMinor);
});
