import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/features/categories/domain/entities/shop_category.dart';
import 'package:suken_beje/features/categories/presentation/providers/category_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';
import 'package:suken_beje/shared/widgets/state_widgets.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categoriesAsync = ref.watch(shopCategoriesProvider);
    final activeShop = ref.watch(activeShopProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.manageCategories)),
      floatingActionButton: activeShop == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () =>
                  _showCategoryDialog(context, ref, activeShop.id),
              backgroundColor: AppColors.primaryPurple,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.addCategory),
            ),
      body: categoriesAsync.when(
        loading: () => const LoadingIndicator(),
        error: (err, _) => ErrorStateWidget(
          message: err.toString(),
          onRetry: () => ref.invalidate(shopCategoriesProvider),
        ),
        data: (categories) {
          if (categories.isEmpty) {
            return EmptyStateWidget(
              title: l10n.manageCategories,
              subtitle: l10n.addCategory,
              icon: Icons.category_outlined,
            );
          }

          return ResponsiveContainer(
            maxWidth: 640,
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.xl),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final category = categories[index];
                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: AppShadows.card,
                  ),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLightPurple,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: const Icon(
                        Icons.label_outline_rounded,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                    title: Text(
                      category.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: activeShop == null
                              ? null
                              : () => _showCategoryDialog(
                                    context,
                                    ref,
                                    activeShop.id,
                                    existing: category,
                                  ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: AppColors.criticalRed,
                          ),
                          onPressed: activeShop == null
                              ? null
                              : () => ref
                                  .read(categoryRepositoryProvider)
                                  .deleteCategory(
                                    shopId: activeShop.id,
                                    categoryId: category.id,
                                  ),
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

  Future<void> _showCategoryDialog(
    BuildContext context,
    WidgetRef ref,
    String shopId, {
    ShopCategory? existing,
  }) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: existing?.name ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? l10n.addCategory : existing.name),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l10n.categoryNameLabel),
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

    if (saved == true && controller.text.trim().isNotEmpty) {
      final repo = ref.read(categoryRepositoryProvider);
      if (existing == null) {
        await repo.createCategory(
          shopId: shopId,
          name: controller.text.trim(),
        );
      } else {
        await repo.updateCategory(
          shopId: shopId,
          categoryId: existing.id,
          name: controller.text.trim(),
        );
      }
    }
    controller.dispose();
  }
}
