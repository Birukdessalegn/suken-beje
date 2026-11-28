import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/features/sync/presentation/providers/sync_providers.dart';
import 'package:suken_beje/features/sync/presentation/widgets/sync_queue_sheet.dart';
import 'package:suken_beje/features/team/presentation/widgets/pending_invitations_banner.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';
import 'package:suken_beje/shared/widgets/curved_purple_header.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';

class MoreScreen extends ConsumerStatefulWidget {
  const MoreScreen({super.key});

  @override
  ConsumerState<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends ConsumerState<MoreScreen> {
  bool _isLinking = false;

  Future<void> _linkGoogle() async {
    setState(() => _isLinking = true);
    try {
      await ref.read(authRepositoryProvider).linkGoogleAccount();
      if (!mounted) return;
      ref.invalidate(currentUserProfileProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google account linked successfully.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _isLinking = false);
    }
  }

  Future<void> _signOut() async {
    await ref.read(activeShopIdProvider.notifier).clear();
    await ref.read(authRepositoryProvider).signOut();
    if (!mounted) return;
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(currentUserProfileProvider).valueOrNull;
    final currentLocale = ref.watch(localeProvider);
    final linkedProviders =
        ref.watch(authRepositoryProvider).getLinkedProviderIds();
    final canViewProfit = ref.watch(canViewProfitProvider);

    final hasGoogle = linkedProviders.contains('google.com');
    final hasPhone = linkedProviders.contains('phone');
    final syncState = ref.watch(syncControllerProvider);

    return Scaffold(
      body: Column(
        children: [
          CurvedPurpleHeader(title: l10n.navMore),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: ResponsiveContainer(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PendingInvitationsBanner(),
              // User Profile Summary
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: AppShadows.card,
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.surfaceLightPurple,
                      child: Icon(
                        Icons.person_rounded,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile?.fullName ?? 'Shop Owner',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (profile?.phoneNumber != null)
                            Text(
                              profile!.phoneNumber!,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          if (profile?.email != null)
                            Text(
                              profile!.email!,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
              if (canViewProfit) ...[
                SectionHeader(title: l10n.reportsTitle),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: AppShadows.card,
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.bar_chart_rounded,
                          color: AppColors.primaryPurple,
                        ),
                        title: Text(l10n.reportsTitle),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.reports),
                      ),
                      const Divider(height: 1, color: AppColors.borderLight),
                      ListTile(
                        leading: const Icon(
                          Icons.money_off_rounded,
                          color: AppColors.criticalRed,
                        ),
                        title: Text(l10n.expensesTitle),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.expenses),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              const SectionHeader(title: 'Offline & Sync'),
              const SizedBox(height: AppSpacing.sm),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: AppShadows.card,
                ),
                child: ListTile(
                  leading: Icon(
                    syncState.isOnline
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_off_rounded,
                    color: syncState.isOnline
                        ? AppColors.positiveGreen
                        : AppColors.warningOrange,
                  ),
                  title: const Text('Offline Sync Status'),
                  subtitle: Text(
                    syncState.operations.isEmpty
                        ? (syncState.isOnline
                            ? 'Online • All changes synced'
                            : 'Offline • Ready to queue sales')
                        : '${syncState.operations.length} pending change(s)',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => SyncQueueSheet.show(context),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(title: l10n.language),
              const SizedBox(height: AppSpacing.sm),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: AppShadows.card,
                ),
                child: RadioGroup<AppLocale>(
                  groupValue: AppLocale.fromCode(currentLocale.languageCode),
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(localeProvider.notifier).setLocale(val);
                    }
                  },
                  child: Column(
                    children: [
                      RadioListTile<AppLocale>(
                        title: Text(l10n.english),
                        value: AppLocale.english,
                      ),
                      const Divider(height: 1, color: AppColors.borderLight),
                      RadioListTile<AppLocale>(
                        title: Text(l10n.amharic),
                        value: AppLocale.amharic,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
              SectionHeader(title: l10n.linkAccountTitle),
              const SizedBox(height: AppSpacing.sm),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.g_mobiledata_rounded, size: 28),
                      title: Text(l10n.linkGoogleAccount),
                      trailing: hasGoogle
                          ? Chip(
                              label: Text(l10n.linkedStatus),
                              backgroundColor: AppColors.positiveGreenBg,
                              labelStyle: const TextStyle(
                                color: AppColors.positiveGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : TextButton(
                              onPressed: _isLinking ? null : _linkGoogle,
                              child: Text(l10n.continueButton),
                            ),
                    ),
                    const Divider(height: 1, color: AppColors.borderLight),
                    ListTile(
                      leading: const Icon(Icons.phone_android_rounded),
                      title: Text(l10n.linkPhoneAccount),
                      trailing: Chip(
                        label: Text(
                          hasPhone ? l10n.linkedStatus : l10n.notLinkedStatus,
                        ),
                        backgroundColor: hasPhone
                            ? AppColors.positiveGreenBg
                            : AppColors.surfaceLightPurple,
                        labelStyle: TextStyle(
                          color: hasPhone
                              ? AppColors.positiveGreen
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xxxl),
              SecondaryButton(
                label: l10n.signOut,
                foregroundColor: AppColors.criticalRed,
                leading: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.criticalRed,
                ),
                onPressed: _signOut,
              ),
            ],
          ),
        ),
      ),
          ),
        ],
      ),
    );
  }
}
