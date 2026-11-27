import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/features/team/presentation/providers/team_providers.dart';

/// Displays any pending shop invitations for the currently signed-in user.
class PendingInvitationsBanner extends ConsumerWidget {
  const PendingInvitationsBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invites =
        ref.watch(userPendingInvitationsProvider).valueOrNull ?? const [];
    if (invites.isEmpty) return const SizedBox.shrink();

    final profile = ref.watch(currentUserProfileProvider).valueOrNull;
    if (profile == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final inv in invites) ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surfaceLightPurple,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: AppColors.primaryPurple.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.storefront_rounded,
                  color: AppColors.primaryPurple,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Shop Invitation: ${inv.shopName ?? inv.shopId}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDarkNavy,
                        ),
                      ),
                      Text(
                        'Role: ${inv.role.displayName}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await ref.read(teamRepositoryProvider).acceptInvitation(
                          invitation: inv,
                          uid: profile.uid,
                          displayName: profile.fullName,
                          phoneNumber: profile.phoneNumber,
                          email: profile.email,
                        );
                    ref.invalidate(userShopsProvider);
                    await ref
                        .read(activeShopIdProvider.notifier)
                        .selectShop(inv.shopId);
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                  child: const Text('Accept'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}
