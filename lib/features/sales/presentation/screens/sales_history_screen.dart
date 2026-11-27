import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';
import 'package:suken_beje/shared/widgets/state_widgets.dart';

class SalesHistoryScreen extends ConsumerWidget {
  const SalesHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final salesAsync = ref.watch(shopSalesProvider);
    final visibleSales = ref.watch(visibleSalesProvider);
    final canViewProfit = ref.watch(canViewProfitProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.salesHistory)),
      body: salesAsync.when(
        loading: () => const LoadingIndicator(),
        error: (err, _) => ErrorStateWidget(
          message: err.toString(),
          onRetry: () => ref.invalidate(shopSalesProvider),
        ),
        data: (_) {
          if (visibleSales.isEmpty) {
            return EmptyStateWidget(
              title: l10n.salesHistory,
              subtitle: l10n.noSalesYet,
              icon: Icons.receipt_long_outlined,
            );
          }

          return ResponsiveContainer(
            maxWidth: 720,
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.xl),
              itemCount: visibleSales.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final sale = visibleSales[index];
                return InkWell(
                  onTap: () => context.push(
                    AppRoutes.saleReceipt(sale.id),
                    extra: sale,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: AppShadows.card,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: sale.isRefunded
                              ? AppColors.criticalRedBg
                              : AppColors.surfaceLightPurple,
                          child: Icon(
                            sale.isRefunded
                                ? Icons.undo_rounded
                                : Icons.receipt_outlined,
                            color: sale.isRefunded
                                ? AppColors.criticalRed
                                : AppColors.primaryPurple,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${l10n.receiptNumberLabel}${sale.receiptNumber}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${sale.paymentMethod.displayName} • ${DateTimeUtils.formatAddisAbaba(sale.createdAt)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              CurrencyFormatter.formatEtb(
                                sale.totalAmountMinor,
                                currencyLabel: l10n.currencyEtb,
                              ),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: sale.isRefunded
                                    ? AppColors.criticalRed
                                    : AppColors.textDarkNavy,
                              ),
                            ),
                            if (canViewProfit && !sale.isRefunded)
                              Text(
                                '+${CurrencyFormatter.formatEtb(sale.grossProfitMinor, currencyLabel: l10n.currencyEtb)}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.positiveGreen,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
