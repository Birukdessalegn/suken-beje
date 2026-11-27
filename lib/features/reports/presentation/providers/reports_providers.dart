import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/features/expenses/presentation/providers/expense_providers.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/features/reports/domain/entities/financial_report.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';

final reportPeriodProvider = StateProvider<ReportPeriod>(
  (ref) => ReportPeriod.thisMonth,
);

final customReportDateRangeProvider = StateProvider<DateTimeRange?>((ref) => null);

final financialReportProvider = Provider<FinancialReport>((ref) {
  final period = ref.watch(reportPeriodProvider);
  final customRange = ref.watch(customReportDateRangeProvider);
  final sales = ref.watch(shopSalesProvider).valueOrNull ?? const [];
  final expenses = ref.watch(shopExpensesProvider).valueOrNull ?? const [];
  final products = ref.watch(shopProductsProvider).valueOrNull ?? const [];

  final range = FinancialCalculator.resolveRange(
    period,
    customStart: customRange?.start,
    customEnd: customRange?.end,
  );

  return FinancialCalculator.buildReport(
    sales: sales,
    expenses: expenses,
    products: products,
    startUtc: range.startUtc,
    endUtc: range.endUtc,
  );
});
