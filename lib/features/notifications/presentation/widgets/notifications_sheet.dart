import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/features/notifications/domain/entities/app_notification.dart';
import 'package:suken_beje/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:suken_beje/features/sync/presentation/widgets/sync_queue_sheet.dart';

class NotificationsSheet extends ConsumerWidget {
  const NotificationsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const NotificationsSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final readIds = ref.watch(readNotificationIdsProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Notifications',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (unreadCount > 0)
                  TextButton(
                    onPressed: () {
                      ref
                          .read(readNotificationIdsProvider.notifier)
                          .markAllRead(notifications.map((n) => n.id));
                    },
                    child: const Text('Mark all read'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (notifications.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                child: Column(
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      size: 42,
                      color: AppColors.primaryPurple,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      'You\'re all caught up!',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Low-stock alerts, team invitations, and sync notices appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 380),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: notifications.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = notifications[index];
                    final isUnread = !readIds.contains(item.id);
                    final (icon, color, bgColor) = _iconStyle(item.type);

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      leading: CircleAvatar(
                        backgroundColor: bgColor,
                        child: Icon(icon, color: color, size: 20),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          if (isUnread)
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(left: 6),
                              decoration: const BoxDecoration(
                                color: AppColors.primaryPurple,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      subtitle: Text(
                        item.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        ref
                            .read(readNotificationIdsProvider.notifier)
                            .markRead(item.id);
                        Navigator.of(context).pop();
                        if (item.opensSyncSheet) {
                          SyncQueueSheet.show(context);
                        } else if (item.route != null) {
                          context.push(item.route!);
                        }
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  (IconData, Color, Color) _iconStyle(AppNotificationType type) {
    switch (type) {
      case AppNotificationType.outOfStock:
        return (
          Icons.error_outline_rounded,
          AppColors.criticalRed,
          AppColors.criticalRedBg,
        );
      case AppNotificationType.lowStock:
        return (
          Icons.warning_amber_rounded,
          AppColors.warningOrange,
          AppColors.warningOrangeBg,
        );
      case AppNotificationType.pendingInvite:
        return (
          Icons.mail_outline_rounded,
          AppColors.primaryPurple,
          AppColors.surfaceLightPurple,
        );
      case AppNotificationType.expenseDue:
        return (
          Icons.receipt_long_rounded,
          AppColors.warningOrange,
          AppColors.warningOrangeBg,
        );
      case AppNotificationType.syncConflict:
        return (
          Icons.sync_problem_rounded,
          AppColors.criticalRed,
          AppColors.criticalRedBg,
        );
      case AppNotificationType.syncPending:
        return (
          Icons.cloud_upload_outlined,
          AppColors.primaryPurple,
          AppColors.surfaceLightPurple,
        );
    }
  }
}
