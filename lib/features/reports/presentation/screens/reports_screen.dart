import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/features/dashboard/presentation/widgets/metric_card.dart';
import 'package:suken_beje/features/reports/domain/entities/financial_report.dart';
import 'package:suken_beje/features/reports/presentation/providers/reports_providers.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';
import 'package:suken_beje/shared/widgets/state_widgets.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canViewProfit = ref.watch(canViewProfitProvider);

    if (!canViewProfit) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.reportsTitle)),
        body: EmptyStateWidget(
          title: l10n.reportsTitle,
          subtitle: l10n.accessDeniedReports,
          icon: Icons.lock_outline_rounded,
        ),
      );
    }

    final period = ref.watch(reportPeriodProvider);
    final report = ref.watch(financialReportProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportsTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ResponsiveContainer(
          maxWidth: 960,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Time Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _PeriodChip(
                      label: l10n.thisWeek,
                      selected: period == ReportPeriod.thisWeek,
                      onTap: () => ref.read(reportPeriodProvider.notifier).state =
                          ReportPeriod.thisWeek,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _PeriodChip(
                      label: l10n.thisMonth,
                      selected: period == ReportPeriod.thisMonth,
                      onTap: () => ref.read(reportPeriodProvider.notifier).state =
                          ReportPeriod.thisMonth,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _PeriodChip(
                      label: l10n.thisYear,
                      selected: period == ReportPeriod.thisYear,
                      onTap: () => ref.read(reportPeriodProvider.notifier).state =
                          ReportPeriod.thisYear,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _PeriodChip(
                      label: l10n.customRange,
                      selected: period == ReportPeriod.custom,
                      onTap: () async {
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now().add(const Duration(days: 1)),
                        );
                        if (picked != null) {
                          ref
                              .read(customReportDateRangeProvider.notifier)
                              .state = picked;
                          ref.read(reportPeriodProvider.notifier).state =
                              ReportPeriod.custom;
                        }
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Financial Summary Cards (distinguishing Gross Profit vs Net Profit)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: MetricCard(
                        title: l10n.totalRevenue,
                        value: CurrencyFormatter.formatEtb(
                          report.totalRevenueMinor,
                          currencyLabel: l10n.currencyEtb,
                        ),
                        icon: Icons.payments_outlined,
                        backgroundColor: const Color(0xFFF3EEFF),
                        iconCircleColor: AppColors.primaryPurple,
                        sparklineColor: const Color(0xFFB5A1EB),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: MetricCard(
                        title: l10n.grossProfitLabel,
                        value: CurrencyFormatter.formatEtb(
                          report.grossProfitMinor,
                          currencyLabel: l10n.currencyEtb,
                        ),
                        icon: Icons.show_chart_rounded,
                        backgroundColor: const Color(0xFFEBF9F1),
                        iconCircleColor: AppColors.positiveGreen,
                        sparklineColor: const Color(0xFF9ADBB9),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: MetricCard(
                        title: l10n.totalExpenses,
                        value: CurrencyFormatter.formatEtb(
                          report.totalExpensesMinor,
                          currencyLabel: l10n.currencyEtb,
                        ),
                        icon: Icons.money_off_rounded,
                        backgroundColor: AppColors.criticalRedBg,
                        iconCircleColor: AppColors.criticalRed,
                        sparklineColor: const Color(0xFFEFA5A5),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: MetricCard(
                        title: l10n.netProfit,
                        value: CurrencyFormatter.formatEtb(
                          report.netProfitMinor,
                          currencyLabel: l10n.currencyEtb,
                        ),
                        icon: Icons.account_balance_wallet_outlined,
                        backgroundColor: report.netProfitMinor >= 0
                            ? const Color(0xFFFDF6E3)
                            : AppColors.criticalRedBg,
                        iconCircleColor: report.netProfitMinor >= 0
                            ? AppColors.champagneGold
                            : AppColors.criticalRed,
                        iconColor: report.netProfitMinor >= 0
                            ? AppColors.textDarkNavy
                            : Colors.white,
                        sparklineColor: report.netProfitMinor >= 0
                            ? const Color(0xFFE7CA86)
                            : const Color(0xFFEFA5A5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: MetricCard(
                        title: l10n.cogsLabel,
                        value: CurrencyFormatter.formatEtb(
                          report.totalCogsMinor,
                          currencyLabel: l10n.currencyEtb,
                        ),
                        icon: Icons.shopping_cart_outlined,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: MetricCard(
                        title: l10n.totalTransactions,
                        value: report.totalTransactions.toString(),
                        icon: Icons.receipt_long_outlined,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Revenue vs COGS vs Expenses Bar Chart
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Financial Breakdown (${l10n.currencyEtb})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      height: 190,
                      child: BarChart(
                        BarChartData(
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(drawVerticalLine: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (val, _) {
                                  const labels = [
                                    'Revenue',
                                    'COGS',
                                    'Expenses',
                                    'Net',
                                  ];
                                  final i = val.toInt();
                                  if (i < 0 || i >= labels.length) {
                                    return const SizedBox.shrink();
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      labels[i],
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: [
                            _bar(
                              0,
                              CurrencyFormatter.toMajorUnits(
                                report.totalRevenueMinor,
                              ),
                              AppColors.primaryPurple,
                            ),
                            _bar(
                              1,
                              CurrencyFormatter.toMajorUnits(
                                report.totalCogsMinor,
                              ),
                              AppColors.champagneGold,
                            ),
                            _bar(
                              2,
                              CurrencyFormatter.toMajorUnits(
                                report.totalExpensesMinor,
                              ),
                              AppColors.criticalRed,
                            ),
                            _bar(
                              3,
                              CurrencyFormatter.toMajorUnits(
                                report.netProfitMinor < 0
                                    ? 0
                                    : report.netProfitMinor,
                              ),
                              AppColors.positiveGreen,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Stock Valuation
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.stockValuation,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Retail Value', style: Theme.of(context).textTheme.bodyMedium),
                        Text(
                          CurrencyFormatter.formatEtb(
                            report.stockValuationSellingMinor,
                            currencyLabel: l10n.currencyEtb,
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Cost Value', style: Theme.of(context).textTheme.bodyMedium),
                        Text(
                          CurrencyFormatter.formatEtb(
                            report.stockValuationCostMinor,
                            currencyLabel: l10n.currencyEtb,
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
              SectionHeader(title: l10n.fastMovingProducts),
              const SizedBox(height: AppSpacing.sm),
              _PerformanceList(
                items: report.fastMovingProducts
                    .map(
                      (p) => (
                        p.productName,
                        '${p.quantitySold % 1 == 0 ? p.quantitySold.toInt() : p.quantitySold.toStringAsFixed(1)} sold',
                        CurrencyFormatter.formatEtb(
                          p.revenueMinor,
                          currencyLabel: l10n.currencyEtb,
                        ),
                      ),
                    )
                    .toList(),
                emptyLabel: l10n.noSalesYet,
              ),

              const SizedBox(height: AppSpacing.xl),
              SectionHeader(title: l10n.slowMovingProducts),
              const SizedBox(height: AppSpacing.sm),
              _PerformanceList(
                items: report.slowMovingProducts
                    .map(
                      (p) => (
                        p.name,
                        '${p.quantity} ${p.unit} in stock',
                        CurrencyFormatter.formatEtb(
                          p.sellingPriceMinor,
                          currencyLabel: l10n.currencyEtb,
                        ),
                      ),
                    )
                    .toList(),
                emptyLabel: l10n.noProductsTitle,
              ),
            ],
          ),
        ),
      ),
    );
  }

  BarChartGroupData _bar(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 24,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ],
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      label: Text(label),
      onSelected: (_) => onTap(),
    );
  }
}

class _PerformanceList extends StatelessWidget {
  const _PerformanceList({
    required this.items,
    required this.emptyLabel,
  });

  final List<(String, String, String)> items;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Text(emptyLabel, style: Theme.of(context).textTheme.bodyMedium),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            ListTile(
              title: Text(
                items[i].$1,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(items[i].$2),
              trailing: Text(
                items[i].$3,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            if (i < items.length - 1)
              const Divider(height: 1, color: AppColors.borderLight),
          ],
        ],
      ),
    );
  }
}
