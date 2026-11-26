import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/config/firebase/firebase_config.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/utils/ethiopian_phone_utils.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/suken_logo.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _isPhoneLoading = false;
  bool _isGoogleLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;
    final normalizedPhone = EthiopianPhoneUtils.normalize(_phoneController.text);
    if (normalizedPhone == null) return;

    setState(() {
      _isPhoneLoading = true;
      _errorMessage = null;
    });

    try {
      await ref.read(authRepositoryProvider).verifyPhoneNumber(
            phoneNumber: normalizedPhone,
            onCodeSent: (verificationId, resendToken) {
              if (!mounted) return;
              setState(() => _isPhoneLoading = false);
              context.push(
                AppRoutes.otpVerification,
                extra: {
                  'phoneNumber': normalizedPhone,
                  'verificationId': verificationId,
                  'resendToken': resendToken,
                  'isLinking': false,
                },
              );
            },
            onVerificationFailed: (message) {
              if (!mounted) return;
              setState(() {
                _isPhoneLoading = false;
                _errorMessage = message;
              });
            },
            onAutoVerified: (uid) async {
              if (!mounted) return;
              await _navigateAfterSignIn(uid);
            },
          );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPhoneLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isGoogleLoading = true;
      _errorMessage = null;
    });

    try {
      final uid = await ref.read(authRepositoryProvider).signInWithGoogle();
      if (!mounted) return;
      await _navigateAfterSignIn(uid);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isGoogleLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _navigateAfterSignIn(String uid) async {
    final profile = await ref.read(authRepositoryProvider).getUserProfile(uid);
    if (!mounted) return;
    if (profile == null || !profile.hasCompletedProfile) {
      context.go(AppRoutes.onboardingProfile);
      return;
    }

    final shops = await ref.read(shopRepositoryProvider).getUserShops(uid);
    if (!mounted) return;
    if (shops.isEmpty) {
      context.go(AppRoutes.onboardingShop);
    } else {
      context.go(AppRoutes.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentLocale = ref.watch(localeProvider);
    final isBusy = _isPhoneLoading || _isGoogleLoading;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top language toggle
                Align(
                  alignment: Alignment.centerRight,
                  child: SegmentedButton<AppLocale>(
                    segments: const [
                      ButtonSegment(
                        value: AppLocale.english,
                        label: Text('EN'),
                      ),
                      ButtonSegment(
                        value: AppLocale.amharic,
                        label: Text('አማ'),
                      ),
                    ],
                    selected: {AppLocale.fromCode(currentLocale.languageCode)},
                    onSelectionChanged: (selection) {
                      ref
                          .read(localeProvider.notifier)
                          .setLocale(selection.first);
                    },
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Brand header
                const Center(child: SukenLogo(size: 72)),
                const SizedBox(height: 16),
                Text(
                  '${l10n.appNameAmharic} • Suken Beje',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primaryPurple,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.signInTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.signInSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),

                if (!FirebaseConfig.isInitialized) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.warningOrangeBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.warningOrange,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Firebase is not yet configured for this build. Run `flutterfire configure` and add your Firebase config files to enable live authentication.',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textDarkNavy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.criticalRedBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppColors.criticalRed,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.criticalRed,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),
                TextFormField(
                  controller: _phoneController,
                  enabled: !isBusy,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d\s\+]')),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.phoneNumberLabel,
                    hintText: l10n.phoneNumberHint,
                    prefixIcon: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: const BoxDecoration(
                        border: Border(
                          right: BorderSide(color: AppColors.borderLight),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '🇪🇹 ${AppConstants.ethiopiaCountryCode}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDarkNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.phoneValidationEmpty;
                    }
                    if (!EthiopianPhoneUtils.isValid(value)) {
                      return l10n.phoneValidationInvalid;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: isBusy ? null : _sendOtp,
                  child: _isPhoneLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : Text(l10n.sendOtpButton),
                ),

                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(child: Divider(color: AppColors.borderLight)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        l10n.orDivider,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(color: AppColors.borderLight)),
                  ],
                ),
                const SizedBox(height: 24),

                OutlinedButton.icon(
                  onPressed: isBusy ? null : _signInWithGoogle,
                  icon: _isGoogleLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        )
                      : const Icon(Icons.g_mobiledata_rounded, size: 28),
                  label: Text(l10n.continueWithGoogle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
