import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';
import 'package:suken_beje/shared/widgets/state_widgets.dart';

class ReceiptScreen extends ConsumerStatefulWidget {
  const ReceiptScreen({
    super.key,
    required this.saleId,
    this.initialSale,
  });

  final String saleId;
  final Sale? initialSale;

  @override
  ConsumerState<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends ConsumerState<ReceiptScreen> {
  bool _isRefunding = false;

  Future<void> _refundSale(Sale sale) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.refundSale),
        content: Text(l10n.refundConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.criticalRed,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.refundSale),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final uid = ref.read(authRepositoryProvider).currentUid;
    if (uid == null) return;

    setState(() => _isRefunding = true);
    try {
      await ref.read(salesRepositoryProvider).refundSale(
            shopId: sale.shopId,
            saleId: sale.id,
            actorId: uid,
          );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRefunding = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sales = ref.watch(shopSalesProvider).valueOrNull ?? const <Sale>[];
    final sale =
        sales.where((s) => s.id == widget.saleId).firstOrNull ?? widget.initialSale;
    final shop = ref.watch(activeShopProvider);
    final member = ref.watch(activeMembershipProvider).valueOrNull;
    final canRefund = member == null || member.role == ShopRole.owner;

    if (sale == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.receiptTitle)),
        body: EmptyStateWidget(
          title: l10n.receiptTitle,
          subtitle: l10n.noSalesYet,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.receiptTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ResponsiveContainer(
          maxWidth: 520,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.borderLight),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: sale.isRefunded
                        ? AppColors.criticalRedBg
                        : AppColors.positiveGreenBg,
                    child: Icon(
                      sale.isRefunded
                          ? Icons.undo_rounded
                          : Icons.check_rounded,
                      size: 30,
                      color: sale.isRefunded
                          ? AppColors.criticalRed
                          : AppColors.positiveGreen,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  sale.isRefunded ? l10n.statusRefunded : l10n.saleCompleted,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  shop?.name ?? 'Suken Beje',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryPurple,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${l10n.receiptNumberLabel}${sale.receiptNumber} • ${DateTimeUtils.formatAddisAbaba(sale.createdAt)}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Divider(height: 28, color: AppColors.borderLight),

                ...sale.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.productName} (${item.quantity} ${item.unit})',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                        Text(
                          CurrencyFormatter.formatEtb(
                            item.lineRevenueMinor,
                            currencyLabel: l10n.currencyEtb,
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),

                const Divider(height: 24, color: AppColors.borderLight),
                _SummaryRow(
                  label: l10n.subtotalLabel,
                  value: CurrencyFormatter.formatEtb(
                    sale.subtotalMinor,
                    currencyLabel: l10n.currencyEtb,
                  ),
                ),
                if (sale.discountMinor > 0) ...[
                  const SizedBox(height: 4),
                  _SummaryRow(
                    label: l10n.discountLabel,
                    value:
                        '-${CurrencyFormatter.formatEtb(sale.discountMinor, currencyLabel: l10n.currencyEtb)}',
                  ),
                ],
                const SizedBox(height: 8),
                _SummaryRow(
                  label: l10n.totalLabel,
                  value: CurrencyFormatter.formatEtb(
                    sale.totalAmountMinor,
                    currencyLabel: l10n.currencyEtb,
                  ),
                  isBold: true,
                ),
                const SizedBox(height: 8),
                _SummaryRow(
                  label: l10n.paymentMethodLabel,
                  value: sale.paymentMethod.displayName,
                ),
                if (sale.customerName != null) ...[
                  const SizedBox(height: 4),
                  _SummaryRow(
                    label: l10n.customerNameLabel,
                    value: sale.customerName!,
                  ),
                ],

                const SizedBox(height: AppSpacing.xxl),
                PrimaryButton(
                  label: l10n.continueButton,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                if (canRefund && !sale.isRefunded) ...[
                  const SizedBox(height: AppSpacing.md),
                  SecondaryButton(
                    label: l10n.refundSale,
                    foregroundColor: AppColors.criticalRed,
                    isLoading: _isRefunding,
                    onPressed: _isRefunding ? null : () => _refundSale(sale),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
            fontSize: isBold ? 16 : 13.5,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            fontSize: isBold ? 17 : 13.5,
            color: isBold ? AppColors.primaryPurple : AppColors.textDarkNavy,
          ),
        ),
      ],
    );
  }
}
