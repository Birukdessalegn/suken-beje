import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop_type.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';
import 'package:suken_beje/shared/widgets/app_text_fields.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';

class ShopSetupScreen extends ConsumerStatefulWidget {
  const ShopSetupScreen({
    super.key,
    this.isAddingAdditionalShop = false,
  });

  final bool isAddingAdditionalShop;

  @override
  ConsumerState<ShopSetupScreen> createState() => _ShopSetupScreenState();
}

class _ShopSetupScreenState extends ConsumerState<ShopSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopNameController = TextEditingController();
  final _addressController = TextEditingController();
  ShopType _selectedType = ShopType.cosmetics;
  bool _isCreating = false;
  String? _errorMessage;

  @override
  void dispose() {
    _shopNameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _createShop() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = ref.read(authRepositoryProvider).currentUid;
    if (uid == null) {
      context.go(AppRoutes.login);
      return;
    }

    setState(() {
      _isCreating = true;
      _errorMessage = null;
    });

    try {
      final shop = await ref.read(shopRepositoryProvider).createShop(
            ownerId: uid,
            name: _shopNameController.text.trim(),
            shopType: _selectedType,
            address: _addressController.text.trim().isEmpty
                ? null
                : _addressController.text.trim(),
          );
      await ref.read(activeShopIdProvider.notifier).selectShop(shop.id);
      ref.invalidate(userShopsProvider);
      ref.invalidate(currentUserProfileProvider);
      if (!mounted) return;
      context.go(AppRoutes.dashboard);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isCreating = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: widget.isAddingAdditionalShop
          ? AppBar(title: Text(l10n.addNewShop))
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: ResponsiveContainer(
            maxWidth: 560,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!widget.isAddingAdditionalShop) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: const LinearProgressIndicator(
                        value: 1.0,
                        minHeight: 6,
                        backgroundColor: AppColors.surfaceLightPurple,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                  Text(
                    l10n.onboardingShopTitle,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.onboardingShopSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // 2-column Shop Type Selection Grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: ShopType.values.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: AppSpacing.md,
                      crossAxisSpacing: AppSpacing.md,
                      childAspectRatio: 2.35,
                    ),
                    itemBuilder: (context, index) {
                      final type = ShopType.values[index];
                      final isSelected = type == _selectedType;
                      return InkWell(
                        onTap: _isCreating
                            ? null
                            : () => setState(() => _selectedType = type),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: AnimatedScale(
                          scale: isSelected ? 1.0 : 0.99,
                          duration: const Duration(milliseconds: 160),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.surfaceLightPurple
                                  : AppColors.surfaceWhite,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.lg),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryPurple
                                    : AppColors.borderLight,
                                width: isSelected ? 2 : 1,
                              ),
                              boxShadow: isSelected ? AppShadows.card : null,
                            ),
                            child: Row(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryPurple
                                        : AppColors.surfaceLightPurple,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: Icon(
                                    type.icon,
                                    size: 20,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.primaryPurple,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    type.localizedName(localeCode),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: AppColors.textDarkNavy,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // Shop Details Card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: AppShadows.card,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Optional Shop Logo Picker Card
                        InkWell(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.comingSoonMilestone),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundWhite,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLightPurple,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: Icon(
                                    _selectedType.icon,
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
                                        l10n.optionalShopLogo,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13.5,
                                          color: AppColors.textDarkNavy,
                                        ),
                                      ),
                                      Text(
                                        l10n.uploadLogoHint,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.add_photo_alternate_outlined,
                                  color: AppColors.primaryPurple,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        CustomTextField(
                          controller: _shopNameController,
                          enabled: !_isCreating,
                          labelText: l10n.shopNameLabel,
                          hintText: l10n.shopNameHint,
                          prefixIcon: Icons.storefront_outlined,
                          textCapitalization: TextCapitalization.words,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.shopNameValidation;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        CustomTextField(
                          controller: _addressController,
                          enabled: !_isCreating,
                          labelText: l10n.shopAddressLabel,
                          hintText: l10n.shopAddressHint,
                          prefixIcon: Icons.location_on_outlined,
                          textCapitalization: TextCapitalization.words,
                        ),
                      ],
                    ),
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.criticalRedBg,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: AppColors.criticalRed),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xxl),
                  PrimaryButton(
                    label: l10n.createShopButton,
                    isLoading: _isCreating,
                    onPressed: _isCreating ? null : _createShop,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
