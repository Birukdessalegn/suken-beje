import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/features/categories/data/datasources/firestore_category_datasource.dart';
import 'package:suken_beje/features/categories/data/repositories/category_repository_impl.dart';
import 'package:suken_beje/features/categories/domain/entities/shop_category.dart';
import 'package:suken_beje/features/categories/domain/repositories/category_repository.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';

final firestoreCategoryDataSourceProvider =
    Provider<FirestoreCategoryDataSource>((ref) {
  return FirestoreCategoryDataSource();
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepositoryImpl(ref.watch(firestoreCategoryDataSourceProvider));
});

/// Real-time stream of categories for the currently active shop.
final shopCategoriesProvider = StreamProvider<List<ShopCategory>>((ref) {
  final shop = ref.watch(activeShopProvider);
  if (shop == null) return Stream.value(const []);
  return ref.watch(categoryRepositoryProvider).watchCategories(shop.id);
});
