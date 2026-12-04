import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/error_formatter.dart';
import 'package:suken_beje/core/utils/ethiopian_phone_utils.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/authentication/presentation/providers/biometric_lock_provider.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/features/sync/presentation/providers/sync_providers.dart';
import 'package:suken_beje/features/sync/presentation/widgets/sync_queue_sheet.dart';
import 'package:suken_beje/features/team/presentation/widgets/pending_invitations_banner.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';
import 'package:suken_beje/shared/widgets/app_text_fields.dart';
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
        SnackBar(content: Text(ErrorFormatter.friendlyMessage(e))),
      );
    } finally {
      if (mounted) setState(() => _isLinking = false);
    }
  }

  Future<void> _linkPhone() async {
    final normalized = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _LinkPhoneSheet(),
    );
    if (normalized == null || !mounted) return;

    setState(() => _isLinking = true);
    try {
      await ref.read(authRepositoryProvider).verifyPhoneNumber(
            phoneNumber: normalized,
            onCodeSent: (verificationId, resendToken) {
              if (!mounted) return;
              setState(() => _isLinking = false);
              context.push(
                AppRoutes.otpVerification,
                extra: {
                  'phoneNumber': normalized,
                  'verificationId': verificationId,
                  'resendToken': resendToken,
                  'isLinking': true,
                },
              ).then((_) {
                if (mounted) ref.invalidate(currentUserProfileProvider);
              });
            },
            onVerificationFailed: (message) {
              if (!mounted) return;
              setState(() => _isLinking = false);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(ErrorFormatter.friendlyMessage(message))),
              );
            },
            onAutoVerified: (_) {
              if (!mounted) return;
              setState(() => _isLinking = false);
              ref.invalidate(currentUserProfileProvider);
            },
          );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLinking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ErrorFormatter.friendlyMessage(e))),
      );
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
    final biometricState = ref.watch(biometricLockProvider);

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
              const SectionHeader(title: 'Neighbor Lending'),
              const SizedBox(height: AppSpacing.sm),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: AppShadows.card,
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.handshake_outlined,
                    color: AppColors.primaryPurple,
                  ),
                  title: const Text('Neighbor Loans'),
                  subtitle: const Text(
                    'Track items lent to neighbor shops & deal settlements',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.loans),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (biometricState.isSupported) ...[
                const SectionHeader(title: 'Security'),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: AppShadows.card,
                  ),
                  child: SwitchListTile(
                    secondary: const Icon(
                      Icons.fingerprint_rounded,
                      color: AppColors.primaryPurple,
                    ),
                    title: const Text('Fingerprint / Face Lock'),
                    subtitle: const Text(
                      'Require biometric unlock when opening the app',
                    ),
                    value: biometricState.isEnabled,
                    onChanged: (enabled) async {
                      final ok = await ref
                          .read(biometricLockProvider.notifier)
                          .setEnabled(enabled);
                      if (!ok && context.mounted && enabled) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Biometric verification was cancelled or failed.',
                            ),
                          ),
                        );
                      }
                    },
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
                      trailing: hasPhone
                          ? Chip(
                              label: Text(l10n.linkedStatus),
                              backgroundColor: AppColors.positiveGreenBg,
                              labelStyle: const TextStyle(
                                color: AppColors.positiveGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : TextButton(
                              onPressed: _isLinking ? null : _linkPhone,
                              child: Text(l10n.continueButton),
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
              const SizedBox(height: AppSpacing.lg),
              const Center(
                child: Text(
                  'Suken Beje • v1.0.0',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Column(
                  children: [
                    Text(
                      'DEVELOPED BY',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLightPurple,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(
                          color: AppColors.primaryPurple.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 14,
                            color: AppColors.champagneGold,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Ambbatech',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                              color: AppColors.primaryPurple,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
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

class _LinkPhoneSheet extends StatefulWidget {
  const _LinkPhoneSheet();

  @override
  State<_LinkPhoneSheet> createState() => _LinkPhoneSheetState();
}

class _LinkPhoneSheetState extends State<_LinkPhoneSheet> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.linkPhoneAccount,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            PhoneNumberField(
              controller: _phoneCtrl,
              labelText: l10n.phoneNumberLabel,
              hintText: l10n.phoneNumberHint,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return l10n.phoneValidationEmpty;
                }
                if (!EthiopianPhoneUtils.isValid(v)) {
                  return l10n.phoneValidationInvalid;
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: l10n.sendOtpButton,
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                final phone = EthiopianPhoneUtils.normalize(_phoneCtrl.text);
                if (phone != null) Navigator.pop(context, phone);
              },
            ),
          ],
        ),
      ),
    );
  }
}
