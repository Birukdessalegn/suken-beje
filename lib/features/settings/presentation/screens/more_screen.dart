import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';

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

    final hasGoogle = linkedProviders.contains('google.com');
    final hasPhone = linkedProviders.contains('phone');

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMore)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // User Profile Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderLight),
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

          const SizedBox(height: 20),
          Text(
            l10n.language,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderLight),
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

          const SizedBox(height: 20),
          Text(
            l10n.linkAccountTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderLight),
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

          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: _signOut,
            icon: const Icon(Icons.logout_rounded, color: AppColors.criticalRed),
            label: Text(
              l10n.signOut,
              style: const TextStyle(color: AppColors.criticalRed),
            ),
          ),
        ],
      ),
    );
  }
}
