import 'package:flutter/material.dart';

/// Supported shop business types in Suken Beje.
enum ShopType {
  cosmetics('cosmetics', 'Cosmetics', 'ኮስሞቲክስ', Icons.face_retouching_natural_rounded),
  clothing('clothing', 'Clothing', 'ልብስ ቤት', Icons.checkroom_rounded),
  grocery('grocery', 'Grocery', 'ግሮሰሪ / ሸቀጣሸቀጥ', Icons.local_grocery_store_rounded),
  electronics('electronics', 'Electronics', 'ኤሌክትሮኒክስ', Icons.devices_rounded),
  hardware('hardware', 'Hardware', 'ሃርድዌር', Icons.handyman_rounded),
  pharmacy('pharmacy', 'Pharmacy', 'ፋርማሲ', Icons.local_pharmacy_rounded),
  furniture('furniture', 'Furniture', 'የቤት ዕቃዎች', Icons.chair_rounded),
  other('other', 'Other', 'ሌላ', Icons.store_rounded);

  const ShopType(this.value, this.englishName, this.amharicName, this.icon);

  final String value;
  final String englishName;
  final String amharicName;
  final IconData icon;

  String localizedName(String localeCode) =>
      localeCode == 'am' ? amharicName : englishName;

  static ShopType fromString(String value) {
    return ShopType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => ShopType.other,
    );
  }
}

/// Configurable template defining categories, units, attributes,
/// dashboard widgets, and default low-stock settings per [ShopType].
class ShopTypeTemplate {
  const ShopTypeTemplate({
    required this.shopType,
    required this.defaultCategories,
    required this.suggestedUnits,
    required this.relevantAttributes,
    required this.dashboardWidgets,
    required this.defaultLowStockThreshold,
  });

  final ShopType shopType;
  final List<String> defaultCategories;
  final List<String> suggestedUnits;
  final List<String> relevantAttributes;
  final List<String> dashboardWidgets;
  final int defaultLowStockThreshold;
}

/// Registry of configurable templates for all supported shop types.
abstract final class ShopTypeConfig {
  static const Map<ShopType, ShopTypeTemplate> _templates = {
    ShopType.cosmetics: ShopTypeTemplate(
      shopType: ShopType.cosmetics,
      defaultCategories: ['Skincare', 'Haircare', 'Makeup', 'Perfumes', 'Body Care'],
      suggestedUnits: ['pcs', 'bottle', 'ml', 'pack', 'set'],
      relevantAttributes: ['Brand', 'Shade / Tone', 'Volume', 'Expiry Date'],
      dashboardWidgets: ['today_sales', 'net_profit', 'top_brands', 'expiring_soon'],
      defaultLowStockThreshold: 5,
    ),
    ShopType.clothing: ShopTypeTemplate(
      shopType: ShopType.clothing,
      defaultCategories: ['Men', 'Women', 'Kids', 'Shoes', 'Accessories'],
      suggestedUnits: ['pcs', 'pair', 'dozen', 'set'],
      relevantAttributes: ['Size', 'Color', 'Material', 'Season'],
      dashboardWidgets: ['today_sales', 'net_profit', 'size_stock', 'best_sellers'],
      defaultLowStockThreshold: 4,
    ),
    ShopType.grocery: ShopTypeTemplate(
      shopType: ShopType.grocery,
      defaultCategories: ['Grains & Flour', 'Beverages', 'Dairy', 'Spices', 'Household'],
      suggestedUnits: ['kg', 'g', 'liter', 'pcs', 'pack', 'quintal'],
      relevantAttributes: ['Weight / Volume', 'Expiry Date', 'Origin'],
      dashboardWidgets: ['today_sales', 'net_profit', 'low_stock', 'fast_moving'],
      defaultLowStockThreshold: 10,
    ),
    ShopType.electronics: ShopTypeTemplate(
      shopType: ShopType.electronics,
      defaultCategories: ['Phones & Tablets', 'Accessories', 'Audio', 'Cables & Chargers', 'Appliances'],
      suggestedUnits: ['pcs', 'box', 'set'],
      relevantAttributes: ['Brand', 'Model', 'Warranty (Months)', 'Serial / IMEI'],
      dashboardWidgets: ['today_sales', 'net_profit', 'stock_value', 'best_sellers'],
      defaultLowStockThreshold: 3,
    ),
    ShopType.hardware: ShopTypeTemplate(
      shopType: ShopType.hardware,
      defaultCategories: ['Tools', 'Plumbing', 'Electrical', 'Paint', 'Fasteners'],
      suggestedUnits: ['pcs', 'meter', 'kg', 'liter', 'box'],
      relevantAttributes: ['Material', 'Dimension / Gauge', 'Brand'],
      dashboardWidgets: ['today_sales', 'net_profit', 'low_stock', 'stock_value'],
      defaultLowStockThreshold: 8,
    ),
    ShopType.pharmacy: ShopTypeTemplate(
      shopType: ShopType.pharmacy,
      defaultCategories: ['Prescription', 'OTC Medicine', 'Vitamins', 'First Aid', 'Personal Care'],
      suggestedUnits: ['strip', 'box', 'bottle', 'pcs', 'tube'],
      relevantAttributes: ['Batch Number', 'Expiry Date', 'Dosage', 'Manufacturer'],
      dashboardWidgets: ['today_sales', 'net_profit', 'expiring_soon', 'low_stock'],
      defaultLowStockThreshold: 10,
    ),
    ShopType.furniture: ShopTypeTemplate(
      shopType: ShopType.furniture,
      defaultCategories: ['Living Room', 'Bedroom', 'Office', 'Dining', 'Decor'],
      suggestedUnits: ['pcs', 'set'],
      relevantAttributes: ['Material', 'Color', 'Dimensions'],
      dashboardWidgets: ['today_sales', 'net_profit', 'stock_value', 'recent_orders'],
      defaultLowStockThreshold: 2,
    ),
    ShopType.other: ShopTypeTemplate(
      shopType: ShopType.other,
      defaultCategories: ['General', 'Popular', 'New Arrivals'],
      suggestedUnits: ['pcs', 'kg', 'liter', 'pack', 'box'],
      relevantAttributes: ['Brand', 'Notes'],
      dashboardWidgets: ['today_sales', 'net_profit', 'products_sold', 'stock_value'],
      defaultLowStockThreshold: 5,
    ),
  };

  static ShopTypeTemplate getTemplate(ShopType type) {
    return _templates[type] ?? _templates[ShopType.other]!;
  }
}
