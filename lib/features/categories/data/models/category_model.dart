import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/features/categories/domain/entities/shop_category.dart';

class ShopCategoryModel extends ShopCategory {
  const ShopCategoryModel({
    required super.id,
    required super.shopId,
    required super.name,
    super.sortOrder,
    super.isDefault,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ShopCategoryModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String shopId,
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    return ShopCategoryModel(
      id: doc.id,
      shopId: shopId,
      name: (data['name'] as String?) ?? '',
      sortOrder: (data['sortOrder'] as num?)?.toInt() ?? 0,
      isDefault: (data['isDefault'] as bool?) ?? false,
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore({bool isNew = false}) {
    return {
      'name': name.trim(),
      'sortOrder': sortOrder,
      'isDefault': isDefault,
      if (isNew) 'createdAt': Timestamp.fromDate(createdAt.toUtc()),
      'updatedAt': Timestamp.fromDate(updatedAt.toUtc()),
    };
  }

  static DateTime _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate().toUtc();
    return DateTime.now().toUtc();
  }
}
