import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/theme/app_theme.dart';
import 'package:suken_beje/features/categories/domain/entities/shop_category.dart';
import 'package:suken_beje/features/categories/presentation/providers/category_providers.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/features/inventory/presentation/screens/inventory_screen.dart';
import 'package:suken_beje/features/inventory/presentation/screens/product_form_screen.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop_type.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';

void main() {
  final now = DateTime.now().toUtc();
  final sampleProducts = [
    Product(
      id: 'p1',
      shopId: 's1',
      name: 'Teff Flour',
      sku: 'TF-001',
      categoryId: 'c1',
      categoryName: 'Grains & Flour',
      brand: 'Shewa',
      costPriceMinor: 10000,
      sellingPriceMinor: 13000,
      quantity: 2.5,
      minStock: 5.0,
      unit: 'kg',
      barcode: '1234567890',
      createdAt: now,
      updatedAt: now,
    ),
    Product(
      id: 'p2',
      shopId: 's1',
      name: 'Sunflower Oil',
      sku: 'SO-002',
      categoryId: 'c2',
      categoryName: 'Beverages',
      costPriceMinor: 20000,
      sellingPriceMinor: 25000,
      quantity: 12,
      minStock: 4,
      unit: 'liter',
      barcode: '999888777',
      createdAt: now,
      updatedAt: now,
    ),
  ];

  group('Product & Inventory Filtering Unit Tests', () {
    test('calculates decimal stock values and low-stock status', () {
      final teff = sampleProducts.first;
      expect(teff.isLowStock, isTrue);
      expect(teff.isOutOfStock, isFalse);
      expect(teff.unitProfitMinor, 3000);
      expect(teff.totalSellingValueMinor, 32500);
    });

    test('filterProducts filters by query, category, and lowStockOnly', () {
      expect(
        filterProducts(
          products: sampleProducts,
          query: '123456',
          categoryId: null,
          lowStockOnly: false,
        ).map((p) => p.id),
        ['p1'],
      );

      expect(
        filterProducts(
          products: sampleProducts,
          query: '',
          categoryId: 'c2',
          lowStockOnly: false,
        ).map((p) => p.id),
        ['p2'],
      );

      expect(
        filterProducts(
          products: sampleProducts,
          query: '',
          categoryId: null,
          lowStockOnly: true,
        ).map((p) => p.id),
        ['p1'],
      );
    });
  });

  group('Inventory Widget Tests', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    Widget buildApp(Widget child, {List<Override> overrides = const []}) {
      return ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          ...overrides,
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: child,
        ),
      );
    }

    testWidgets('InventoryScreen hides cost prices for Sales Person role',
        (tester) async {
      await tester.pumpWidget(
        buildApp(
          const InventoryScreen(),
          overrides: [
            shopProductsProvider.overrideWith(
              (ref) => Stream.value(sampleProducts),
            ),
            shopCategoriesProvider.overrideWith(
              (ref) => Stream.value(const <ShopCategory>[]),
            ),
            canViewCostPriceProvider.overrideWithValue(false),
            canManageInventoryProvider.overrideWithValue(false),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Teff Flour'), findsOneWidget);
      expect(find.text('Sunflower Oil'), findsOneWidget);
      expect(find.textContaining('Cost:'), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('InventoryScreen shows cost prices for Owner role',
        (tester) async {
      await tester.pumpWidget(
        buildApp(
          const InventoryScreen(),
          overrides: [
            shopProductsProvider.overrideWith(
              (ref) => Stream.value(sampleProducts),
            ),
            shopCategoriesProvider.overrideWith(
              (ref) => Stream.value(const <ShopCategory>[]),
            ),
            canViewCostPriceProvider.overrideWithValue(true),
            canManageInventoryProvider.overrideWithValue(true),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Cost:'), findsNWidgets(2));
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('ProductFormScreen validates product name and shows shop units',
        (tester) async {
      final groceryShop = Shop(
        id: 's1',
        name: 'Merkato Grocery',
        shopType: ShopType.grocery,
        ownerId: 'u1',
        defaultLowStockThreshold: 10,
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        buildApp(
          const ProductFormScreen(),
          overrides: [
            activeShopProvider.overrideWithValue(groceryShop),
            shopCategoriesProvider.overrideWith(
              (ref) => Stream.value(const <ShopCategory>[]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('kg'), findsOneWidget);
      expect(find.text('quintal'), findsOneWidget);

      await tester.ensureVisible(find.text('Save Product'));
      await tester.tap(find.text('Save Product'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a product name'), findsOneWidget);
    });
  });
}
