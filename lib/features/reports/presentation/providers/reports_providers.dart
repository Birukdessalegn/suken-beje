import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/features/expenses/presentation/providers/expense_providers.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/features/reports/domain/services/financial_calculator.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';

final reportPeriodProvider = StateProvider<ReportPeriod>(
  (ref) => ReportPeriod.thisMonth,
);

final customReportDateRangeProvider = StateProvider<DateTimeRange?>(
  (ref) => null,
);

final canViewInventoryReportsProvider = Provider<bool>((ref) {
  final membership = ref.watch(activeMembershipProvider).valueOrNull;
  if (membership == null) return false;
  return PermissionChecker.hasPermission(
    membership.role,
    AppPermission.viewInventoryReports,
  );
});

final financialReportProvider = Provider<FinancialReportSummary>((ref) {
  final period = ref.watch(reportPeriodProvider);
  final customRange = ref.watch(customReportDateRangeProvider);
  final sales = ref.watch(shopSalesProvider).valueOrNull ?? const [];
  final expenses = ref.watch(shopExpensesProvider).valueOrNull ?? const [];
  final products = ref.watch(shopProductsProvider).valueOrNull ?? const [];

  final range = FinancialCalculator.resolveDateRange(
    period,
    customRange: customRange,
  );

  return FinancialCalculator.calculate(
    sales: sales,
    expenses: expenses,
    products: products,
    addisDateRange: range,
  );
});
