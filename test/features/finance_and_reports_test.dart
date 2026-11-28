import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/theme/app_theme.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/expenses/presentation/providers/expense_providers.dart';
import 'package:suken_beje/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/features/reports/domain/entities/financial_report.dart';
import 'package:suken_beje/features/reports/presentation/providers/reports_providers.dart';
import 'package:suken_beje/features/reports/presentation/screens/reports_screen.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';

void main() {
  final now = DateTime.now().toUtc();
  final products = [
    Product(
      id: 'p1',
      shopId: 's1',
      name: 'Coffee',
      categoryId: 'c1',
      categoryName: 'Drinks',
      costPriceMinor: 10000,
      sellingPriceMinor: 15000,
      quantity: 10,
      minStock: 3,
      unit: 'kg',
      createdAt: now,
      updatedAt: now,
    ),
    Product(
      id: 'p2',
      shopId: 's1',
      name: 'Slow Tea',
      categoryId: 'c1',
      categoryName: 'Drinks',
      costPriceMinor: 5000,
      sellingPriceMinor: 8000,
      quantity: 2,
      minStock: 5,
      unit: 'pack',
      createdAt: now,
      updatedAt: now,
    ),
  ];

  final sales = [
    Sale(
      id: 'sale1',
      shopId: 's1',
      receiptNumber: 'SB-100',
      items: const [
        SaleItem(
          productId: 'p1',
          productName: 'Coffee',
          unit: 'kg',
          quantity: 2,
          sellingPriceMinor: 15000,
          costPriceMinor: 10000,
        ),
      ],
      subtotalMinor: 30000,
      discountMinor: 0,
      totalAmountMinor: 30000,
      totalCogsMinor: 20000,
      grossProfitMinor: 10000,
      paymentMethod: PaymentMethod.cash,
      soldBy: 'u1',
      status: SaleStatus.completed,
      createdAt: now,
      updatedAt: now,
    ),
    Sale(
      id: 'sale2',
      shopId: 's1',
      receiptNumber: 'SB-101',
      items: const [
        SaleItem(
          productId: 'p1',
          productName: 'Coffee',
          unit: 'kg',
          quantity: 1,
          sellingPriceMinor: 15000,
          costPriceMinor: 10000,
        ),
      ],
      subtotalMinor: 15000,
      discountMinor: 0,
      totalAmountMinor: 15000,
      totalCogsMinor: 10000,
      grossProfitMinor: 5000,
      paymentMethod: PaymentMethod.cash,
      soldBy: 'u1',
      status: SaleStatus.refunded,
      createdAt: now,
      updatedAt: now,
    ),
  ];

  final expenses = [
    Expense(
      id: 'e1',
      shopId: 's1',
      title: 'Shop Rent',
      category: 'Rent',
      amountMinor: 4000,
      incurredAt: now,
      recordedBy: 'u1',
      createdAt: now,
      updatedAt: now,
    ),
  ];

  group('FinancialCalculator Unit Tests', () {
    test('computes revenue, COGS, gross profit, net profit, and stock valuation',
        () {
      final report = FinancialCalculator.buildReport(
        sales: sales,
        expenses: expenses,
        products: products,
        startUtc: now.subtract(const Duration(days: 1)),
        endUtc: now.add(const Duration(days: 1)),
      );

      // Refunded sale (sale2) must be excluded
      expect(report.totalTransactions, 1);
      expect(report.totalRevenueMinor, 30000);
      expect(report.totalCogsMinor, 20000);
      expect(report.grossProfitMinor, 10000);
      expect(report.totalExpensesMinor, 4000);
      expect(report.netProfitMinor, 6000);

      expect(report.fastMovingProducts.first.productName, 'Coffee');
      expect(report.slowMovingProducts.map((p) => p.id), ['p2']);
      expect(report.lowStockProducts.map((p) => p.id), ['p2']);
      expect(report.stockValuationCostMinor, 110000);
      expect(report.stockValuationSellingMinor, 166000);
    });
  });

  group('Expenses & Reports Widget Tests', () {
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

    testWidgets('ReportsScreen hides financial reports from Sales Person',
        (tester) async {
      await tester.pumpWidget(
        buildApp(
          const ReportsScreen(),
          overrides: [
            canViewProfitProvider.overrideWithValue(false),
            canViewInventoryReportsProvider.overrideWithValue(false),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Reports Restricted'),
        findsOneWidget,
      );
    });

    testWidgets('ReportsScreen renders financial metrics for Owner',
        (tester) async {
      await tester.pumpWidget(
        buildApp(
          const ReportsScreen(),
          overrides: [
            canViewProfitProvider.overrideWithValue(true),
            shopSalesProvider.overrideWith((ref) => Stream.value(sales)),
            shopExpensesProvider.overrideWith((ref) => Stream.value(expenses)),
            shopProductsProvider.overrideWith((ref) => Stream.value(products)),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('300 ETB'), findsWidgets);
      expect(find.text('100 ETB'), findsOneWidget);
      expect(find.text('40 ETB'), findsOneWidget);
      expect(find.text('60 ETB'), findsOneWidget);
    });

    testWidgets('ExpensesScreen displays total expenses and expense items',
        (tester) async {
      await tester.pumpWidget(
        buildApp(
          const ExpensesScreen(),
          overrides: [
            canManageExpensesProvider.overrideWithValue(true),
            shopExpensesProvider.overrideWith((ref) => Stream.value(expenses)),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Shop Rent'), findsOneWidget);
      expect(find.text('40 ETB'), findsWidgets);
    });
  });
}
