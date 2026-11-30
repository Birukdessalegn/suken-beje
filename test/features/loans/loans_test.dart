import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/theme/app_theme.dart';
import 'package:suken_beje/features/authentication/domain/repositories/auth_repository.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/loans/domain/entities/item_loan.dart';
import 'package:suken_beje/features/loans/domain/repositories/loan_repository.dart';
import 'package:suken_beje/features/loans/presentation/providers/loan_providers.dart';
import 'package:suken_beje/features/loans/presentation/screens/lent_items_screen.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/generated/app_localizations.dart';

class MockLoanRepository extends Mock implements LoanRepository {}

class _FakeAuthRepository extends Fake implements AuthRepository {
  _FakeAuthRepository(this.uid);
  final String uid;

  @override
  String? get currentUid => uid;
}

void main() {
  setUpAll(() {
    final now = DateTime.now().toUtc();
    registerFallbackValue(
      ItemLoan(
        id: 'fallback',
        shopId: 's1',
        productId: 'p1',
        productName: 'Coffee',
        unit: 'kg',
        quantity: 1,
        costPriceMinor: 10000,
        agreedUnitPriceMinor: 15000,
        agreedTotalMinor: 15000,
        borrowerShopName: 'Neighbor',
        status: LoanStatus.lent,
        lentBy: 'u1',
        lentAt: now,
        updatedAt: now,
      ),
    );
    registerFallbackValue(PaymentMethod.cash);
  });

  testWidgets('LentItemsScreen displays outstanding value and settles paid loan',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().toUtc();
    final mockRepo = MockLoanRepository();

    final loan = ItemLoan(
      id: 'loan-1',
      shopId: 's1',
      productId: 'p1',
      productName: 'Coffee',
      unit: 'kg',
      quantity: 2,
      costPriceMinor: 10000,
      agreedUnitPriceMinor: 15000,
      agreedTotalMinor: 30000,
      borrowerShopName: 'Abebe Neighbor Shop',
      status: LoanStatus.lent,
      lentBy: 'u1',
      lentAt: now,
      updatedAt: now,
    );

    when(() => mockRepo.markAsPaid(
          loan: any(named: 'loan'),
          paymentMethod: any(named: 'paymentMethod'),
          actorId: any(named: 'actorId'),
          actorName: any(named: 'actorName'),
        )).thenAnswer((_) async {});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          loanRepositoryProvider.overrideWithValue(mockRepo),
          shopLoansProvider.overrideWith((_) => Stream.value([loan])),
          currentUserProfileProvider.overrideWith((_) async => null),
          authRepositoryProvider.overrideWithValue(
            _FakeAuthRepository('u1'),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const LentItemsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Abebe Neighbor Shop'), findsOneWidget);
    expect(find.text('300 ETB'), findsWidgets);
    expect(find.text('Mark Paid'), findsOneWidget);
    expect(find.text('Returned'), findsWidgets);

    await tester.tap(find.text('Mark Paid'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();

    verify(() => mockRepo.markAsPaid(
          loan: loan,
          paymentMethod: PaymentMethod.cash,
          actorId: any(named: 'actorId'),
          actorName: any(named: 'actorName'),
        )).called(1);
  });
}
