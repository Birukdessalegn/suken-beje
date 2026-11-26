import 'package:suken_beje/features/categories/domain/entities/shop_category.dart';

abstract interface class CategoryRepository {
  Stream<List<ShopCategory>> watchCategories(String shopId);
  Future<ShopCategory> createCategory({
    required String shopId,
    required String name,
    int sortOrder = 0,
  });
  Future<void> updateCategory({
    required String shopId,
    required String categoryId,
    required String name,
  });
  Future<void> deleteCategory({
    required String shopId,
    required String categoryId,
  });
}
