import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense_reminder.dart';
import 'package:suken_beje/features/expenses/presentation/providers/expense_providers.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/features/notifications/domain/entities/app_notification.dart';
import 'package:suken_beje/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:suken_beje/features/sync/data/repositories/outbox_repository.dart';
import 'package:suken_beje/features/sync/data/services/offline_sync_service.dart';
import 'package:suken_beje/features/sync/presentation/providers/sync_providers.dart';
import 'package:suken_beje/features/team/presentation/providers/team_providers.dart';

void main() {
  group('ExpenseReminder Unit Tests', () {
    final now = DateTime.utc(2026, 11, 30);

    test('isDueOrUpcoming detects due/upcoming, overdue, and paid bills', () {
      final reminder = ExpenseReminder(
        id: 'r1',
        shopId: 's1',
        title: 'Shop Rent',
        category: 'Rent',
        amountMinor: 1500000,
        dayOfMonth: 15,
        nextDueDate: DateTime(2026, 11, 15),
        createdAt: now,
        updatedAt: now,
      );

      expect(reminder.isDueOrUpcoming(DateTime(2026, 11, 10)), isFalse);
      expect(reminder.isDueOrUpcoming(DateTime(2026, 11, 12)), isTrue);
      expect(reminder.isOverdue(DateTime(2026, 11, 16)), isTrue);

      final paid = ExpenseReminder(
        id: 'r1',
        shopId: 's1',
        title: 'Shop Rent',
        category: 'Rent',
        amountMinor: 1500000,
        dayOfMonth: 15,
        nextDueDate: DateTime(2026, 12, 15),
        lastPaidYearMonth: '2026-11',
        createdAt: now,
        updatedAt: now,
      );
      expect(paid.isPaidForMonth(DateTime(2026, 11, 20)), isTrue);
      expect(paid.isDueOrUpcoming(DateTime(2026, 11, 20)), isFalse);
      expect(paid.isDueOrUpcoming(DateTime(2026, 12, 15)), isTrue);
    });

    test('addOneMonth advances safely across month-end dates', () {
      final jan31 = DateTime(2026, 1, 31);
      final feb28 = ExpenseReminder.addOneMonth(jan31, preferredDay: 31);
      expect(feb28, DateTime(2026, 2, 28));

      final mar31 = ExpenseReminder.addOneMonth(feb28, preferredDay: 31);
      expect(mar31, DateTime(2026, 3, 31));
    });

    test('notificationsProvider surfaces due monthly expense reminders',
        () async {
      DateTimeUtils.initialize();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final nowAddis = DateTimeUtils.toAddisAbaba(DateTimeUtils.nowUtc());

      final dueReminder = ExpenseReminder(
        id: 'r-due',
        shopId: 's1',
        title: 'Electric Bill',
        category: 'Utilities',
        amountMinor: 120000,
        dayOfMonth: nowAddis.day,
        nextDueDate: DateTime(nowAddis.year, nowAddis.month, nowAddis.day),
        createdAt: now,
        updatedAt: now,
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          shopProductsProvider.overrideWith((_) => Stream.value(const [])),
          userPendingInvitationsProvider
              .overrideWith((_) => Stream.value(const [])),
          shopExpenseRemindersProvider
              .overrideWith((_) => Stream.value([dueReminder])),
          syncControllerProvider.overrideWith(
            (_) => SyncController(
              outbox: OutboxRepository(prefs),
              syncService: OfflineSyncService(),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(shopExpenseRemindersProvider.future);
      final notifications = container.read(notificationsProvider);

      expect(
        notifications.any(
          (n) =>
              n.type == AppNotificationType.expenseDue &&
              n.title.contains('Electric Bill'),
        ),
        isTrue,
      );
    });
  });
}
