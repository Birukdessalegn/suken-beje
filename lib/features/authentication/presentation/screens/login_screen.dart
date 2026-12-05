import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/config/firebase/firebase_config.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/error_formatter.dart';
import 'package:suken_beje/core/utils/ethiopian_phone_utils.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/authentication/presentation/providers/biometric_lock_provider.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';
import 'package:suken_beje/shared/widgets/app_text_fields.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';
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
    final normalizedPhone =
        EthiopianPhoneUtils.normalize(_phoneController.text);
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
        _errorMessage = ErrorFormatter.friendlyMessage(e);
      });
    }
  }

  Future<void> _signInWithEmailOtp() async {
    final enteredEmail = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _EmailOtpSheet(),
    );
    if (enteredEmail == null || !mounted) return;

    setState(() {
      _isGoogleLoading = true;
      _errorMessage = null;
    });

    try {
      await ref.read(apiAuthRepositoryProvider).sendEmailOtp(enteredEmail);
      if (!mounted) return;
      setState(() => _isGoogleLoading = false);
      context.push(
        AppRoutes.otpVerification,
        extra: {
          'phoneNumber': enteredEmail,
          'verificationId': enteredEmail,
          'isLinking': false,
          'isEmailOtp': true,
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isGoogleLoading = false;
        _errorMessage = ErrorFormatter.friendlyMessage(e);
      });
    }
  }

  Future<void> _navigateAfterSignIn(String uid) async {
    ref.read(biometricLockProvider.notifier).markUnlockedForSession();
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

  void _showDevFirebaseInfo() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Development Firebase Status'),
        content: Text(
          'Firebase is not configured for this build.\n\n'
          'Run `flutterfire configure` and ensure `DefaultFirebaseOptions.currentPlatform` '
          'is passed to `Firebase.initializeApp()`.'
          '${FirebaseConfig.initializationError != null ? '\n\nDetails: ${FirebaseConfig.initializationError}' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentLocale = ref.watch(localeProvider);
    final isBusy = _isPhoneLoading || _isGoogleLoading;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.lg,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - (AppSpacing.lg * 2),
                ),
                child: ResponsiveContainer(
                  maxWidth: 460,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top Brand & Language Selector Row
                        Row(
                          children: [
                            const SukenLogo(size: 46),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${l10n.appNameAmharic} • Suken Beje',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDarkNavy,
                                    ),
                                  ),
                                  Text(
                                    l10n.appTagline,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            SegmentedButton<AppLocale>(
                              showSelectedIcon: false,
                              segments: const [
                                ButtonSegment(
                                  value: AppLocale.english,
                                  label: Text(
                                    'EN',
                                    maxLines: 1,
                                    style: TextStyle(fontSize: 12.5),
                                  ),
                                ),
                                ButtonSegment(
                                  value: AppLocale.amharic,
                                  label: Text(
                                    'አማ',
                                    maxLines: 1,
                                    style: TextStyle(fontSize: 12.5),
                                  ),
                                ),
                              ],
                              selected: {
                                AppLocale.fromCode(currentLocale.languageCode),
                              },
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
                          ],
                        ),

                        const SizedBox(height: AppSpacing.xl),

                        // Main Auth Card
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.xxl),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceWhite,
                            borderRadius: BorderRadius.circular(AppRadius.xl),
                            border: Border.all(color: AppColors.borderLight),
                            boxShadow: AppShadows.card,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.welcomeBackTitle,
                                style:
                                    Theme.of(context).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.signInTitle,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              if (_errorMessage != null) ...[
                                const SizedBox(height: AppSpacing.lg),
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  decoration: BoxDecoration(
                                    color: AppColors.criticalRedBg,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.md),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        color: AppColors.criticalRed,
                                        size: 20,
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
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
                              const SizedBox(height: AppSpacing.xl),
                              PhoneNumberField(
                                controller: _phoneController,
                                enabled: !isBusy,
                                labelText: l10n.phoneNumberLabel,
                                hintText: l10n.phoneNumberHint,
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
                              const SizedBox(height: AppSpacing.lg),
                              PrimaryButton(
                                label: l10n.sendOtpButton,
                                isLoading: _isPhoneLoading,
                                onPressed: isBusy ? null : _sendOtp,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Row(
                                children: [
                                  const Expanded(
                                    child:
                                        Divider(color: AppColors.borderLight),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                    ),
                                    child: Text(
                                      l10n.orDivider,
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const Expanded(
                                    child:
                                        Divider(color: AppColors.borderLight),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              SecondaryButton(
                                label: 'Continue with Email OTP',
                                isLoading: _isGoogleLoading,
                                leading: const Icon(
                                  Icons.email_outlined,
                                  size: 22,
                                  color: AppColors.primaryPurple,
                                ),
                                onPressed: isBusy ? null : _signInWithEmailOtp,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                l10n.newHereHint,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppColors.textMuted),
                              ),
                              TextButton(
                                onPressed: isBusy
                                    ? null
                                    : () => context.push(
                                          AppRoutes.invitationJoin,
                                        ),
                                child: Text(l10n.areYouInvited),
                              ),
                            ],
                          ),
                        ),

                        // Compact, non-intrusive debug-only Firebase indicator
                        if (kDebugMode && !FirebaseConfig.isInitialized) ...[
                          const SizedBox(height: AppSpacing.md),
                          Center(
                            child: InkWell(
                              onTap: _showDevFirebaseInfo,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.warningOrangeBg,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.pill),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.developer_mode_rounded,
                                      size: 14,
                                      color: AppColors.warningOrange,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Dev: Firebase not configured',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textDarkNavy,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ] else
                          const SizedBox(height: AppSpacing.md),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EmailOtpSheet extends StatefulWidget {
  const _EmailOtpSheet();

  @override
  State<_EmailOtpSheet> createState() => _EmailOtpSheetState();
}

class _EmailOtpSheetState extends State<_EmailOtpSheet> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              'Sign in with Email OTP',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'We will send a 6-digit verification code to your email.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (v) {
                if (v == null || !v.trim().contains('@')) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Send Email Code',
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                Navigator.pop(context, _emailCtrl.text.trim().toLowerCase());
              },
            ),
          ],
        ),
      ),
    );
  }
}
