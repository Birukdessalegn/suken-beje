import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/theme/app_theme.dart';
import 'package:suken_beje/features/authentication/domain/entities/app_user.dart';
import 'package:suken_beje/features/authentication/domain/repositories/auth_repository.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/authentication/presentation/screens/login_screen.dart';
import 'package:suken_beje/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:suken_beje/features/onboarding/presentation/screens/shop_setup_screen.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop_type.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late SharedPreferences prefs;
  late MockAuthRepository mockAuthRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    mockAuthRepo = MockAuthRepository();
    when(() => mockAuthRepo.authStateChanges())
        .thenAnswer((_) => const Stream.empty());
    when(() => mockAuthRepo.currentUid).thenReturn('user-1');
  });

  Widget buildTestApp(Widget child, {List<Override> overrides = const []}) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(mockAuthRepo),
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

  testWidgets('LoginScreen renders +251 prefix and validates phone input',
      (tester) async {
    await tester.pumpWidget(buildTestApp(const LoginScreen()));
    await tester.pumpAndSettle();

    expect(find.textContaining('+251'), findsOneWidget);
    expect(find.text('Continue with Email OTP'), findsOneWidget);

    await tester.tap(find.text('Send Verification Code'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your phone number'), findsOneWidget);
  });

  testWidgets('ShopSetupScreen renders all 8 shop types and validates name',
      (tester) async {
    await tester.pumpWidget(buildTestApp(const ShopSetupScreen()));
    await tester.pumpAndSettle();

    for (final type in ShopType.values) {
      expect(find.text(type.englishName), findsOneWidget);
    }

    await tester.ensureVisible(find.text('Create My Shop'));
    await tester.tap(find.text('Create My Shop'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your shop name'), findsOneWidget);
  });

  testWidgets('DashboardScreen displays sample metrics and shop greeting',
      (tester) async {
    final now = DateTime.now().toUtc();
    final testUser = AppUser(
      uid: 'user-1',
      fullName: 'Abebe Kebede',
      createdAt: now,
      updatedAt: now,
    );
    final testShop = Shop(
      id: 'shop-1',
      name: 'Abebe Cosmetics',
      shopType: ShopType.cosmetics,
      ownerId: 'user-1',
      defaultLowStockThreshold: 5,
      createdAt: now,
      updatedAt: now,
    );

    await tester.pumpWidget(
      buildTestApp(
        const DashboardScreen(),
        overrides: [
          currentUserProfileProvider.overrideWith((ref) async => testUser),
          userShopsProvider.overrideWith((ref) async => [testShop]),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Abebe Cosmetics'), findsOneWidget);
    expect(find.textContaining('Hello, Abebe'), findsOneWidget);
    expect(find.text("Today's Sales"), findsOneWidget);
    expect(find.text('Net Profit'), findsOneWidget);
    expect(find.text('Products Sold'), findsOneWidget);
    expect(find.text('Stock Value'), findsOneWidget);
  });

  testWidgets('DashboardScreen renders cleanly on compact 360x640 phone',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime.now().toUtc();
    final testUser = AppUser(
      uid: 'user-1',
      fullName: 'Abebe Kebede',
      createdAt: now,
      updatedAt: now,
    );
    final testShop = Shop(
      id: 'shop-1',
      name: 'Bagora Royal Boutique',
      shopType: ShopType.clothing,
      ownerId: 'user-1',
      defaultLowStockThreshold: 5,
      createdAt: now,
      updatedAt: now,
    );

    await tester.pumpWidget(
      buildTestApp(
        const DashboardScreen(),
        overrides: [
          currentUserProfileProvider.overrideWith((ref) async => testUser),
          userShopsProvider.overrideWith((ref) async => [testShop]),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bagora Royal Boutique'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
