import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense_reminder.dart';
import 'package:suken_beje/features/expenses/presentation/providers/expense_providers.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/features/notifications/domain/entities/app_notification.dart';
import 'package:suken_beje/features/sync/presentation/providers/sync_providers.dart';
import 'package:suken_beje/features/team/presentation/providers/team_providers.dart';

final readNotificationIdsProvider =
    StateNotifierProvider<ReadNotificationsNotifier, Set<String>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ReadNotificationsNotifier(prefs);
});

class ReadNotificationsNotifier extends StateNotifier<Set<String>> {
  ReadNotificationsNotifier(this._prefs)
      : super(
          (_prefs.getStringList(_storageKey) ?? const <String>[]).toSet(),
        );

  static const String _storageKey = 'suken_beje_read_notifications_v1';

  final SharedPreferences _prefs;

  Future<void> markRead(String id) async {
    if (state.contains(id)) return;
    final next = {...state, id};
    state = next;
    await _prefs.setStringList(_storageKey, next.toList());
  }

  Future<void> markAllRead(Iterable<String> ids) async {
    final next = {...state, ...ids};
    state = next;
    await _prefs.setStringList(_storageKey, next.toList());
  }
}

/// Real-time notifications derived from stock alerts, pending team
/// invitations, and offline sync state.
final notificationsProvider = Provider<List<AppNotification>>((ref) {
  final products = ref.watch(shopProductsProvider).valueOrNull ?? const [];
  final invites =
      ref.watch(userPendingInvitationsProvider).valueOrNull ?? const [];
  final reminders =
      ref.watch(shopExpenseRemindersProvider).valueOrNull ?? const [];
  final syncState = ref.watch(syncControllerProvider);
  final nowAddis = DateTimeUtils.toAddisAbaba(DateTimeUtils.nowUtc());
  final yearMonth = ExpenseReminder.yearMonthKey(nowAddis);

  final items = <AppNotification>[];

  for (final reminder in reminders) {
    if (reminder.isDueOrUpcoming(nowAddis)) {
      final overdue = reminder.isOverdue(nowAddis);
      final amountText = CurrencyFormatter.formatEtb(reminder.amountMinor);
      final dueLabel = DateFormat('dd/MM/yyyy').format(reminder.nextDueDate);
      items.add(
        AppNotification(
          id: 'expense_due_${reminder.id}_$yearMonth',
          type: AppNotificationType.expenseDue,
          title: overdue
              ? 'Bill Overdue: ${reminder.title}'
              : 'Monthly Bill Due: ${reminder.title}',
          body: '$amountText due on $dueLabel. Tap to pay & record.',
          route: AppRoutes.expenses,
        ),
      );
    }
  }

  if (syncState.lastConflictMessage != null) {
    items.add(
      AppNotification(
        id: 'sync_conflict_${syncState.lastConflictMessage.hashCode}',
        type: AppNotificationType.syncConflict,
        title: 'Offline Stock Conflict',
        body: syncState.lastConflictMessage!,
        opensSyncSheet: true,
      ),
    );
  }

  if (syncState.failedCount > 0) {
    items.add(
      AppNotification(
        id: 'sync_failed_${syncState.failedCount}',
        type: AppNotificationType.syncPending,
        title: 'Sync Needs Attention',
        body:
            '${syncState.failedCount} offline change(s) failed to sync. Tap to review.',
        opensSyncSheet: true,
      ),
    );
  } else if (syncState.pendingCount > 0) {
    items.add(
      AppNotification(
        id: 'sync_pending_${syncState.pendingCount}',
        type: AppNotificationType.syncPending,
        title: 'Pending Offline Changes',
        body:
            '${syncState.pendingCount} change(s) queued and will sync automatically.',
        opensSyncSheet: true,
      ),
    );
  }

  for (final invite in invites) {
    items.add(
      AppNotification(
        id: 'invite_${invite.id}',
        type: AppNotificationType.pendingInvite,
        title: 'Shop Invitation: ${invite.shopName}',
        body:
            'You were invited as ${invite.role.displayName}. Open More to accept or decline.',
        route: AppRoutes.more,
      ),
    );
  }

  for (final product in products) {
    if (product.isOutOfStock) {
      items.add(
        AppNotification(
          id: 'stock_out_${product.id}',
          type: AppNotificationType.outOfStock,
          title: 'Out of Stock: ${product.name}',
          body: '0 ${product.unit} remaining. Restock soon.',
          route: AppRoutes.inventoryDetail(product.id),
        ),
      );
    } else if (product.isLowStock) {
      final qtyText = product.quantity % 1 == 0
          ? product.quantity.toInt().toString()
          : product.quantity.toStringAsFixed(1);
      items.add(
        AppNotification(
          id: 'stock_low_${product.id}',
          type: AppNotificationType.lowStock,
          title: 'Low Stock: ${product.name}',
          body: '$qtyText ${product.unit} left (min: ${product.minStock}).',
          route: AppRoutes.inventoryDetail(product.id),
        ),
      );
    }
  }

  return items;
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);
  final readIds = ref.watch(readNotificationIdsProvider);
  return notifications.where((n) => !readIds.contains(n.id)).length;
});
