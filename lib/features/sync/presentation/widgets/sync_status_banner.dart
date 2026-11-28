import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/features/sync/presentation/providers/sync_providers.dart';
import 'package:suken_beje/features/sync/presentation/widgets/sync_queue_sheet.dart';

/// Subtle status bar displayed when the device is offline, actively syncing,
/// or has queued/conflicted offline operations. Hidden when online & synced.
class SyncStatusBanner extends ConsumerWidget {
  const SyncStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncControllerProvider);

    final showBanner = !syncState.isOnline ||
        syncState.isSyncing ||
        syncState.hasPending ||
        syncState.lastConflictMessage != null;

    if (!showBanner) return const SizedBox.shrink();

    final Color bgColor;
    final Color fgColor;
    final IconData icon;
    final String text;

    if (syncState.isSyncing) {
      bgColor = AppColors.surfaceLightPurple;
      fgColor = AppColors.primaryPurple;
      icon = Icons.sync_rounded;
      text = 'Syncing ${syncState.operations.length} pending change(s)...';
    } else if (syncState.failedCount > 0) {
      bgColor = AppColors.criticalRedBg;
      fgColor = AppColors.criticalRed;
      icon = Icons.sync_problem_rounded;
      text =
          '${syncState.failedCount} item(s) need attention • Tap to review';
    } else if (!syncState.isOnline) {
      bgColor = AppColors.warningOrangeBg;
      fgColor = AppColors.warningOrange;
      icon = Icons.cloud_off_rounded;
      text = syncState.pendingCount > 0
          ? 'Offline • ${syncState.pendingCount} change(s) queued to sync'
          : 'Offline Mode • Sales will sync automatically';
    } else if (syncState.lastConflictMessage != null) {
      bgColor = AppColors.warningOrangeBg;
      fgColor = AppColors.warningOrange;
      icon = Icons.warning_amber_rounded;
      text = syncState.lastConflictMessage!;
    } else {
      bgColor = AppColors.surfaceLightPurple;
      fgColor = AppColors.primaryPurple;
      icon = Icons.cloud_upload_outlined;
      text = '${syncState.pendingCount} change(s) waiting to sync';
    }

    return Material(
      color: bgColor,
      child: InkWell(
        onTap: () => SyncQueueSheet.show(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 8,
          ),
          child: Row(
            children: [
              Icon(icon, size: 17, color: fgColor),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: fgColor,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: fgColor),
            ],
          ),
        ),
      ),
    );
  }
}
