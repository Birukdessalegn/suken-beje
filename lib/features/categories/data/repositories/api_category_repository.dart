import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/features/categories/domain/entities/shop_category.dart';
import 'package:suken_beje/features/categories/domain/repositories/category_repository.dart';

class ApiCategoryRepository implements CategoryRepository {
  ApiCategoryRepository(this._api);

  final ApiClient _api;

  @override
  Stream<List<ShopCategory>> watchCategories(String shopId) {
    return _api.watchTopic('categories_$shopId', () async {
      if (_api.token == null) return const <ShopCategory>[];
      final list = await _api.get('/shops/$shopId/categories') as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map((json) => _fromJson(json, shopId))
          .toList();
    });
  }

  @override
  Future<ShopCategory> createCategory({
    required String shopId,
    required String name,
    int sortOrder = 0,
  }) async {
    final data = await _api.post(
      '/shops/$shopId/categories',
      body: {'name': name.trim(), 'sortOrder': sortOrder},
    ) as Map<String, dynamic>;
    _api.notifyChanged('categories_$shopId');
    return _fromJson(data, shopId);
  }

  @override
  Future<void> updateCategory({
    required String shopId,
    required String categoryId,
    required String name,
  }) async {
    await _api.put(
      '/shops/$shopId/categories/$categoryId',
      body: {'name': name.trim()},
    );
    _api.notifyChanged('categories_$shopId');
  }

  @override
  Future<void> deleteCategory({
    required String shopId,
    required String categoryId,
  }) async {
    await _api.delete('/shops/$shopId/categories/$categoryId');
    _api.notifyChanged('categories_$shopId');
  }

  ShopCategory _fromJson(Map<String, dynamic> json, String shopId) {
    final createdAt =
        DateTime.tryParse(json['created_at'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    final updatedAt =
        DateTime.tryParse(json['updated_at'] as String? ?? '')?.toUtc() ??
            createdAt;
    return ShopCategory(
      id: json['id'] as String,
      shopId: shopId,
      name: (json['name'] as String?) ?? '',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
