import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/features/loans/data/datasources/firestore_loan_datasource.dart';
import 'package:suken_beje/features/loans/data/repositories/loan_repository_impl.dart';
import 'package:suken_beje/features/loans/domain/entities/item_loan.dart';
import 'package:suken_beje/features/loans/domain/repositories/loan_repository.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';

final firestoreLoanDataSourceProvider =
    Provider<FirestoreLoanDataSource>((ref) {
  return FirestoreLoanDataSource();
});

final loanRepositoryProvider = Provider<LoanRepository>((ref) {
  return LoanRepositoryImpl(ref.watch(firestoreLoanDataSourceProvider));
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
