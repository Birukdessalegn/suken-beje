import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/sync/domain/entities/sync_operation.dart';
import 'package:suken_beje/features/sync/presentation/providers/sync_providers.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';

class SyncQueueSheet extends ConsumerWidget {
  const SyncQueueSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const SyncQueueSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncControllerProvider);
    final controller = ref.read(syncControllerProvider.notifier);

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
                    'Offline Sync Status',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Chip(
                  label: Text(syncState.isOnline ? 'Online' : 'Offline'),
                  backgroundColor: syncState.isOnline
                      ? AppColors.positiveGreenBg
                      : AppColors.warningOrangeBg,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: syncState.isOnline
                        ? AppColors.positiveGreen
                        : AppColors.warningOrange,
                  ),
                ),
              ],
            ),
            if (syncState.lastSyncedAt != null) ...[
              const SizedBox(height: 4),
              Text(
                'Last synced: ${DateTimeUtils.formatAddisAbaba(syncState.lastSyncedAt!)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (syncState.lastConflictMessage != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.warningOrangeBg,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text(
                  syncState.lastConflictMessage!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.warningOrange,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            if (syncState.operations.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Column(
                  children: [
                    Icon(
                      Icons.cloud_done_rounded,
                      size: 40,
                      color: AppColors.positiveGreen,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      'All changes are synced',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: syncState.operations.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final op = syncState.operations[index];
                    final isFailed = op.status == SyncOperationStatus.failed;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        isFailed
                            ? Icons.error_outline_rounded
                            : Icons.schedule_rounded,
                        color: isFailed
                            ? AppColors.criticalRed
                            : AppColors.primaryPurple,
                      ),
                      title: Text(
                        op.displayTitle,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        op.lastError ??
                            DateTimeUtils.formatAddisAbaba(op.createdAt),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isFailed
                              ? AppColors.criticalRed
                              : AppColors.textSecondary,
                        ),
                      ),
                      trailing: isFailed
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded),
                              tooltip: 'Dismiss',
                              onPressed: () =>
                                  controller.dismissOperation(op.id),
                            )
                          : null,
                    );
                  },
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: syncState.failedCount > 0 ? 'Retry Failed & Sync' : 'Sync Now',
              icon: Icons.sync_rounded,
              isLoading: syncState.isSyncing,
              onPressed: !syncState.isOnline || syncState.isSyncing
                  ? null
                  : () => syncState.failedCount > 0
                      ? controller.retryFailed()
                      : controller.syncNow(),
            ),
          ],
        ),
      ),
    );
  }
}
