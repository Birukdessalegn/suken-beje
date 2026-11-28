import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/features/categories/presentation/providers/category_providers.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/curved_purple_header.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';
import 'package:suken_beje/shared/widgets/state_widgets.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode() async {
    final scanned = await context.push<String>(AppRoutes.inventoryScan);
    if (scanned != null && scanned.isNotEmpty) {
      _searchController.text = scanned;
      ref.read(inventorySearchQueryProvider.notifier).state = scanned;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final productsAsync = ref.watch(shopProductsProvider);
    final filteredProducts = ref.watch(filteredProductsProvider);
    final categories = ref.watch(shopCategoriesProvider).valueOrNull ?? const [];
    final selectedCategoryId = ref.watch(inventoryCategoryFilterProvider);
    final lowStockOnly = ref.watch(inventoryLowStockOnlyProvider);
    final canManage = ref.watch(canManageInventoryProvider);
    final canViewCost = ref.watch(canViewCostPriceProvider);

    return Scaffold(
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.inventoryAdd),
              backgroundColor: AppColors.primaryPurple,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.addProduct),
            )
          : null,
      body: Column(
        children: [
          CurvedPurpleHeader(
            title: l10n.navInventory,
            actions: [
              if (canManage)
                TextButton.icon(
                  onPressed: () => context.push(AppRoutes.inventoryCategories),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  icon: const Icon(Icons.category_outlined, size: 18),
                  label: Text(l10n.manageCategories),
                ),
            ],
          ),
          Expanded(
            child: ResponsiveContainer(
              maxWidth: 960,
              child: Column(
                children: [
            // Search & Barcode Row
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        ref.read(inventorySearchQueryProvider.notifier).state =
                            value;
                      },
                      decoration: InputDecoration(
                        hintText: l10n.searchProductsHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  ref
                                      .read(
                                        inventorySearchQueryProvider.notifier,
                                      )
                                      .state = '';
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filledTonal(
                    onPressed: _scanBarcode,
                    tooltip: l10n.scanBarcode,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceLightPurple,
                      foregroundColor: AppColors.primaryPurple,
                      minimumSize: const Size(52, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                  ),
                ],
              ),
            ),

            // Category & Low-Stock Filter Chips
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                children: [
                  FilterChip(
                    selected: lowStockOnly,
                    label: Text(l10n.lowStockOnly),
                    avatar: Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: lowStockOnly
                          ? AppColors.warningOrange
                          : AppColors.textSecondary,
                    ),
                    selectedColor: AppColors.warningOrangeBg,
                    onSelected: (val) {
                      ref.read(inventoryLowStockOnlyProvider.notifier).state =
                          val;
                    },
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    selected: selectedCategoryId == null,
                    label: Text(l10n.allCategories),
                    onSelected: (_) {
                      ref.read(inventoryCategoryFilterProvider.notifier).state =
                          null;
                    },
                  ),
                  ...categories.map((cat) {
                    final selected = selectedCategoryId == cat.id;
                    return Padding(
                      padding: const EdgeInsets.only(left: AppSpacing.sm),
                      child: ChoiceChip(
                        selected: selected,
                        label: Text(cat.name),
                        onSelected: (_) {
                          ref
                              .read(inventoryCategoryFilterProvider.notifier)
                              .state = selected ? null : cat.id;
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Product List
            Expanded(
              child: productsAsync.when(
                loading: () => const LoadingIndicator(),
                error: (err, _) => ErrorStateWidget(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(shopProductsProvider),
                ),
                data: (_) {
                  if (filteredProducts.isEmpty) {
                    return EmptyStateWidget(
                      title: l10n.noProductsTitle,
                      subtitle: l10n.noProductsSubtitle,
                      icon: Icons.inventory_2_outlined,
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.xs,
                      AppSpacing.xl,
                      96,
                    ),
                    itemCount: filteredProducts.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      return _ProductCard(
                        product: product,
                        showCostPrice: canViewCost,
                        onTap: () => context.push(
                          AppRoutes.inventoryDetail(product.id),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.showCostPrice,
    required this.onTap,
  });

  final Product product;
  final bool showCostPrice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final qtyDisplay = product.quantity % 1 == 0
        ? product.quantity.toInt().toString()
        : product.quantity.toStringAsFixed(2);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: product.isLowStock
                ? AppColors.warningOrange.withValues(alpha: 0.45)
                : AppColors.borderLight,
          ),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            // Product Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                width: 56,
                height: 56,
                color: AppColors.surfaceLightPurple,
                child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                    ? Image.network(
                        product.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.inventory_2_outlined,
                          color: AppColors.primaryPurple,
                        ),
                      )
                    : const Icon(
                        Icons.inventory_2_outlined,
                        color: AppColors.primaryPurple,
                      ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),

            // Product Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDarkNavy,
                          ),
                        ),
                      ),
                      if (product.isOutOfStock)
                        _StatusPill(
                          label: l10n.outOfStockLabel,
                          color: AppColors.criticalRed,
                          bgColor: AppColors.criticalRedBg,
                        )
                      else if (product.isLowStock)
                        _StatusPill(
                          label: l10n.lowStockBadge,
                          color: AppColors.warningOrange,
                          bgColor: AppColors.warningOrangeBg,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product.categoryName}'
                    '${product.brand != null ? ' • ${product.brand}' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$qtyDisplay ${product.unit}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: product.isLowStock
                              ? AppColors.warningOrange
                              : AppColors.textSecondary,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            CurrencyFormatter.formatEtb(
                              product.sellingPriceMinor,
                              currencyLabel: l10n.currencyEtb,
                            ),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryPurple,
                            ),
                          ),
                          if (showCostPrice)
                            Text(
                              'Cost: ${CurrencyFormatter.formatEtb(product.costPriceMinor, currencyLabel: l10n.currencyEtb)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
    required this.bgColor,
  });

  final String label;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
