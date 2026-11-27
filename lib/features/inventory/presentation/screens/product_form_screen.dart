import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/categories/presentation/providers/category_providers.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop_type.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';
import 'package:suken_beje/shared/widgets/app_text_fields.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';
import 'package:uuid/uuid.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({super.key, this.productId});

  final String? productId;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _brandController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _quantityController = TextEditingController(text: '0');
  final _minStockController = TextEditingController(text: '5');
  final _barcodeController = TextEditingController();

  static const String _otherSentinel = '__other__';

  final _customCategoryController = TextEditingController();
  final _customUnitController = TextEditingController();

  String? _selectedCategoryId;
  String _selectedCategoryName = 'General';
  String _selectedUnit = 'pcs';
  DateTime? _expiryDate;
  String? _existingImageUrl;
  Uint8List? _pickedImageBytes;
  String? _pickedImageName;
  final List<ProductVariant> _variants = [];
  final Map<String, TextEditingController> _attributeControllers = {};

  Product? _editingProduct;
  bool _isLoadingInitial = false;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final activeShop = ref.read(activeShopProvider);
    final template = ShopTypeConfig.getTemplate(
      activeShop?.shopType ?? ShopType.other,
    );
    _selectedUnit = template.suggestedUnits.first;
    _minStockController.text = (activeShop?.defaultLowStockThreshold ??
            template.defaultLowStockThreshold)
        .toString();
    for (final attr in template.relevantAttributes) {
      _attributeControllers[attr] = TextEditingController();
    }

    if (widget.productId != null) {
      _loadExistingProduct();
    }
  }

  Future<void> _loadExistingProduct() async {
    final shop = ref.read(activeShopProvider);
    if (shop == null) return;
    setState(() => _isLoadingInitial = true);
    try {
      final product = await ref
          .read(inventoryRepositoryProvider)
          .getProduct(shop.id, widget.productId!);
      if (product != null && mounted) {
        _editingProduct = product;
        _nameController.text = product.name;
        _skuController.text = product.sku ?? '';
        _brandController.text = product.brand ?? '';
        _costPriceController.text =
            CurrencyFormatter.toMajorUnits(product.costPriceMinor)
                .toStringAsFixed(2);
        _sellingPriceController.text =
            CurrencyFormatter.toMajorUnits(product.sellingPriceMinor)
                .toStringAsFixed(2);
        _quantityController.text = product.quantity.toString();
        _minStockController.text = product.minStock.toString();
        _barcodeController.text = product.barcode ?? '';
        _selectedCategoryId = product.categoryId;
        _selectedCategoryName = product.categoryName;
        final activeShop = ref.read(activeShopProvider);
        final tpl = ShopTypeConfig.getTemplate(
          activeShop?.shopType ?? ShopType.other,
        );
        if (tpl.suggestedUnits.contains(product.unit)) {
          _selectedUnit = product.unit;
        } else {
          _selectedUnit = _otherSentinel;
          _customUnitController.text = product.unit;
        }
        _expiryDate = product.expiryDate;
        _existingImageUrl = product.imageUrl;
        _variants
          ..clear()
          ..addAll(product.variants);
        product.attributes.forEach((key, value) {
          _attributeControllers.putIfAbsent(key, TextEditingController.new);
          _attributeControllers[key]!.text = value;
        });
      }
    } finally {
      if (mounted) setState(() => _isLoadingInitial = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _brandController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    _quantityController.dispose();
    _minStockController.dispose();
    _barcodeController.dispose();
    _customCategoryController.dispose();
    _customUnitController.dispose();
    for (final c in _attributeControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 82,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _pickedImageBytes = bytes;
      _pickedImageName = file.name;
    });
  }

  Future<void> _scanBarcode() async {
    final code = await context.push<String>(AppRoutes.inventoryScan);
    if (code != null && code.isNotEmpty && mounted) {
      setState(() => _barcodeController.text = code);
    }
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? now.add(const Duration(days: 180)),
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (picked != null && mounted) {
      setState(() => _expiryDate = picked.toUtc());
    }
  }

  Future<void> _addVariantDialog() async {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '0');
    final priceCtrl = TextEditingController();
    final l10n = AppLocalizations.of(context);

    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addVariant),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Variant (e.g. Size L / Red)',
              ),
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
              controller: priceCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Selling Price Override (Optional ETB)',
              ),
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
    );

    if (added == true && nameCtrl.text.trim().isNotEmpty && mounted) {
      final priceMajor = double.tryParse(priceCtrl.text.trim());
      setState(() {
        _variants.add(
          ProductVariant(
            id: const Uuid().v4(),
            name: nameCtrl.text.trim(),
            quantity: double.tryParse(qtyCtrl.text.trim()) ?? 0,
            sellingPriceMinor: priceMajor != null
                ? CurrencyFormatter.toMinorUnits(priceMajor)
                : null,
          ),
        );
      });
    }

    nameCtrl.dispose();
    qtyCtrl.dispose();
    priceCtrl.dispose();
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    final shop = ref.read(activeShopProvider);
    final uid = ref.read(authRepositoryProvider).currentUid;
    if (shop == null || uid == null) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(inventoryRepositoryProvider);
      final productId = _editingProduct?.id ?? const Uuid().v4();

      String? imageUrl = _existingImageUrl;
      if (_pickedImageBytes != null && _pickedImageName != null) {
        imageUrl = await repo.uploadProductImage(
          shopId: shop.id,
          productId: productId,
          bytes: _pickedImageBytes!,
          fileName: _pickedImageName!,
        );
      }

      final costMajor = double.tryParse(_costPriceController.text.trim()) ?? 0;
      final sellMajor =
          double.tryParse(_sellingPriceController.text.trim()) ?? 0;
      final qty = double.tryParse(_quantityController.text.trim()) ?? 0;
      final minStock = double.tryParse(_minStockController.text.trim()) ?? 5;

      final attrs = <String, String>{};
      _attributeControllers.forEach((key, controller) {
        if (controller.text.trim().isNotEmpty) {
          attrs[key] = controller.text.trim();
        }
      });

      String finalCategoryId = _selectedCategoryId ?? 'general';
      String finalCategoryName = _selectedCategoryName;
      if (finalCategoryId == _otherSentinel) {
        final customCatName = _customCategoryController.text.trim();
        final createdCat =
            await ref.read(categoryRepositoryProvider).createCategory(
                  shopId: shop.id,
                  name: customCatName,
                );
        finalCategoryId = createdCat.id;
        finalCategoryName = createdCat.name;
      }

      final finalUnit = _selectedUnit == _otherSentinel
          ? _customUnitController.text.trim()
          : _selectedUnit;

      final now = DateTimeUtils.nowUtc();
      final product = Product(
        id: productId,
        shopId: shop.id,
        name: _nameController.text.trim(),
        sku: _skuController.text.trim().isEmpty
            ? null
            : _skuController.text.trim(),
        categoryId: finalCategoryId,
        categoryName: finalCategoryName,
        brand: _brandController.text.trim().isEmpty
            ? null
            : _brandController.text.trim(),
        costPriceMinor: CurrencyFormatter.toMinorUnits(costMajor),
        sellingPriceMinor: CurrencyFormatter.toMinorUnits(sellMajor),
        quantity: qty,
        minStock: minStock,
        unit: finalUnit,
        imageUrl: imageUrl,
        barcode: _barcodeController.text.trim().isEmpty
            ? null
            : _barcodeController.text.trim(),
        variants: List.unmodifiable(_variants),
        attributes: attrs,
        expiryDate: _expiryDate,
        createdAt: _editingProduct?.createdAt ?? now,
        updatedAt: now,
      );

      if (_editingProduct == null) {
        await repo.createProduct(product: product, actorId: uid);
      } else {
        await repo.updateProduct(product);
      }

      if (!mounted) return;
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories =
        ref.watch(shopCategoriesProvider).valueOrNull ?? const [];
    final activeShop = ref.watch(activeShopProvider);
    final template = ShopTypeConfig.getTemplate(
      activeShop?.shopType ?? ShopType.other,
    );

    if (_selectedCategoryId == null && categories.isNotEmpty) {
      _selectedCategoryId = categories.first.id;
      _selectedCategoryName = categories.first.name;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.productId == null ? l10n.addProduct : l10n.editProduct,
        ),
      ),
      body: _isLoadingInitial
          ? const LoadingIndicator()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: ResponsiveContainer(
                maxWidth: 640,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Image Picker Card
                      InkWell(
                        onTap: _isSaving ? null : _pickImage,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceWhite,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                                child: Container(
                                  width: 64,
                                  height: 64,
                                  color: AppColors.surfaceLightPurple,
                                  child: _pickedImageBytes != null
                                      ? Image.memory(
                                          _pickedImageBytes!,
                                          fit: BoxFit.cover,
                                        )
                                      : (_existingImageUrl != null
                                          ? Image.network(
                                              _existingImageUrl!,
                                              fit: BoxFit.cover,
                                            )
                                          : const Icon(
                                              Icons.add_a_photo_outlined,
                                              color: AppColors.primaryPurple,
                                            )),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.productImageLabel,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      l10n.tapToUploadImage,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Basic Info
                      CustomTextField(
                        controller: _nameController,
                        enabled: !_isSaving,
                        labelText: l10n.productNameLabel,
                        textCapitalization: TextCapitalization.words,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? l10n.productNameValidation
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (categories.isNotEmpty) ...[
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategoryId == _otherSentinel
                              ? _otherSentinel
                              : (categories.any(
                                  (c) => c.id == _selectedCategoryId,
                                )
                                  ? _selectedCategoryId
                                  : categories.first.id),
                          decoration:
                              InputDecoration(labelText: l10n.categoryLabel),
                          items: [
                            ...categories.map(
                              (c) => DropdownMenuItem(
                                value: c.id,
                                child: Text(c.name),
                              ),
                            ),
                            const DropdownMenuItem(
                              value: _otherSentinel,
                              child: Text('Other (Write your own)'),
                            ),
                          ],
                          onChanged: _isSaving
                              ? null
                              : (val) {
                                  if (val == null) return;
                                  if (val == _otherSentinel) {
                                    setState(() {
                                      _selectedCategoryId = _otherSentinel;
                                    });
                                    return;
                                  }
                                  final match =
                                      categories.firstWhere((c) => c.id == val);
                                  setState(() {
                                    _selectedCategoryId = match.id;
                                    _selectedCategoryName = match.name;
                                  });
                                },
                        ),
                        if (_selectedCategoryId == _otherSentinel) ...[
                          const SizedBox(height: AppSpacing.md),
                          CustomTextField(
                            controller: _customCategoryController,
                            enabled: !_isSaving,
                            labelText: 'Custom Category Name',
                            textCapitalization: TextCapitalization.words,
                            validator: (v) {
                              if (_selectedCategoryId == _otherSentinel &&
                                  (v == null || v.trim().isEmpty)) {
                                return 'Please enter a category name';
                              }
                              return null;
                            },
                          ),
                        ],
                      ],
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: _brandController,
                              enabled: !_isSaving,
                              labelText: l10n.brandLabel,
                              textCapitalization: TextCapitalization.words,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: CustomTextField(
                              controller: _skuController,
                              enabled: !_isSaving,
                              labelText: l10n.skuLabel,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Pricing
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: _costPriceController,
                              enabled: !_isSaving,
                              labelText: l10n.costPriceLabel,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[\d.]'),
                                ),
                              ],
                              validator: (v) {
                                final parsed = double.tryParse(v ?? '');
                                if (parsed == null || parsed < 0) {
                                  return l10n.priceValidation;
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: CustomTextField(
                              controller: _sellingPriceController,
                              enabled: !_isSaving,
                              labelText: l10n.sellingPriceLabel,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[\d.]'),
                                ),
                              ],
                              validator: (v) {
                                final parsed = double.tryParse(v ?? '');
                                if (parsed == null || parsed < 0) {
                                  return l10n.priceValidation;
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Stock & Unit
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: _quantityController,
                              enabled: !_isSaving,
                              labelText: l10n.quantityLabel,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              validator: (v) {
                                final parsed = double.tryParse(v ?? '');
                                if (parsed == null || parsed < 0) {
                                  return l10n.quantityValidation;
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: CustomTextField(
                              controller: _minStockController,
                              enabled: !_isSaving,
                              labelText: l10n.minStockLabel,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Suggested Units from ShopTypeConfig
                      Text(
                        l10n.unitLabel,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          ...template.suggestedUnits.map((unit) {
                            return ChoiceChip(
                              selected: _selectedUnit == unit,
                              label: Text(unit),
                              onSelected: _isSaving
                                  ? null
                                  : (_) => setState(() => _selectedUnit = unit),
                            );
                          }),
                          ChoiceChip(
                            selected: _selectedUnit == _otherSentinel,
                            label: const Text('Other'),
                            onSelected: _isSaving
                                ? null
                                : (_) => setState(
                                      () => _selectedUnit = _otherSentinel,
                                    ),
                          ),
                        ],
                      ),
                      if (_selectedUnit == _otherSentinel) ...[
                        const SizedBox(height: AppSpacing.md),
                        CustomTextField(
                          controller: _customUnitController,
                          enabled: !_isSaving,
                          labelText: 'Custom Unit (e.g. dozen, tray, sack)',
                          validator: (v) {
                            if (_selectedUnit == _otherSentinel &&
                                (v == null || v.trim().isEmpty)) {
                              return 'Please enter a unit of measurement';
                            }
                            return null;
                          },
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),

                      // Barcode & Scan
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: _barcodeController,
                              enabled: !_isSaving,
                              labelText: l10n.barcodeLabel,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          IconButton.filledTonal(
                            onPressed: _isSaving ? null : _scanBarcode,
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.surfaceLightPurple,
                              foregroundColor: AppColors.primaryPurple,
                              minimumSize: const Size(52, 52),
                            ),
                            icon: const Icon(Icons.qr_code_scanner_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Expiry Date
                      OutlinedButton.icon(
                        onPressed: _isSaving ? null : _pickExpiryDate,
                        icon:
                            const Icon(Icons.calendar_today_outlined, size: 18),
                        label: Text(
                          _expiryDate == null
                              ? l10n.expiryDateLabel
                              : '${l10n.expiryDateLabel}: ${DateTimeUtils.formatAddisAbaba(_expiryDate!, pattern: 'MMM d, yyyy')}',
                        ),
                      ),

                      // Dynamic Shop-Type Attributes
                      if (_attributeControllers.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xl),
                        SectionHeader(
                          title:
                              '${activeShop?.shopType.englishName ?? 'Shop'} Attributes',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ..._attributeControllers.entries.map((entry) {
                          return Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.md),
                            child: CustomTextField(
                              controller: entry.value,
                              enabled: !_isSaving,
                              labelText: entry.key,
                            ),
                          );
                        }),
                      ],

                      // Variants
                      const SizedBox(height: AppSpacing.md),
                      SectionHeader(
                        title: l10n.variantsLabel,
                        actionLabel: '+ ${l10n.addVariant}',
                        onActionTap: _isSaving ? null : _addVariantDialog,
                      ),
                      if (_variants.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: _variants.map((v) {
                            return Chip(
                              label: Text('${v.name} (${v.quantity})'),
                              onDeleted: _isSaving
                                  ? null
                                  : () => setState(() => _variants.remove(v)),
                            );
                          }).toList(),
                        ),
                      ],

                      if (_errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(color: AppColors.criticalRed),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xxl),
                      PrimaryButton(
                        label: l10n.saveProduct,
                        isLoading: _isSaving,
                        onPressed: _isSaving ? null : _saveProduct,
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
