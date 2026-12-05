import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:suken_beje/core/theme/app_theme.dart';
import 'package:suken_beje/features/authentication/domain/repositories/auth_repository.dart';
import 'package:suken_beje/features/authentication/data/services/biometric_lock_service.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/authentication/presentation/providers/biometric_lock_provider.dart';
import 'package:suken_beje/features/authentication/presentation/widgets/biometric_lock_gate.dart';
import 'package:suken_beje/generated/app_localizations.dart';

class MockBiometricLockService extends Mock implements BiometricLockService {}

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('BiometricLockController Unit Tests', () {
    late SharedPreferences prefs;
    late MockBiometricLockService mockService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      mockService = MockBiometricLockService();
    });

    test('enables after verification, locks on background, and unlocks',
        () async {
      when(() => mockService.isSupported()).thenAnswer((_) async => true);
      when(() => mockService.authenticate(reason: any(named: 'reason')))
          .thenAnswer((_) async => true);

      final controller = BiometricLockController(
        prefs: prefs,
        service: mockService,
      );
      await controller.init();

      expect(controller.state.isSupported, isTrue);
      expect(controller.state.isEnabled, isFalse);

      final enabled = await controller.setEnabled(true);
      expect(enabled, isTrue);
      expect(controller.state.isEnabled, isTrue);
      expect(controller.state.isUnlocked, isTrue);

      controller.lockIfEnabled();
      expect(controller.state.shouldShowLock, isTrue);

      final unlocked = await controller.unlock();
      expect(unlocked, isTrue);
      expect(controller.state.shouldShowLock, isFalse);
    });

    test('does not lock when device does not support biometrics', () async {
      when(() => mockService.isSupported()).thenAnswer((_) async => false);

      final controller = BiometricLockController(
        prefs: prefs,
        service: mockService,
      );
      await controller.init();

      expect(controller.state.isSupported, isFalse);
      expect(controller.state.shouldShowLock, isFalse);
      expect(await controller.setEnabled(true), isFalse);
    });

    test('locks and persists biometric access when exiting the app', () async {
      when(() => mockService.isSupported()).thenAnswer((_) async => true);

      final controller = BiometricLockController(
        prefs: prefs,
        service: mockService,
      );
      await controller.init();

      final locked = await controller.lockForAppExit();

      expect(locked, isTrue);
      expect(controller.state.isEnabled, isTrue);
      expect(controller.state.shouldShowLock, isTrue);
      expect(prefs.getBool(BiometricLockController.storageKey), isTrue);
    });
  });

  group('BiometricLockGate Widget Tests', () {
    testWidgets('shows lock overlay when signed in and locked', (tester) async {
      SharedPreferences.setMockInitialValues({
        BiometricLockController.storageKey: true,
      });
      final prefs = await SharedPreferences.getInstance();
      final mockService = MockBiometricLockService();
      when(() => mockService.isSupported()).thenAnswer((_) async => true);
      when(() => mockService.authenticate(reason: any(named: 'reason')))
          .thenAnswer((_) async => false);

      final controller = BiometricLockController(
        prefs: prefs,
        service: mockService,
      );
      await controller.init();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) =>
                const Scaffold(body: Text('Shop Content')),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authStateProvider.overrideWith((_) => Stream.value('uid-1')),
            biometricLockProvider.overrideWith((_) => controller),
          ],
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
            builder: (context, child) => BiometricLockGate(
              router: router,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Suken Beje Locked'), findsOneWidget);
      expect(find.text('Unlock Now'), findsOneWidget);
      expect(find.text('Use email instead'), findsOneWidget);
    });

    testWidgets('email fallback signs out and routes to login', (tester) async {
      SharedPreferences.setMockInitialValues({
        BiometricLockController.storageKey: true,
        AppConstants.prefSelectedShopId: 'shop-1',
      });
      final prefs = await SharedPreferences.getInstance();
      final mockService = MockBiometricLockService();
      final mockAuthRepository = MockAuthRepository();
      when(() => mockService.isSupported()).thenAnswer((_) async => true);
      when(() => mockService.authenticate(reason: any(named: 'reason')))
          .thenAnswer((_) async => false);
      when(() => mockAuthRepository.signOut()).thenAnswer((_) async {});

      final controller = BiometricLockController(
        prefs: prefs,
        service: mockService,
      );
      await controller.init();
      final router = GoRouter(
        initialLocation: '/shop',
        routes: [
          GoRoute(
            path: '/shop',
            builder: (context, state) =>
                const Scaffold(body: Text('Shop page')),
          ),
          GoRoute(
            path: '/login',
            builder: (context, state) =>
                const Scaffold(body: Text('Login page')),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authStateProvider.overrideWith((_) => Stream.value('uid-1')),
            authRepositoryProvider.overrideWithValue(mockAuthRepository),
            biometricLockProvider.overrideWith((_) => controller),
          ],
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
            builder: (context, child) => BiometricLockGate(
              router: router,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use email instead'));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/login');
      expect(prefs.getString(AppConstants.prefSelectedShopId), isNull);
      verify(() => mockAuthRepository.signOut()).called(1);
    });
  });
}
