import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/reports/domain/services/financial_calculator.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';

void main() {
  group('FinancialCalculator', () {
    test(
        'computes revenue, COGS, gross profit, expenses, and net profit in minor units',
        () {
      final nowUtc = DateTime.utc(2026, 11, 28, 10);
      final range = DateTimeRange(
        start: DateTime(2026, 11, 1),
        end: DateTime(2026, 11, 30),
      );

      final sales = [
        Sale(
          id: 's1',
          shopId: 'shop1',
          receiptNumber: 'SB-100',
          items: const [
            SaleItem(
              productId: 'p1',
              productName: 'Perfume',
              unit: 'pcs',
              quantity: 2,
              sellingPriceMinor: 50000, // 500 ETB
              costPriceMinor: 30000, // 300 ETB
            ),
          ],
          subtotalMinor: 100000,
          discountMinor: 10000, // 100 ETB discount
          totalAmountMinor: 90000, // 900 ETB
          totalCogsMinor: 60000, // 600 ETB
          grossProfitMinor: 30000, // 300 ETB
          paymentMethod: PaymentMethod.cash,
          soldBy: 'u1',
          status: SaleStatus.completed,
          createdAt: nowUtc,
          updatedAt: nowUtc,
        ),
      ];

      final expenses = [
        Expense(
          id: 'e1',
          shopId: 'shop1',
          title: 'Electricity',
          category: 'Utilities',
          amountMinor: 12000, // 120 ETB
          incurredAt: nowUtc,
          recordedBy: 'u1',
          createdAt: nowUtc,
          updatedAt: nowUtc,
        ),
      ];

      final products = [
        Product(
          id: 'p1',
          shopId: 'shop1',
          name: 'Perfume',
          categoryId: 'c1',
          categoryName: 'Cosmetics',
          costPriceMinor: 30000,
          sellingPriceMinor: 50000,
          quantity: 10,
          minStock: 3,
          unit: 'pcs',
          createdAt: nowUtc,
          updatedAt: nowUtc,
        ),
        Product(
          id: 'p2',
          shopId: 'shop1',
          name: 'Slow Cream',
          categoryId: 'c1',
          categoryName: 'Cosmetics',
          costPriceMinor: 10000,
          sellingPriceMinor: 20000,
          quantity: 2,
          minStock: 5,
          unit: 'pcs',
          createdAt: nowUtc,
          updatedAt: nowUtc,
        ),
      ];

      final report = FinancialCalculator.calculate(
        sales: sales,
        expenses: expenses,
        products: products,
        addisDateRange: range,
      );

      expect(report.totalRevenueMinor, 90000);
      expect(report.totalCogsMinor, 60000);
      expect(report.grossProfitMinor, 30000);
      expect(report.totalExpensesMinor, 12000);
      expect(report.netProfitMinor, 18000);
      expect(report.transactionCount, 1);
      expect(report.lowStockProducts.length, 1);
      expect(report.slowMovingProducts.length, 1);
      expect(report.stockCostValuationMinor, 320000);
      expect(report.stockSellingValuationMinor, 540000);
    });
  });
}
