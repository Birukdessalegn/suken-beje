import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/theme/app_theme.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';
import 'package:suken_beje/features/sales/presentation/screens/pos_screen.dart';
import 'package:suken_beje/features/sales/presentation/screens/sales_history_screen.dart';
import 'package:suken_beje/generated/app_localizations.dart';

void main() {
  final now = DateTime.now().toUtc();
  final testProduct = Product(
    id: 'p1',
    shopId: 's1',
    name: 'Ethiopian Coffee',
    categoryId: 'c1',
    categoryName: 'Beverages',
    costPriceMinor: 15000,
    sellingPriceMinor: 22000,
    quantity: 3,
    minStock: 1,
    unit: 'kg',
    createdAt: now,
    updatedAt: now,
  );

  group('Sales & Cart Unit Tests', () {
    test('SaleItem computes revenue, COGS, and gross profit accurately', () {
      const item = SaleItem(
        productId: 'p1',
        productName: 'Ethiopian Coffee',
        unit: 'kg',
        quantity: 2.5,
        sellingPriceMinor: 22000,
        costPriceMinor: 15000,
      );

      expect(item.lineRevenueMinor, 55000);
      expect(item.lineCogsMinor, 37500);
      expect(item.lineGrossProfitMinor, 17500);
    });

    test('CartNotifier enforces stock limits and discount clamping', () {
      final notifier = CartNotifier();
      expect(notifier.addProduct(testProduct), isTrue);
      expect(notifier.addProduct(testProduct), isTrue);
      expect(notifier.addProduct(testProduct), isTrue);
      // Stock is 3, adding a 4th must fail
      expect(notifier.addProduct(testProduct), isFalse);

      expect(notifier.state.subtotalMinor, 66000);
      notifier.setDiscountMinor(100000);
      expect(notifier.state.clampedDiscountMinor, 66000);
      expect(notifier.state.totalMinor, 0);

      notifier.setDiscountMinor(6000);
      expect(notifier.state.totalMinor, 60000);
    });
  });

  group('POS & Sales Widget Tests', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    Widget buildApp(Widget child, {List<Override> overrides = const []}) {
      return ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          ...overrides,
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: child,
        ),
      );
    }

    testWidgets('PosScreen adds product to cart and displays sticky cart bar',
        (tester) async {
      await tester.pumpWidget(
        buildApp(
          const PosScreen(),
          overrides: [
            shopProductsProvider.overrideWith(
              (ref) => Stream.value([testProduct]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ethiopian Coffee'), findsOneWidget);
      await tester.tap(find.text('Ethiopian Coffee'));
      await tester.pumpAndSettle();

      expect(find.text('1 items'), findsOneWidget);
      expect(find.text('Cart'), findsOneWidget);
    });

    testWidgets('SalesHistoryScreen hides profit from Sales Person role',
        (tester) async {
      final sale = Sale(
        id: 'sale-1',
        shopId: 's1',
        receiptNumber: 'SB-1001',
        items: const [
          SaleItem(
            productId: 'p1',
            productName: 'Ethiopian Coffee',
            unit: 'kg',
            quantity: 1,
            sellingPriceMinor: 22000,
            costPriceMinor: 15000,
          ),
        ],
        subtotalMinor: 22000,
        discountMinor: 0,
        totalAmountMinor: 22000,
        totalCogsMinor: 15000,
        grossProfitMinor: 7000,
        paymentMethod: PaymentMethod.telebirr,
        soldBy: 'u1',
        status: SaleStatus.completed,
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        buildApp(
          const SalesHistoryScreen(),
          overrides: [
            shopSalesProvider.overrideWith((ref) => Stream.value([sale])),
            visibleSalesProvider.overrideWithValue([sale]),
            canViewProfitProvider.overrideWithValue(false),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Receipt #SB-1001'), findsOneWidget);
      expect(find.text('220 ETB'), findsOneWidget);
      expect(find.textContaining('+70'), findsNothing);
    });
  });
}
