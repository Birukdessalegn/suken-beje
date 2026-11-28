import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';

enum ReportPeriod {
  thisWeek('This Week'),
  thisMonth('This Month'),
  thisYear('This Year'),
  custom('Custom');

  const ReportPeriod(this.label);
  final String label;
}

class ProductPerformanceItem extends Equatable {
  const ProductPerformanceItem({
    required this.productId,
    required this.name,
    required this.unitsSold,
    required this.revenueMinor,
    required this.profitMinor,
  });

  final String productId;
  final String name;
  final double unitsSold;
  final int revenueMinor;
  final int profitMinor;

  @override
  List<Object?> get props =>
      [productId, name, unitsSold, revenueMinor, profitMinor];
}

class FinancialReportSummary extends Equatable {
  const FinancialReportSummary({
    required this.totalRevenueMinor,
    required this.totalCogsMinor,
    required this.grossProfitMinor,
    required this.totalExpensesMinor,
    required this.netProfitMinor,
    required this.transactionCount,
    required this.expensesByCategoryMinor,
    required this.bestSellingProducts,
    required this.fastMovingProducts,
    required this.slowMovingProducts,
    required this.lowStockProducts,
    required this.stockCostValuationMinor,
    required this.stockSellingValuationMinor,
  });

  final int totalRevenueMinor;
  final int totalCogsMinor;
  final int grossProfitMinor;
  final int totalExpensesMinor;
  final int netProfitMinor;
  final int transactionCount;
  final Map<String, int> expensesByCategoryMinor;
  final List<ProductPerformanceItem> bestSellingProducts;
  final List<ProductPerformanceItem> fastMovingProducts;
  final List<Product> slowMovingProducts;
  final List<Product> lowStockProducts;
  final int stockCostValuationMinor;
  final int stockSellingValuationMinor;

  @override
  List<Object?> get props => [
        totalRevenueMinor,
        totalCogsMinor,
        grossProfitMinor,
        totalExpensesMinor,
        netProfitMinor,
        transactionCount,
        expensesByCategoryMinor,
        bestSellingProducts,
        fastMovingProducts,
        slowMovingProducts,
        lowStockProducts,
        stockCostValuationMinor,
        stockSellingValuationMinor,
      ];
}

/// Pure Dart calculator for authoritative shop financial & inventory reports.
///
/// Uses integer minor units (`100 cents = 1 ETB`) and sale-time cost-price snapshots.
abstract final class FinancialCalculator {
  static DateTimeRange resolveDateRange(
    ReportPeriod period, {
    DateTimeRange? customRange,
    DateTime? referenceUtc,
  }) {
    final nowAddis = DateTimeUtils.toAddisAbaba(
      referenceUtc ?? DateTimeUtils.nowUtc(),
    );
    final todayEnd = DateTime(nowAddis.year, nowAddis.month, nowAddis.day + 1);

    switch (period) {
      case ReportPeriod.thisWeek:
        final startOfWeek = DateTime(
          nowAddis.year,
          nowAddis.month,
          nowAddis.day - (nowAddis.weekday - 1),
        );
        return DateTimeRange(start: startOfWeek, end: todayEnd);
      case ReportPeriod.thisMonth:
        final startOfMonth = DateTime(nowAddis.year, nowAddis.month, 1);
        return DateTimeRange(start: startOfMonth, end: todayEnd);
      case ReportPeriod.thisYear:
        final startOfYear = DateTime(nowAddis.year, 1, 1);
        return DateTimeRange(start: startOfYear, end: todayEnd);
      case ReportPeriod.custom:
        if (customRange != null) {
          return DateTimeRange(
            start: DateTime(
              customRange.start.year,
              customRange.start.month,
              customRange.start.day,
            ),
            end: DateTime(
              customRange.end.year,
              customRange.end.month,
              customRange.end.day + 1,
            ),
          );
        }
        return DateTimeRange(
          start: DateTime(nowAddis.year, nowAddis.month, 1),
          end: todayEnd,
        );
    }
  }

  static FinancialReportSummary calculate({
    required List<Sale> sales,
    required List<Expense> expenses,
    required List<Product> products,
    required DateTimeRange addisDateRange,
  }) {
    final filteredSales = sales.where((s) {
      if (s.isRefunded) return false;
      final local = DateTimeUtils.toAddisAbaba(s.createdAt);
      return !local.isBefore(addisDateRange.start) &&
          local.isBefore(addisDateRange.end);
    }).toList();

    final filteredExpenses = expenses.where((e) {
      final local = DateTimeUtils.toAddisAbaba(e.incurredAt);
      return !local.isBefore(addisDateRange.start) &&
          local.isBefore(addisDateRange.end);
    }).toList();

    int totalRevenueMinor = 0;
    int totalCogsMinor = 0;
    final Map<String, ProductPerformanceItem> perfMap = {};

    for (final sale in filteredSales) {
      totalRevenueMinor += sale.totalAmountMinor;
      totalCogsMinor += sale.totalCogsMinor;

      for (final item in sale.items) {
        final prev = perfMap[item.productId];
        perfMap[item.productId] = ProductPerformanceItem(
          productId: item.productId,
          name: item.productName,
          unitsSold: (prev?.unitsSold ?? 0) + item.quantity,
          revenueMinor: (prev?.revenueMinor ?? 0) + item.lineRevenueMinor,
          profitMinor: (prev?.profitMinor ?? 0) +
              (item.lineRevenueMinor - item.lineCogsMinor),
        );
      }
    }

    final grossProfitMinor = totalRevenueMinor - totalCogsMinor;

    int totalExpensesMinor = 0;
    final Map<String, int> expensesByCategory = {};
    for (final exp in filteredExpenses) {
      totalExpensesMinor += exp.amountMinor;
      expensesByCategory[exp.category] =
          (expensesByCategory[exp.category] ?? 0) + exp.amountMinor;
    }

    final netProfitMinor = grossProfitMinor - totalExpensesMinor;

    final bestSelling = perfMap.values.toList()
      ..sort((a, b) => b.revenueMinor.compareTo(a.revenueMinor));

    final fastMoving = perfMap.values.toList()
      ..sort((a, b) => b.unitsSold.compareTo(a.unitsSold));

    final soldIds = perfMap.keys.toSet();
    final slowMoving = products
        .where((p) => !soldIds.contains(p.id) && p.quantity > 0)
        .toList();

    final lowStock = products.where((p) => p.isLowStock).toList();

    int stockCostValuationMinor = 0;
    int stockSellingValuationMinor = 0;
    for (final p in products) {
      stockCostValuationMinor += p.totalCostValueMinor;
      stockSellingValuationMinor += p.totalSellingValueMinor;
    }

    return FinancialReportSummary(
      totalRevenueMinor: totalRevenueMinor,
      totalCogsMinor: totalCogsMinor,
      grossProfitMinor: grossProfitMinor,
      totalExpensesMinor: totalExpensesMinor,
      netProfitMinor: netProfitMinor,
      transactionCount: filteredSales.length,
      expensesByCategoryMinor: expensesByCategory,
      bestSellingProducts: bestSelling.take(10).toList(),
      fastMovingProducts: fastMoving.take(10).toList(),
      slowMovingProducts: slowMoving.take(10).toList(),
      lowStockProducts: lowStock,
      stockCostValuationMinor: stockCostValuationMinor,
      stockSellingValuationMinor: stockSellingValuationMinor,
    );
  }
}
