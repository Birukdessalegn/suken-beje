import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/theme/app_theme.dart';
import 'package:suken_beje/features/sync/data/repositories/outbox_repository.dart';
import 'package:suken_beje/features/sync/data/services/offline_sync_service.dart';
import 'package:suken_beje/features/sync/domain/entities/sync_operation.dart';
import 'package:suken_beje/features/sync/presentation/providers/sync_providers.dart';
import 'package:suken_beje/features/sync/presentation/widgets/sync_status_banner.dart';

class MockOfflineSyncService extends Mock implements OfflineSyncService {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      SyncOperation(
        id: 'fallback',
        shopId: 's1',
        type: SyncOperationType.saleCheckout,
        payload: const {},
        createdAt: DateTime(2026, 1, 1),
      ),
    );
  });

  group('OutboxRepository Unit Tests', () {
    late SharedPreferences prefs;
    late OutboxRepository outbox;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      outbox = OutboxRepository(prefs);
    });

    test('persists FIFO queue and deduplicates by id', () async {
      final op1 = SyncOperation(
        id: 'sale-1',
        shopId: 'shop-1',
        type: SyncOperationType.saleCheckout,
        payload: const {'receiptNumber': 'SB-1001'},
        createdAt: DateTime.utc(2026, 1, 1, 10),
      );
      final op2 = SyncOperation(
        id: 'adj-1',
        shopId: 'shop-1',
        type: SyncOperationType.stockAdjustment,
        payload: const {'productName': 'Sugar'},
        createdAt: DateTime.utc(2026, 1, 1, 11),
      );

      await outbox.enqueue(op1);
      await outbox.enqueue(op1); // duplicate id must be ignored
      await outbox.enqueue(op2);

      final loaded = outbox.loadAll();
      expect(loaded.length, 2);
      expect(loaded.map((e) => e.id).toList(), ['sale-1', 'adj-1']);

      await outbox.remove('sale-1');
      expect(outbox.loadAll().map((e) => e.id).toList(), ['adj-1']);
    });
  });

  group('SyncController Unit Tests', () {
    late SharedPreferences prefs;
    late OutboxRepository outbox;
    late MockOfflineSyncService mockService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      outbox = OutboxRepository(prefs);
      mockService = MockOfflineSyncService();
    });

    test('queues offline and flushes automatically when back online', () async {
      when(() => mockService.processOperation(any())).thenAnswer(
        (_) async => const SyncResult(
          hadConflict: true,
          conflictMessage: 'Stock conflict for Coffee',
        ),
      );

      final controller = SyncController(
        outbox: outbox,
        syncService: mockService,
      );
      controller.setOnline(false);

      final op = SyncOperation(
        id: 'sale-offline-1',
        shopId: 'shop-1',
        type: SyncOperationType.saleCheckout,
        payload: const {'receiptNumber': 'SB-2001'},
        createdAt: DateTime.utc(2026, 1, 1, 12),
      );

      await controller.enqueue(op);
      expect(controller.state.pendingCount, 1);
      verifyNever(() => mockService.processOperation(any()));

      controller.setOnline(true);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      verify(() => mockService.processOperation(any())).called(1);
      expect(controller.state.operations, isEmpty);
      expect(
        controller.state.lastConflictMessage,
        'Stock conflict for Coffee',
      );
    });

    test('marks permanent errors failed and retries on retryFailed()', () async {
      when(() => mockService.processOperation(any()))
          .thenThrow(StateError('Product no longer exists'));

      final controller = SyncController(
        outbox: outbox,
        syncService: mockService,
      );
      controller.setOnline(false);

      final op = SyncOperation(
        id: 'adj-fail-1',
        shopId: 'shop-1',
        type: SyncOperationType.stockAdjustment,
        payload: const {'productName': 'Tea'},
        createdAt: DateTime.utc(2026, 1, 1, 12),
      );
      await controller.enqueue(op);

      controller.setOnline(true);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(controller.state.failedCount, 1);
      expect(controller.state.operations.first.retryCount, 1);

      when(() => mockService.processOperation(any()))
          .thenAnswer((_) async => const SyncResult());
      await controller.retryFailed();

      expect(controller.state.operations, isEmpty);
      expect(controller.state.failedCount, 0);
    });
  });

  group('SyncStatusBanner Widget Tests', () {
    testWidgets('hides when online & synced, shows when offline with pending',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final outbox = OutboxRepository(prefs);
      final mockService = MockOfflineSyncService();

      final controller = SyncController(
        outbox: outbox,
        syncService: mockService,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            syncControllerProvider.overrideWith((_) => controller),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: SyncStatusBanner()),
          ),
        ),
      );

      // Hidden when online with 0 pending
      expect(find.textContaining('Offline'), findsNothing);

      controller.setOnline(false);
      await controller.enqueue(
        SyncOperation(
          id: 'sale-ui-1',
          shopId: 'shop-1',
          type: SyncOperationType.saleCheckout,
          payload: const {'receiptNumber': 'SB-3001'},
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );
      await tester.pump();

      expect(
        find.text('Offline • 1 change(s) queued to sync'),
        findsOneWidget,
      );
    });
  });
}
