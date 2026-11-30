import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/error_formatter.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';
import 'package:suken_beje/shared/widgets/curved_purple_header.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';
import 'package:suken_beje/shared/widgets/state_widgets.dart';

class PosScreen extends ConsumerStatefulWidget {
  const PosScreen({super.key});

  @override
  ConsumerState<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends ConsumerState<PosScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode(List<Product> products) async {
    final code = await context.push<String>(AppRoutes.inventoryScan);
    if (code == null || code.isEmpty || !mounted) return;

    final exactMatch =
        products.where((p) => p.barcode == code).firstOrNull;
    if (exactMatch != null) {
      _addToCart(exactMatch);
    } else {
      _searchController.text = code;
      setState(() => _query = code);
    }
  }

  void _addToCart(Product product) {
    final l10n = AppLocalizations.of(context);
    final added = ref.read(cartProvider.notifier).addProduct(product);
    if (!added && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.insufficientStockError(product.name))),
      );
    }
  }

  void _openCartSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _CartCheckoutSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final productsAsync = ref.watch(shopProductsProvider);
    final allProducts = productsAsync.valueOrNull ?? const <Product>[];
    final filtered = filterProducts(
      products: allProducts,
      query: _query,
      categoryId: null,
      lowStockOnly: false,
    );
    final cart = ref.watch(cartProvider);

    return Scaffold(
      body: Column(
        children: [
          CurvedPurpleHeader(
            title: l10n.posTitle,
            actions: [
              IconButton(
                tooltip: l10n.salesHistory,
                icon: const Icon(
                  Icons.receipt_long_outlined,
                  color: Colors.white,
                ),
                onPressed: () => context.push(AppRoutes.salesHistory),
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
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: l10n.searchProductsHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filledTonal(
                    onPressed: () => _scanBarcode(allProducts),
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

            // Product Selection List
            Expanded(
              child: productsAsync.when(
                loading: () => const LoadingIndicator(),
                error: (err, _) => ErrorStateWidget(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(shopProductsProvider),
                ),
                data: (_) {
                  if (filtered.isEmpty) {
                    return EmptyStateWidget(
                      title: l10n.noProductsTitle,
                      subtitle: l10n.noProductsSubtitle,
                      icon: Icons.point_of_sale_outlined,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.xs,
                      AppSpacing.xl,
                      AppSpacing.xl,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final product = filtered[index];
                      final inCart = cart.items
                          .where((i) => i.product.id == product.id)
                          .firstOrNull;
                      final disabled = product.isOutOfStock;

                      return InkWell(
                        onTap: disabled ? null : () => _addToCart(product),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: Opacity(
                          opacity: disabled ? 0.5 : 1.0,
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceWhite,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.lg),
                              border: Border.all(
                                color: inCart != null
                                    ? AppColors.primaryPurple
                                    : AppColors.borderLight,
                                width: inCart != null ? 1.8 : 1,
                              ),
                              boxShadow: AppShadows.card,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLightPurple,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.md),
                                  ),
                                  child: const Icon(
                                    Icons.shopping_bag_outlined,
                                    color: AppColors.primaryPurple,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDarkNavy,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${product.quantity} ${product.unit} • ${product.categoryName}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      CurrencyFormatter.formatEtb(
                                        product.sellingPriceMinor,
                                        currencyLabel: l10n.currencyEtb,
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primaryPurple,
                                      ),
                                    ),
                                    if (inCart != null)
                                      Container(
                                        margin: const EdgeInsets.only(top: 4),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryPurple,
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.pill,
                                          ),
                                        ),
                                        child: Text(
                                          'x${inCart.quantity % 1 == 0 ? inCart.quantity.toInt() : inCart.quantity}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Sticky Bottom Cart Bar
            if (cart.items.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  border: const Border(
                    top: BorderSide(color: AppColors.borderLight),
                  ),
                  boxShadow: AppShadows.card,
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.itemsCount(cart.itemCount),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Text(
                              CurrencyFormatter.formatEtb(
                                cart.totalMinor,
                                currencyLabel: l10n.currencyEtb,
                              ),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDarkNavy,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 170,
                        child: PrimaryButton(
                          label: l10n.cartTitle,
                          icon: Icons.shopping_cart_checkout_rounded,
                          onPressed: _openCartSheet,
                        ),
                      ),
                    ],
                  ),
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

class _CartCheckoutSheet extends ConsumerStatefulWidget {
  const _CartCheckoutSheet();

  @override
  ConsumerState<_CartCheckoutSheet> createState() => _CartCheckoutSheetState();
}

class _CartCheckoutSheetState extends ConsumerState<_CartCheckoutSheet> {
  final _discountController = TextEditingController();
  final _customerController = TextEditingController();
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final discountMinor = ref.read(cartProvider).discountMinor;
    if (discountMinor > 0) {
      _discountController.text =
          CurrencyFormatter.toMajorUnits(discountMinor).toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _discountController.dispose();
    _customerController.dispose();
    super.dispose();
  }

  Future<void> _completeSale() async {
    final shop = ref.read(activeShopProvider);
    final uid = ref.read(authRepositoryProvider).currentUid;
    final profile = ref.read(currentUserProfileProvider).valueOrNull;
    final cart = ref.read(cartProvider);
    if (shop == null || uid == null || cart.items.isEmpty) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final sale = await ref.read(salesRepositoryProvider).checkout(
            shopId: shop.id,
            cartItems: cart.items,
            discountMinor: cart.clampedDiscountMinor,
            paymentMethod: _paymentMethod,
            soldBy: uid,
            soldByName: profile?.fullName,
            customerName: _customerController.text.trim().isEmpty
                ? null
                : _customerController.text.trim(),
          );
      ref.read(cartProvider.notifier).clear();
      if (!mounted) return;
      Navigator.of(context).pop();
      context.push(AppRoutes.saleReceipt(sale.id), extra: sale);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = ErrorFormatter.friendlyMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cart = ref.watch(cartProvider);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.cartTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),

            // Cart items
            ...cart.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            CurrencyFormatter.formatEtb(
                              item.lineSubtotalMinor,
                              currencyLabel: l10n.currencyEtb,
                            ),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.primaryPurple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                      onPressed: _isSubmitting
                          ? null
                          : () => ref
                              .read(cartProvider.notifier)
                              .updateQuantity(
                                item.product.id,
                                item.quantity - 1,
                              ),
                    ),
                    Text(
                      item.quantity % 1 == 0
                          ? item.quantity.toInt().toString()
                          : item.quantity.toStringAsFixed(2),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline_rounded),
                      onPressed: _isSubmitting
                          ? null
                          : () {
                              final ok = ref
                                  .read(cartProvider.notifier)
                                  .updateQuantity(
                                    item.product.id,
                                    item.quantity + 1,
                                  );
                              if (!ok) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      l10n.insufficientStockError(
                                        item.product.name,
                                      ),
                                    ),
                                  ),
                                );
                              }
                            },
                    ),
                  ],
                ),
              );
            }),

            const Divider(height: 24, color: AppColors.borderLight),

            // Discount & Customer
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _discountController,
                    enabled: !_isSubmitting,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                    ],
                    decoration: InputDecoration(labelText: l10n.discountLabel),
                    onChanged: (val) {
                      final major = double.tryParse(val.trim()) ?? 0;
                      ref
                          .read(cartProvider.notifier)
                          .setDiscountMinor(CurrencyFormatter.toMinorUnits(major));
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: TextField(
                    controller: _customerController,
                    enabled: !_isSubmitting,
                    decoration:
                        InputDecoration(labelText: l10n.customerNameLabel),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.paymentMethodLabel,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: PaymentMethod.values.map((method) {
                return ChoiceChip(
                  selected: _paymentMethod == method,
                  label: Text(_localizedPaymentMethod(l10n, method)),
                  onSelected: _isSubmitting
                      ? null
                      : (_) => setState(() => _paymentMethod = method),
                );
              }).toList(),
            ),

            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.subtotalLabel),
                Text(
                  CurrencyFormatter.formatEtb(
                    cart.subtotalMinor,
                    currencyLabel: l10n.currencyEtb,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.totalLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                Text(
                  CurrencyFormatter.formatEtb(
                    cart.totalMinor,
                    currencyLabel: l10n.currencyEtb,
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: AppColors.primaryPurple,
                  ),
                ),
              ],
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                _errorMessage!,
                style: const TextStyle(color: AppColors.criticalRed),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: l10n.completeSale,
              isLoading: _isSubmitting,
              onPressed:
                  _isSubmitting || cart.items.isEmpty ? null : _completeSale,
            ),
          ],
        ),
      ),
    );
  }

  String _localizedPaymentMethod(AppLocalizations l10n, PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return l10n.paymentCash;
      case PaymentMethod.telebirr:
        return l10n.paymentTelebirr;
      case PaymentMethod.bankTransfer:
        return l10n.paymentBankTransfer;
      case PaymentMethod.other:
        return l10n.paymentOther;
    }
  }
}
