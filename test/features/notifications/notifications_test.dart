import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/theme/app_theme.dart';
import 'package:suken_beje/features/authentication/domain/entities/app_user.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:suken_beje/features/inventory/domain/entities/product.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:suken_beje/features/notifications/presentation/widgets/notifications_sheet.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop_type.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/features/sync/data/repositories/outbox_repository.dart';
import 'package:suken_beje/features/sync/data/services/offline_sync_service.dart';
import 'package:suken_beje/features/sync/presentation/providers/sync_providers.dart';
import 'package:suken_beje/features/team/presentation/providers/team_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';

void main() {
  testWidgets('NotificationsSheet shows stock alerts and marks all read',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().toUtc();

    final products = [
      Product(
        id: 'p1',
        shopId: 's1',
        name: 'Sugar',
        categoryId: 'c1',
        categoryName: 'Groceries',
        costPriceMinor: 5000,
        sellingPriceMinor: 7000,
        quantity: 0,
        minStock: 5,
        unit: 'kg',
        createdAt: now,
        updatedAt: now,
      ),
      Product(
        id: 'p2',
        shopId: 's1',
        name: 'Oil',
        categoryId: 'c1',
        categoryName: 'Groceries',
        costPriceMinor: 10000,
        sellingPriceMinor: 12000,
        quantity: 2,
        minStock: 5,
        unit: 'L',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        shopProductsProvider.overrideWith((_) => Stream.value(products)),
        userPendingInvitationsProvider.overrideWith((_) => Stream.value(const [])),
        syncControllerProvider.overrideWith(
          (_) => SyncController(
            outbox: OutboxRepository(prefs),
            syncService: OfflineSyncService(),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: NotificationsSheet()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Out of Stock: Sugar'), findsOneWidget);
    expect(find.text('Low Stock: Oil'), findsOneWidget);
    expect(container.read(unreadNotificationCountProvider), 2);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(container.read(unreadNotificationCountProvider), 0);
  });

  testWidgets('DashboardScreen bell opens NotificationsSheet with badge',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().toUtc();

    final testUser = AppUser(
      uid: 'u1',
      fullName: 'Biruk Owner',
      createdAt: now,
      updatedAt: now,
    );
    final testShop = Shop(
      id: 's1',
      name: 'Bagora',
      shopType: ShopType.clothing,
      ownerId: 'u1',
      defaultLowStockThreshold: 5,
      createdAt: now,
      updatedAt: now,
    );
    final products = [
      Product(
        id: 'p2',
        shopId: 's1',
        name: 'Oil',
        categoryId: 'c1',
        categoryName: 'Groceries',
        costPriceMinor: 10000,
        sellingPriceMinor: 12000,
        quantity: 2,
        minStock: 5,
        unit: 'L',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          currentUserProfileProvider.overrideWith((_) async => testUser),
          userShopsProvider.overrideWith((_) async => [testShop]),
          shopProductsProvider.overrideWith((_) => Stream.value(products)),
          userPendingInvitationsProvider
              .overrideWith((_) => Stream.value(const [])),
          syncControllerProvider.overrideWith(
            (_) => SyncController(
              outbox: OutboxRepository(prefs),
              syncService: OfflineSyncService(),
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const DashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Low Stock: Oil'), findsOneWidget);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all read'), findsNothing);
  });
}
