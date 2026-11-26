import 'package:suken_beje/features/categories/data/datasources/firestore_category_datasource.dart';
import 'package:suken_beje/features/categories/domain/entities/shop_category.dart';
import 'package:suken_beje/features/categories/domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._dataSource);

  final FirestoreCategoryDataSource _dataSource;

  @override
  Stream<List<ShopCategory>> watchCategories(String shopId) =>
      _dataSource.watchCategories(shopId);

  @override
  Future<ShopCategory> createCategory({
    required String shopId,
    required String name,
    int sortOrder = 0,
  }) {
    return _dataSource.createCategory(
      shopId: shopId,
      name: name,
      sortOrder: sortOrder,
    );
  }

  @override
  Future<void> updateCategory({
    required String shopId,
    required String categoryId,
    required String name,
  }) {
    return _dataSource.updateCategory(
      shopId: shopId,
      categoryId: categoryId,
      name: name,
    );
  }

  @override
  Future<void> deleteCategory({
    required String shopId,
    required String categoryId,
  }) {
    return _dataSource.deleteCategory(
      shopId: shopId,
      categoryId: categoryId,
    );
  }
}
