import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/domain/entities/stock_movement.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/features/loans/presentation/widgets/lend_item_sheet.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';
import 'package:suken_beje/shared/widgets/state_widgets.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final products = ref.watch(shopProductsProvider).valueOrNull ?? const [];
    final product = products.where((p) => p.id == productId).firstOrNull;
    final canManage = ref.watch(canManageInventoryProvider);
    final canViewCost = ref.watch(canViewCostPriceProvider);
    final movementsAsync = ref.watch(productStockMovementsProvider(productId));

    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyStateWidget(
          title: l10n.noProductsTitle,
          subtitle: l10n.errorGeneric,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        actions: [
          if (canManage) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  context.push(AppRoutes.inventoryEdit(product.id)),
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.criticalRed,
              ),
              onPressed: () => _confirmDelete(context, ref, product),
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ResponsiveContainer(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Summary Card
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
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Container(
                            width: 68,
                            height: 68,
                            color: AppColors.surfaceLightPurple,
                            child: product.imageUrl != null
                                ? Image.network(
                                    product.imageUrl!,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(
                                    Icons.inventory_2_outlined,
                                    size: 32,
                                    color: AppColors.primaryPurple,
                                  ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${product.categoryName}'
                                '${product.brand != null ? ' • ${product.brand}' : ''}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 28, color: AppColors.borderLight),
                    Row(
                      children: [
                        Expanded(
                          child: _InfoItem(
                            label: l10n.sellingPriceLabel,
                            value: CurrencyFormatter.formatEtb(
                              product.sellingPriceMinor,
                              currencyLabel: l10n.currencyEtb,
                            ),
                            valueColor: AppColors.primaryPurple,
                          ),
                        ),
                        Expanded(
                          child: _InfoItem(
                            label: l10n.quantityLabel,
                            value: '${product.quantity} ${product.unit}',
                            valueColor: product.isLowStock
                                ? AppColors.warningOrange
                                : AppColors.textDarkNavy,
                          ),
                        ),
                      ],
                    ),
                    if (canViewCost) ...[
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: _InfoItem(
                              label: l10n.costPriceLabel,
                              value: CurrencyFormatter.formatEtb(
                                product.costPriceMinor,
                                currencyLabel: l10n.currencyEtb,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _InfoItem(
                              label: 'Unit Margin',
                              value: CurrencyFormatter.formatEtb(
                                product.unitProfitMinor,
                                currencyLabel: l10n.currencyEtb,
                              ),
                              valueColor: AppColors.positiveGreen,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (canManage) ...[
                      const SizedBox(height: AppSpacing.xl),
                      PrimaryButton(
                        label: l10n.adjustStock,
                        icon: Icons.swap_vert_rounded,
                        onPressed: () =>
                            _showAdjustStockDialog(context, ref, product),
                      ),
                    ],
                    if (!product.isOutOfStock) ...[
                      const SizedBox(height: AppSpacing.sm),
                      SecondaryButton(
                        label: 'Lend to Neighbor Shop',
                        leading: const Icon(
                          Icons.handshake_outlined,
                          color: AppColors.primaryPurple,
                        ),
                        onPressed: () => LendItemSheet.show(
                          context,
                          initialProduct: product,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
              SectionHeader(title: l10n.stockMovements),
              const SizedBox(height: AppSpacing.sm),

              movementsAsync.when(
                loading: () => const LoadingIndicator(),
                error: (err, _) => ErrorStateWidget(message: err.toString()),
                data: (movements) {
                  if (movements.isEmpty) {
                    return EmptyStateWidget(
                      title: l10n.stockMovements,
                      subtitle: l10n.noStockMovements,
                      icon: Icons.history_rounded,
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
                        for (var i = 0; i < movements.length; i++) ...[
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: movements[i].quantityDelta >= 0
                                  ? AppColors.positiveGreenBg
                                  : AppColors.criticalRedBg,
                              child: Icon(
                                movements[i].quantityDelta >= 0
                                    ? Icons.arrow_downward_rounded
                                    : Icons.arrow_upward_rounded,
                                size: 18,
                                color: movements[i].quantityDelta >= 0
                                    ? AppColors.positiveGreen
                                    : AppColors.criticalRed,
                              ),
                            ),
                            title: Text(
                              '${movements[i].type.displayName} '
                              '(${movements[i].quantityDelta >= 0 ? '+' : ''}${movements[i].quantityDelta})',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${DateTimeUtils.formatAddisAbaba(movements[i].createdAt)}'
                              '${movements[i].reason != null ? ' • ${movements[i].reason}' : ''}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: Text(
                              '→ ${movements[i].newQuantity}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (i < movements.length - 1)
                            const Divider(
                              height: 1,
                              color: AppColors.borderLight,
                            ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAdjustStockDialog(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) async {
    final l10n = AppLocalizations.of(context);
    final qtyCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    bool isRestock = true;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.adjustStock),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: true, label: Text(l10n.restock)),
                  ButtonSegment(value: false, label: Text(l10n.reduceStock)),
                ],
                selected: {isRestock},
                onSelectionChanged: (s) =>
                    setDialogState(() => isRestock = s.first),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: qtyCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l10n.quantityLabel),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: reasonCtrl,
                decoration: InputDecoration(labelText: l10n.reasonLabel),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      final rawQty = double.tryParse(qtyCtrl.text.trim());
      final uid = ref.read(authRepositoryProvider).currentUid;
      final shop = ref.read(activeShopProvider);
      if (rawQty != null && rawQty > 0 && uid != null && shop != null) {
        final delta = isRestock ? rawQty : -rawQty;
        await ref.read(inventoryRepositoryProvider).adjustStock(
              shopId: shop.id,
              productId: product.id,
              quantityDelta: delta,
              type: isRestock
                  ? StockMovementType.restock
                  : StockMovementType.adjustment,
              actorId: uid,
              reason: reasonCtrl.text.trim().isEmpty
                  ? null
                  : reasonCtrl.text.trim(),
            );
      }
    }

    qtyCtrl.dispose();
    reasonCtrl.dispose();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteProduct),
        content: Text(l10n.deleteProductConfirm),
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
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(inventoryRepositoryProvider).deleteProduct(
            shopId: product.shopId,
            productId: product.id,
          );
      if (context.mounted) context.pop();
    }
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.label,
    required this.value,
    this.valueColor = AppColors.textDarkNavy,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
