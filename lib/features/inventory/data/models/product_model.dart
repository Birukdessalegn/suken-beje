import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.shopId,
    required super.name,
    super.sku,
    required super.categoryId,
    required super.categoryName,
    super.brand,
    required super.costPriceMinor,
    required super.sellingPriceMinor,
    required super.quantity,
    required super.minStock,
    required super.unit,
    super.imageUrl,
    super.barcode,
    super.variants,
    super.attributes,
    super.expiryDate,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      shopId: product.shopId,
      name: product.name,
      sku: product.sku,
      categoryId: product.categoryId,
      categoryName: product.categoryName,
      brand: product.brand,
      costPriceMinor: product.costPriceMinor,
      sellingPriceMinor: product.sellingPriceMinor,
      quantity: product.quantity,
      minStock: product.minStock,
      unit: product.unit,
      imageUrl: product.imageUrl,
      barcode: product.barcode,
      variants: product.variants,
      attributes: product.attributes,
      expiryDate: product.expiryDate,
      createdAt: product.createdAt,
      updatedAt: product.updatedAt,
    );
  }

  factory ProductModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String shopId,
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawVariants = (data['variants'] as List<dynamic>?) ?? const [];
    final rawAttributes =
        (data['attributes'] as Map<String, dynamic>?) ?? const {};

    return ProductModel(
      id: doc.id,
      shopId: shopId,
      name: (data['name'] as String?) ?? '',
      sku: data['sku'] as String?,
      categoryId: (data['categoryId'] as String?) ?? '',
      categoryName: (data['categoryName'] as String?) ?? '',
      brand: data['brand'] as String?,
      costPriceMinor: (data['costPriceMinor'] as num?)?.toInt() ?? 0,
      sellingPriceMinor: (data['sellingPriceMinor'] as num?)?.toInt() ?? 0,
      quantity: (data['quantity'] as num?)?.toDouble() ?? 0,
      minStock: (data['minStock'] as num?)?.toDouble() ?? 5,
      unit: (data['unit'] as String?) ?? 'pcs',
      imageUrl: data['imageUrl'] as String?,
      barcode: data['barcode'] as String?,
      variants: rawVariants
          .whereType<Map<String, dynamic>>()
          .map(ProductVariant.fromMap)
          .toList(),
      attributes: rawAttributes.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
      expiryDate: _parseNullableTimestamp(data['expiryDate']),
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore({bool isNew = false}) {
    return {
      'name': name.trim(),
      if (sku != null && sku!.trim().isNotEmpty) 'sku': sku!.trim(),
      'categoryId': categoryId,
      'categoryName': categoryName,
      if (brand != null && brand!.trim().isNotEmpty) 'brand': brand!.trim(),
      'costPriceMinor': costPriceMinor,
      'sellingPriceMinor': sellingPriceMinor,
      'quantity': quantity,
      'minStock': minStock,
      'unit': unit.trim(),
      if (imageUrl != null && imageUrl!.isNotEmpty) 'imageUrl': imageUrl,
      if (barcode != null && barcode!.trim().isNotEmpty)
        'barcode': barcode!.trim(),
      'variants': variants.map((v) => v.toMap()).toList(),
      'attributes': attributes,
      if (expiryDate != null)
        'expiryDate': Timestamp.fromDate(expiryDate!.toUtc()),
      if (isNew) 'createdAt': Timestamp.fromDate(createdAt.toUtc()),
      'updatedAt': Timestamp.fromDate(updatedAt.toUtc()),
    };
  }

  static DateTime _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate().toUtc();
    return DateTime.now().toUtc();
  }

  static DateTime? _parseNullableTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate().toUtc();
    return null;
  }
}
