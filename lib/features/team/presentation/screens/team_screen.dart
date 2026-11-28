import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/features/team/domain/entities/shop_invitation.dart';
import 'package:suken_beje/features/team/domain/entities/team_member.dart';
import 'package:suken_beje/features/team/presentation/providers/team_providers.dart';
import 'package:suken_beje/features/team/presentation/widgets/invite_member_sheet.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/curved_purple_header.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';
import 'package:suken_beje/shared/widgets/state_widgets.dart';

class TeamScreen extends ConsumerWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canManage = ref.watch(canManageTeamProvider);

    return DefaultTabController(
      length: canManage ? 3 : 1,
      child: Scaffold(
        floatingActionButton: canManage
            ? FloatingActionButton.extended(
                onPressed: () => _openInviteSheet(context),
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('Invite'),
              )
            : null,
        body: Column(
          children: [
            CurvedPurpleHeader(
              title: l10n.navTeam,
              bottom: TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                indicatorColor: AppColors.champagneGold,
                dividerColor: Colors.transparent,
                tabs: [
                  const Tab(text: 'Members'),
                  if (canManage) ...[
                    const Tab(text: 'Invitations'),
                    const Tab(text: 'Activity'),
                  ],
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _MembersTab(canManage: canManage),
                  if (canManage) ...[
                    const _InvitationsTab(),
                    const _ActivityTab(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openInviteSheet(BuildContext context) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const InviteMemberSheet(),
    );
  }
}

class _MembersTab extends ConsumerWidget {
  const _MembersTab({required this.canManage});

  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(shopMembersProvider);
    final salesStats = ref.watch(employeeSalesStatsProvider);
    final activeShop = ref.watch(activeShopProvider);
    final currentUid = ref.watch(authRepositoryProvider).currentUid;
    final currentProfile = ref.watch(currentUserProfileProvider).valueOrNull;
    final l10n = AppLocalizations.of(context);

    return membersAsync.when(
      loading: () => const LoadingIndicator(),
      error: (e, _) => ErrorStateWidget(
        message: e.toString(),
        onRetry: () => ref.invalidate(shopMembersProvider),
      ),
      data: (members) {
        if (members.isEmpty) {
          return const EmptyStateWidget(
            title: 'No team members yet',
            subtitle:
                'Invite sales persons or inventory managers to collaborate.',
            icon: Icons.group_outlined,
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: members.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            final member = members[index];
            final stats = salesStats[member.uid];
            final isPrimaryOwner = member.uid == activeShop?.ownerId;
            final isSelf = member.uid == currentUid;
            final displayLabel = _resolveMemberLabel(
              member,
              isSelf: isSelf,
              selfFullName: currentProfile?.fullName,
              selfPhone: currentProfile?.phoneNumber,
              selfEmail: currentProfile?.email,
              isPrimaryOwner: isPrimaryOwner,
            );

            return Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: member.isActive
                            ? AppColors.surfaceLightPurple
                            : AppColors.borderLight,
                        child: Text(
                          displayLabel[0].toUpperCase(),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: member.isActive
                                ? AppColors.primaryPurple
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    displayLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                if (isSelf) ...[
                                  const SizedBox(width: 6),
                                  const Text(
                                    '(You)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              member.role.displayName,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryPurple,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: member.isActive
                              ? AppColors.positiveGreenBg
                              : AppColors.criticalRedBg,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          member.isActive ? 'Active' : 'Inactive',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: member.isActive
                                ? AppColors.positiveGreen
                                : AppColors.criticalRed,
                          ),
                        ),
                      ),
                      if (canManage && !isPrimaryOwner)
                        PopupMenuButton<String>(
                          onSelected: (action) => _handleMemberAction(
                            context,
                            ref,
                            member,
                            action,
                          ),
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: 'role_sales',
                              child: Text('Set as Sales Person'),
                            ),
                            const PopupMenuItem(
                              value: 'role_inventory',
                              child: Text('Set as Inventory Manager'),
                            ),
                            const PopupMenuItem(
                              value: 'role_owner',
                              child: Text('Set as Owner'),
                            ),
                            PopupMenuItem(
                              value: 'toggle_active',
                              child: Text(
                                member.isActive ? 'Deactivate' : 'Activate',
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  if (stats != null && canManage) ...[
                    const Divider(height: AppSpacing.lg),
                    Row(
                      children: [
                        const Icon(
                          Icons.point_of_sale_outlined,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${stats.salesCount} sales • ${CurrencyFormatter.formatEtb(stats.revenueMinor, currencyLabel: l10n.currencyEtb)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleMemberAction(
    BuildContext context,
    WidgetRef ref,
    TeamMember member,
    String action,
  ) async {
    final actorId = ref.read(authRepositoryProvider).currentUid;
    if (actorId == null) return;
    final repo = ref.read(teamRepositoryProvider);

    try {
      switch (action) {
        case 'role_sales':
          await repo.updateMemberRole(
            shopId: member.shopId,
            memberUid: member.uid,
            newRole: ShopRole.salesPerson,
            actorId: actorId,
          );
        case 'role_inventory':
          await repo.updateMemberRole(
            shopId: member.shopId,
            memberUid: member.uid,
            newRole: ShopRole.inventoryManager,
            actorId: actorId,
          );
        case 'role_owner':
          await repo.updateMemberRole(
            shopId: member.shopId,
            memberUid: member.uid,
            newRole: ShopRole.owner,
            actorId: actorId,
          );
        case 'toggle_active':
          await repo.setMemberActive(
            shopId: member.shopId,
            memberUid: member.uid,
            isActive: !member.isActive,
            actorId: actorId,
          );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update member: $e')),
        );
      }
    }
  }
}

class _InvitationsTab extends ConsumerWidget {
  const _InvitationsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invitesAsync = ref.watch(shopInvitationsProvider);
    final activeShop = ref.watch(activeShopProvider);
    final actorId = ref.watch(authRepositoryProvider).currentUid;

    return invitesAsync.when(
      loading: () => const LoadingIndicator(),
      error: (e, _) => ErrorStateWidget(
        message: e.toString(),
        onRetry: () => ref.invalidate(shopInvitationsProvider),
      ),
      data: (invitations) {
        if (invitations.isEmpty) {
          return const EmptyStateWidget(
            title: 'No invitations yet',
            subtitle: 'Tap Invite to add a Sales Person or Inventory Manager.',
            icon: Icons.mail_outline_rounded,
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: invitations.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            final inv = invitations[index];
            final canRevoke = inv.status == InvitationStatus.pending &&
                activeShop != null &&
                actorId != null;

            return Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.surfaceLightPurple,
                    child: Icon(
                      Icons.mail_outline_rounded,
                      color: AppColors.primaryPurple,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          inv.recipientLabel,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${inv.role.displayName} • ${inv.status.value.toUpperCase()}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canRevoke)
                    TextButton(
                      onPressed: () async {
                        await ref.read(teamRepositoryProvider).revokeInvitation(
                              shopId: activeShop.id,
                              invitationId: inv.id,
                              actorId: actorId,
                            );
                      },
                      child: const Text(
                        'Revoke',
                        style: TextStyle(color: AppColors.criticalRed),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ActivityTab extends ConsumerWidget {
  const _ActivityTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(shopAuditLogsProvider);

    return logsAsync.when(
      loading: () => const LoadingIndicator(),
      error: (e, _) => ErrorStateWidget(
        message: e.toString(),
        onRetry: () => ref.invalidate(shopAuditLogsProvider),
      ),
      data: (logs) {
        if (logs.isEmpty) {
          return const EmptyStateWidget(
            title: 'No activity recorded yet',
            subtitle: 'Team invitations and role changes will appear here.',
            icon: Icons.history_rounded,
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: logs.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final log = logs[index];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.shield_outlined,
                color: AppColors.primaryPurple,
              ),
              title: Text(
                log.action.replaceAll('_', ' ').toUpperCase(),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                DateTimeUtils.formatAddisAbaba(log.createdAt),
                style: const TextStyle(fontSize: 12),
              ),
            );
          },
        );
      },
    );
  }
}

String _resolveMemberLabel(
  TeamMember member, {
  required bool isSelf,
  String? selfFullName,
  String? selfPhone,
  String? selfEmail,
  required bool isPrimaryOwner,
}) {
  if (member.displayName != null && member.displayName!.trim().isNotEmpty) {
    return member.displayName!.trim();
  }
  if (isSelf) {
    if (selfFullName != null && selfFullName.trim().isNotEmpty) {
      return selfFullName.trim();
    }
    if (selfPhone != null && selfPhone.trim().isNotEmpty) {
      return selfPhone.trim();
    }
    if (selfEmail != null && selfEmail.trim().isNotEmpty) {
      return selfEmail.trim();
    }
  }
  if (member.phoneNumber != null && member.phoneNumber!.trim().isNotEmpty) {
    return member.phoneNumber!.trim();
  }
  if (member.email != null && member.email!.trim().isNotEmpty) {
    return member.email!.trim();
  }
  return isPrimaryOwner ? 'Shop Owner' : member.role.displayName;
}
