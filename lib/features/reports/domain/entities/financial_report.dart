import 'package:equatable/equatable.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';

enum ReportPeriod {
  thisWeek,
  thisMonth,
  thisYear,
  custom,
}

class ProductPerformance extends Equatable {
  const ProductPerformance({
    required this.productId,
    required this.productName,
    required this.quantitySold,
    required this.revenueMinor,
    required this.grossProfitMinor,
  });

  final String productId;
  final String productName;
  final double quantitySold;
  final int revenueMinor;
  final int grossProfitMinor;

  @override
  List<Object?> get props => [
        productId,
        productName,
        quantitySold,
        revenueMinor,
        grossProfitMinor,
      ];
}

class FinancialReport extends Equatable {
  const FinancialReport({
    required this.totalRevenueMinor,
    required this.totalCogsMinor,
    required this.grossProfitMinor,
    required this.totalExpensesMinor,
    required this.netProfitMinor,
    required this.totalTransactions,
    required this.stockValuationCostMinor,
    required this.stockValuationSellingMinor,
    required this.bestSellingProducts,
    required this.fastMovingProducts,
    required this.slowMovingProducts,
    required this.lowStockProducts,
  });

  final int totalRevenueMinor;
  final int totalCogsMinor;
  final int grossProfitMinor;
  final int totalExpensesMinor;
  final int netProfitMinor;
  final int totalTransactions;
  final int stockValuationCostMinor;
  final int stockValuationSellingMinor;
  final List<ProductPerformance> bestSellingProducts;
  final List<ProductPerformance> fastMovingProducts;
  final List<Product> slowMovingProducts;
  final List<Product> lowStockProducts;

  @override
  List<Object?> get props => [
        totalRevenueMinor,
        totalCogsMinor,
        grossProfitMinor,
        totalExpensesMinor,
        netProfitMinor,
        totalTransactions,
        stockValuationCostMinor,
        stockValuationSellingMinor,
        bestSellingProducts,
        fastMovingProducts,
        slowMovingProducts,
        lowStockProducts,
      ];
}

/// Pure financial aggregation engine using integer minor units and cost-price snapshots.
abstract final class FinancialCalculator {
  static ({DateTime startUtc, DateTime endUtc}) resolveRange(
    ReportPeriod period, {
    DateTime? customStart,
    DateTime? customEnd,
    DateTime? nowUtcOverride,
  }) {
    final nowAddis =
        DateTimeUtils.toAddisAbaba(nowUtcOverride ?? DateTimeUtils.nowUtc());
    late DateTime localStart;
    late DateTime localEnd;

    switch (period) {
      case ReportPeriod.thisWeek:
        localStart = DateTime(
          nowAddis.year,
          nowAddis.month,
          nowAddis.day - (nowAddis.weekday - 1),
        );
        localEnd = localStart.add(const Duration(days: 7));
      case ReportPeriod.thisMonth:
        localStart = DateTime(nowAddis.year, nowAddis.month, 1);
        localEnd = DateTime(nowAddis.year, nowAddis.month + 1, 1);
      case ReportPeriod.thisYear:
        localStart = DateTime(nowAddis.year, 1, 1);
        localEnd = DateTime(nowAddis.year + 1, 1, 1);
      case ReportPeriod.custom:
        final s = customStart ?? nowAddis;
        final e = customEnd ?? nowAddis;
        localStart = DateTime(s.year, s.month, s.day);
        localEnd =
            DateTime(e.year, e.month, e.day).add(const Duration(days: 1));
    }

    return (startUtc: localStart.toUtc(), endUtc: localEnd.toUtc());
  }

  static FinancialReport buildReport({
    required List<Sale> sales,
    required List<Expense> expenses,
    required List<Product> products,
    required DateTime startUtc,
    required DateTime endUtc,
  }) {
    final completedSales = sales.where((s) {
      if (s.isRefunded || s.status == SaleStatus.voided) return false;
      final t = s.createdAt.toUtc();
      return !t.isBefore(startUtc) && t.isBefore(endUtc);
    }).toList();

    final periodExpenses = expenses.where((e) {
      final t = e.incurredAt.toUtc();
      return !t.isBefore(startUtc) && t.isBefore(endUtc);
    }).toList();

    final totalRevenueMinor = completedSales.fold<int>(
      0,
      (sum, s) => sum + s.totalAmountMinor,
    );
    final totalCogsMinor = completedSales.fold<int>(
      0,
      (sum, s) => sum + s.totalCogsMinor,
    );
    final grossProfitMinor = totalRevenueMinor - totalCogsMinor;
    final totalExpensesMinor = periodExpenses.fold<int>(
      0,
      (sum, e) => sum + e.amountMinor,
    );
    final netProfitMinor = grossProfitMinor - totalExpensesMinor;

    // Product performance aggregation
    final Map<String, ProductPerformance> perfMap = {};
    for (final sale in completedSales) {
      for (final item in sale.items) {
        final prev = perfMap[item.productId];
        perfMap[item.productId] = ProductPerformance(
          productId: item.productId,
          productName: item.productName,
          quantitySold: (prev?.quantitySold ?? 0) + item.quantity,
          revenueMinor: (prev?.revenueMinor ?? 0) + item.lineRevenueMinor,
          grossProfitMinor:
              (prev?.grossProfitMinor ?? 0) + item.lineGrossProfitMinor,
        );
      }
    }

    final bestSelling = perfMap.values.toList()
      ..sort((a, b) => b.revenueMinor.compareTo(a.revenueMinor));
    final fastMoving = perfMap.values.toList()
      ..sort((a, b) => b.quantitySold.compareTo(a.quantitySold));

    final soldIds = perfMap.keys.toSet();
    final slowMoving = products
        .where((p) => !soldIds.contains(p.id) && p.quantity > 0)
        .toList();
    final lowStock = products.where((p) => p.isLowStock).toList();

    final stockCostMinor = products.fold<int>(
      0,
      (sum, p) => sum + p.totalCostValueMinor,
    );
    final stockSellingMinor = products.fold<int>(
      0,
      (sum, p) => sum + p.totalSellingValueMinor,
    );

    return FinancialReport(
      totalRevenueMinor: totalRevenueMinor,
      totalCogsMinor: totalCogsMinor,
      grossProfitMinor: grossProfitMinor,
      totalExpensesMinor: totalExpensesMinor,
      netProfitMinor: netProfitMinor,
      totalTransactions: completedSales.length,
      stockValuationCostMinor: stockCostMinor,
      stockValuationSellingMinor: stockSellingMinor,
      bestSellingProducts: bestSelling.take(5).toList(),
      fastMovingProducts: fastMoving.take(5).toList(),
      slowMovingProducts: slowMoving.take(5).toList(),
      lowStockProducts: lowStock,
    );
  }
}
