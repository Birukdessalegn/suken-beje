import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/error_formatter.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/features/loans/presentation/providers/loan_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';

class LendItemSheet extends ConsumerStatefulWidget {
  const LendItemSheet({super.key, this.initialProduct});

  final Product? initialProduct;

  static Future<bool?> show(
    BuildContext context, {
    Product? initialProduct,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => LendItemSheet(initialProduct: initialProduct),
    );
  }

  @override
  ConsumerState<LendItemSheet> createState() => _LendItemSheetState();
}

class _LendItemSheetState extends ConsumerState<LendItemSheet> {
  final _formKey = GlobalKey<FormState>();
  final _shopNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _dealPriceCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  Product? _selectedProduct;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedProduct = widget.initialProduct;
    if (_selectedProduct != null) {
      _dealPriceCtrl.text = CurrencyFormatter.toMajorUnits(
        _selectedProduct!.sellingPriceMinor,
      ).toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _shopNameCtrl.dispose();
    _phoneCtrl.dispose();
    _qtyCtrl.dispose();
    _dealPriceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  int get _computedTotalMinor {
    final qty = double.tryParse(_qtyCtrl.text.trim()) ?? 0;
    final priceMajor = double.tryParse(_dealPriceCtrl.text.trim()) ?? 0;
    if (qty <= 0 || priceMajor < 0) return 0;
    return (qty * CurrencyFormatter.toMinorUnits(priceMajor)).round();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedProduct == null) return;

    final shop = ref.read(activeShopProvider);
    final uid = ref.read(authRepositoryProvider).currentUid;
    final profile = ref.read(currentUserProfileProvider).valueOrNull;
    if (shop == null || uid == null) return;

    final qty = double.parse(_qtyCtrl.text.trim());
    final dealPriceMinor =
        CurrencyFormatter.toMinorUnits(double.parse(_dealPriceCtrl.text.trim()));

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ref.read(loanRepositoryProvider).lendItem(
            shopId: shop.id,
            product: _selectedProduct!,
            quantity: qty,
            agreedUnitPriceMinor: dealPriceMinor,
            borrowerShopName: _shopNameCtrl.text.trim(),
            borrowerPhone: _phoneCtrl.text.trim().isEmpty
                ? null
                : _phoneCtrl.text.trim(),
            notes:
                _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
            lentBy: uid,
            lentByName: profile?.fullName,
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = ErrorFormatter.friendlyMessage(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = (ref.watch(shopProductsProvider).valueOrNull ?? const [])
        .where((p) => !p.isOutOfStock)
        .toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Lend Item to Neighbor Shop',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Set the agreed deal price. Stock will be deducted now and settled when paid or returned.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.lg),

              if (widget.initialProduct == null) ...[
                DropdownButtonFormField<Product>(
                  initialValue: _selectedProduct,
                  decoration: const InputDecoration(labelText: 'Product'),
                  items: products
                      .map(
                        (p) => DropdownMenuItem(
                          value: p,
                          child: Text(
                            '${p.name} (${p.quantity} ${p.unit} left)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (p) {
                    setState(() {
                      _selectedProduct = p;
                      if (p != null) {
                        _dealPriceCtrl.text = CurrencyFormatter.toMajorUnits(
                          p.sellingPriceMinor,
                        ).toStringAsFixed(2);
                      }
                    });
                  },
                  validator: (v) => v == null ? 'Select a product' : null,
                ),
                const SizedBox(height: AppSpacing.md),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLightPurple,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    '${_selectedProduct!.name} • ${_selectedProduct!.quantity} ${_selectedProduct!.unit} available',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryPurple,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              TextFormField(
                controller: _shopNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Neighbor Shop / Person Name',
                  prefixIcon: Icon(Icons.storefront_outlined),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.md),

              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number (Optional)',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _qtyCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Qty (${_selectedProduct?.unit ?? 'unit'})',
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final q = double.tryParse(v?.trim() ?? '');
                        if (q == null || q <= 0) return 'Invalid qty';
                        if (_selectedProduct != null &&
                            q > _selectedProduct!.quantity) {
                          return 'Exceeds stock';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _dealPriceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Deal Price / Unit (ETB)',
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final p = double.tryParse(v?.trim() ?? '');
                        if (p == null || p < 0) return 'Invalid price';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              TextFormField(
                controller: _notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceChampagne,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Agreed Deal Total',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      CurrencyFormatter.formatEtb(_computedTotalMinor),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDarkNavy,
                      ),
                    ),
                  ],
                ),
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
                label: 'Confirm & Lend Item',
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
