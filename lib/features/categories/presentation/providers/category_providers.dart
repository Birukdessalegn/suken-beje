import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/features/categories/data/repositories/api_category_repository.dart';
import 'package:suken_beje/features/categories/domain/entities/shop_category.dart';
import 'package:suken_beje/features/categories/domain/repositories/category_repository.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return ApiCategoryRepository(ref.watch(apiClientProvider));
});

/// Real-time stream of categories for the currently active shop.
final shopCategoriesProvider = StreamProvider<List<ShopCategory>>((ref) {
  final shop = ref.watch(activeShopProvider);
  if (shop == null) return Stream.value(const []);
  return ref.watch(categoryRepositoryProvider).watchCategories(shop.id);
});
