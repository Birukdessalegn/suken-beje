import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/features/reports/domain/services/financial_calculator.dart';
import 'package:suken_beje/features/reports/presentation/providers/reports_providers.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/curved_purple_header.dart';
import 'package:suken_beje/shared/widgets/state_widgets.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canViewProfit = ref.watch(canViewProfitProvider);
    final canViewInventory = ref.watch(canViewInventoryReportsProvider);

    if (!canViewProfit && !canViewInventory) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.viewReports)),
        body: const EmptyStateWidget(
          title: 'Reports Restricted',
          subtitle:
              'Profit and inventory reports are restricted for your role.',
          icon: Icons.lock_outline_rounded,
        ),
      );
    }

    final selectedPeriod = ref.watch(reportPeriodProvider);
    final report = ref.watch(financialReportProvider);

    return Scaffold(
      body: Column(
        children: [
          CurvedPurpleHeader(
            title: l10n.viewReports,
            showBackButton: true,
            actions: [
              if (canViewProfit)
                TextButton.icon(
                  onPressed: () => context.push(AppRoutes.expenses),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  icon: const Icon(Icons.receipt_long_outlined, size: 18),
                  label: const Text('Expenses'),
                ),
            ],
          ),
          Expanded(
            child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Time Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ReportPeriod.values.map((period) {
                final isSelected = selectedPeriod == period;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    selected: isSelected,
                    label: Text(period.label),
                    onSelected: (_) async {
                      if (period == ReportPeriod.custom) {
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
                      } else {
                        ref.read(reportPeriodProvider.notifier).state = period;
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          if (canViewProfit) ...[
            // Financial P&L Summary
            Text(
              'Financial Summary',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 1.55,
              children: [
                _ReportMetricTile(
                  label: 'Total Revenue',
                  value: CurrencyFormatter.formatEtb(
                    report.totalRevenueMinor,
                    currencyLabel: l10n.currencyEtb,
                  ),
                  color: AppColors.primaryPurple,
                  bgColor: AppColors.surfaceLightPurple,
                ),
                _ReportMetricTile(
                  label: 'COGS',
                  value: CurrencyFormatter.formatEtb(
                    report.totalCogsMinor,
                    currencyLabel: l10n.currencyEtb,
                  ),
                  color: AppColors.textDarkNavy,
                  bgColor: const Color(0xFFF4F4F8),
                ),
                _ReportMetricTile(
                  label: 'Gross Profit',
                  value: CurrencyFormatter.formatEtb(
                    report.grossProfitMinor,
                    currencyLabel: l10n.currencyEtb,
                  ),
                  color: AppColors.positiveGreen,
                  bgColor: AppColors.positiveGreenBg,
                ),
                _ReportMetricTile(
                  label: 'Total Expenses',
                  value: CurrencyFormatter.formatEtb(
                    report.totalExpensesMinor,
                    currencyLabel: l10n.currencyEtb,
                  ),
                  color: AppColors.criticalRed,
                  bgColor: AppColors.criticalRedBg,
                ),
                _ReportMetricTile(
                  label: 'Net Profit',
                  value: CurrencyFormatter.formatEtb(
                    report.netProfitMinor,
                    currencyLabel: l10n.currencyEtb,
                  ),
                  color: report.netProfitMinor >= 0
                      ? AppColors.positiveGreen
                      : AppColors.criticalRed,
                  bgColor: report.netProfitMinor >= 0
                      ? AppColors.positiveGreenBg
                      : AppColors.criticalRedBg,
                ),
                _ReportMetricTile(
                  label: 'Transactions',
                  value: '${report.transactionCount}',
                  color: AppColors.champagneGold,
                  bgColor: AppColors.surfaceChampagne,
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),

            // Revenue vs COGS vs Expenses Chart
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profitability Breakdown',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    height: 180,
                    child: _ProfitabilityBarChart(report: report),
                  ),
                ],
              ),
            ),

            if (report.expensesByCategoryMinor.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              _ReportListCard(
                title: 'Expenses by Category',
                rows: report.expensesByCategoryMinor.entries
                    .map(
                      (e) => (
                        e.key,
                        '',
                        CurrencyFormatter.formatEtb(
                          e.value,
                          currencyLabel: l10n.currencyEtb,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
          ],

          // Inventory Valuation (Owner & Inventory Manager)
          Text(
            'Stock Valuation',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _ReportMetricTile(
                  label: 'Cost Value',
                  value: CurrencyFormatter.formatEtb(
                    report.stockCostValuationMinor,
                    currencyLabel: l10n.currencyEtb,
                  ),
                  color: AppColors.primaryPurple,
                  bgColor: AppColors.surfaceLightPurple,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ReportMetricTile(
                  label: 'Selling Value',
                  value: CurrencyFormatter.formatEtb(
                    report.stockSellingValuationMinor,
                    currencyLabel: l10n.currencyEtb,
                  ),
                  color: AppColors.positiveGreen,
                  bgColor: AppColors.positiveGreenBg,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          _ReportListCard(
            title: 'Best-Selling Products',
            rows: report.bestSellingProducts
                .map(
                  (p) => (
                    p.name,
                    '${p.unitsSold % 1 == 0 ? p.unitsSold.toInt() : p.unitsSold.toStringAsFixed(1)} sold',
                    CurrencyFormatter.formatEtb(
                      p.revenueMinor,
                      currencyLabel: l10n.currencyEtb,
                    ),
                  ),
                )
                .toList(),
          ),

          const SizedBox(height: AppSpacing.lg),

          _ReportListCard(
            title: 'Low-Stock Products',
            rows: report.lowStockProducts
                .map(
                  (p) => (
                    p.name,
                    'Min: ${p.minStock}',
                    '${p.quantity} ${p.unit}',
                  ),
                )
                .toList(),
          ),

          const SizedBox(height: AppSpacing.lg),

          _ReportListCard(
            title: 'Slow-Moving Products (0 sold in period)',
            rows: report.slowMovingProducts
                .map(
                  (p) => (
                    p.name,
                    p.categoryName,
                    '${p.quantity} ${p.unit}',
                  ),
                )
                .toList(),
          ),
        ],
      ),
          ),
        ],
      ),
    );
  }
}

class _ReportMetricTile extends StatelessWidget {
  const _ReportMetricTile({
    required this.label,
    required this.value,
    required this.color,
    required this.bgColor,
  });

  final String label;
  final String value;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfitabilityBarChart extends StatelessWidget {
  const _ProfitabilityBarChart({required this.report});

  final FinancialReportSummary report;

  @override
  Widget build(BuildContext context) {
    final values = [
      CurrencyFormatter.toMajorUnits(report.totalRevenueMinor),
      CurrencyFormatter.toMajorUnits(report.totalCogsMinor),
      CurrencyFormatter.toMajorUnits(report.totalExpensesMinor),
      CurrencyFormatter.toMajorUnits(report.netProfitMinor.clamp(0, 1 << 60)),
    ];
    const labels = ['Rev', 'COGS', 'Exp', 'Net'];
    const colors = [
      AppColors.primaryPurple,
      AppColors.textSecondary,
      AppColors.criticalRed,
      AppColors.positiveGreen,
    ];

    final maxVal = values.fold<double>(100, (p, v) => v > p ? v : p);

    return BarChart(
      BarChartData(
        maxY: maxVal * 1.2,
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final idx = v.toInt();
                if (idx < 0 || idx >= labels.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    labels[idx],
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(
          values.length,
          (i) => BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: values[i],
                color: colors[i],
                width: 26,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportListCard extends StatelessWidget {
  const _ReportListCard({
    required this.title,
    required this.rows,
  });

  final String title;
  final List<(String title, String subtitle, String trailing)> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'No items in this period',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            )
          else
            for (var i = 0; i < rows.length; i++) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rows[i].$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          if (rows[i].$2.isNotEmpty)
                            Text(
                              rows[i].$2,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      rows[i].$3,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              if (i < rows.length - 1) const Divider(height: 1),
            ],
        ],
      ),
    );
  }
}
