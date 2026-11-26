import 'package:equatable/equatable.dart';

/// Product variant (e.g., Size: L, Color: Black) with optional price & stock overrides.
class ProductVariant extends Equatable {
  const ProductVariant({
    required this.id,
    required this.name,
    this.sellingPriceMinor,
    this.quantity = 0,
    this.sku,
  });

  final String id;
  final String name;
  final int? sellingPriceMinor;
  final double quantity;
  final String? sku;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name.trim(),
        if (sellingPriceMinor != null) 'sellingPriceMinor': sellingPriceMinor,
        'quantity': quantity,
        if (sku != null && sku!.trim().isNotEmpty) 'sku': sku!.trim(),
      };

  factory ProductVariant.fromMap(Map<String, dynamic> map) {
    return ProductVariant(
      id: (map['id'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      sellingPriceMinor: (map['sellingPriceMinor'] as num?)?.toInt(),
      quantity: (map['quantity'] as num?)?.toDouble() ?? 0,
      sku: map['sku'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, sellingPriceMinor, quantity, sku];
}

/// Domain entity representing an inventory product in a Suken Beje shop.
class Product extends Equatable {
  const Product({
    required this.id,
    required this.shopId,
    required this.name,
    this.sku,
    required this.categoryId,
    required this.categoryName,
    this.brand,
    required this.costPriceMinor,
    required this.sellingPriceMinor,
    required this.quantity,
    required this.minStock,
    required this.unit,
    this.imageUrl,
    this.barcode,
    this.variants = const [],
    this.attributes = const {},
    this.expiryDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String shopId;
  final String name;
  final String? sku;
  final String categoryId;
  final String categoryName;
  final String? brand;

  /// Stored in integer minor units (100 cents = 1 ETB).
  final int costPriceMinor;
  final int sellingPriceMinor;

  /// Supports decimal quantities for weight/volume items (e.g. 1.5 kg).
  final double quantity;
  final double minStock;
  final String unit;

  final String? imageUrl;
  final String? barcode;
  final List<ProductVariant> variants;
  final Map<String, String> attributes;
  final DateTime? expiryDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isOutOfStock => quantity <= 0;
  bool get isLowStock => quantity <= minStock;
  int get unitProfitMinor => sellingPriceMinor - costPriceMinor;
  int get totalSellingValueMinor => (sellingPriceMinor * quantity).round();
  int get totalCostValueMinor => (costPriceMinor * quantity).round();

  @override
  List<Object?> get props => [
        id,
        shopId,
        name,
        sku,
        categoryId,
        categoryName,
        brand,
        costPriceMinor,
        sellingPriceMinor,
        quantity,
        minStock,
        unit,
        imageUrl,
        barcode,
        variants,
        attributes,
        expiryDate,
        createdAt,
        updatedAt,
      ];
}
