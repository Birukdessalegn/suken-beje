import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/error_formatter.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/authentication/presentation/providers/biometric_lock_provider.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';
import 'package:suken_beje/shared/widgets/suken_logo.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    required this.verificationId,
    this.resendToken,
    this.isLinking = false,
    this.isEmailOtp = false,
  });

  final String phoneNumber;
  final String verificationId;
  final int? resendToken;
  final bool isLinking;
  final bool isEmailOtp;

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  static const int _otpLength = 6;
  late final List<TextEditingController> _digitControllers;
  late final List<FocusNode> _focusNodes;
  late String _verificationId;
  int? _resendToken;
  Timer? _timer;
  int _secondsRemaining = 60;
  bool _isVerifying = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _digitControllers = List.generate(_otpLength, (_) => TextEditingController());
    _focusNodes = List.generate(_otpLength, (_) => FocusNode());
    _verificationId = widget.verificationId;
    _resendToken = widget.resendToken;
    _startCountdown();
  }

  String get _otpCode => _digitControllers.map((c) => c.text.trim()).join();

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsRemaining = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        if (mounted) setState(() => _secondsRemaining = 0);
      } else {
        if (mounted) setState(() => _secondsRemaining--);
      }
    });
  }

  void _onDigitChanged(int index, String value) {
    if (value.length > 1) {
      // Handle paste of full 6-digit code
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (var i = 0; i < _otpLength; i++) {
        _digitControllers[i].text = i < digits.length ? digits[i] : '';
      }
      final nextIndex =
          digits.length >= _otpLength ? _otpLength - 1 : digits.length;
      _focusNodes[nextIndex].requestFocus();
      return;
    }

    if (value.isNotEmpty && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _verifyOtp() async {
    final l10n = AppLocalizations.of(context);
    final code = _otpCode;
    if (code.length != _otpLength) {
      setState(() => _errorMessage = l10n.otpInvalid);
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(authRepositoryProvider);
      final apiAuth = ref.read(apiAuthRepositoryProvider);
      if (widget.isLinking) {
        if (widget.isEmailOtp) {
          await apiAuth.linkEmailVerify(email: widget.phoneNumber, code: code);
        } else {
          await repo.linkPhoneCredential(
            verificationId: _verificationId,
            smsCode: code,
          );
        }
        if (!mounted) return;
        ref.invalidate(currentUserProfileProvider);
        context.pop(true);
        return;
      }

      final uid = widget.isEmailOtp
          ? await apiAuth.verifyEmailOtp(email: widget.phoneNumber, code: code)
          : await repo.verifyOtp(
              verificationId: _verificationId,
              smsCode: code,
            );
      if (!mounted) return;
      ref.read(biometricLockProvider.notifier).markUnlockedForSession();

      final profile = await repo.getUserProfile(uid);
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
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        _errorMessage = ErrorFormatter.friendlyMessage(e);
      });
    }
  }

  Future<void> _resendOtp() async {
    if (_secondsRemaining > 0) return;
    setState(() => _errorMessage = null);

    if (widget.isEmailOtp) {
      try {
        await ref
            .read(apiAuthRepositoryProvider)
            .sendEmailOtp(widget.phoneNumber);
        if (mounted) _startCountdown();
      } catch (e) {
        if (mounted) {
          setState(() => _errorMessage = ErrorFormatter.friendlyMessage(e));
        }
      }
      return;
    }

    await ref.read(authRepositoryProvider).verifyPhoneNumber(
          phoneNumber: widget.phoneNumber,
          forceResendingToken: _resendToken,
          onCodeSent: (newVerificationId, newResendToken) {
            if (!mounted) return;
            setState(() {
              _verificationId = newVerificationId;
              _resendToken = newResendToken;
            });
            _startCountdown();
          },
          onVerificationFailed: (message) {
            if (!mounted) return;
            setState(() => _errorMessage = message);
          },
          onAutoVerified: (_) {},
        );
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _digitControllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.otpTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: ResponsiveContainer(
            maxWidth: 460,
            child: Container(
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
                  const Center(child: SukenLogo(size: 56)),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.otpTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.otpSubtitle(widget.phoneNumber),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // 6-digit OTP boxes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_otpLength, (index) {
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: index == 0 ? 0 : 4,
                            right: index == _otpLength - 1 ? 0 : 4,
                          ),
                          child: SizedBox(
                            height: 54,
                            child: TextField(
                              controller: _digitControllers[index],
                              focusNode: _focusNodes[index],
                              enabled: !_isVerifying,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              maxLength: 6,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDarkNavy,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: InputDecoration(
                                counterText: '',
                                contentPadding: EdgeInsets.zero,
                                filled: true,
                                fillColor: AppColors.backgroundWhite,
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                  borderSide: const BorderSide(
                                    color: AppColors.borderLight,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                  borderSide: const BorderSide(
                                    color: AppColors.primaryPurple,
                                    width: 2,
                                  ),
                                ),
                              ),
                              onChanged: (value) =>
                                  _onDigitChanged(index, value),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.criticalRedBg,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.criticalRed,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.xxl),
                  PrimaryButton(
                    label: l10n.verifyOtpButton,
                    isLoading: _isVerifying,
                    onPressed: _isVerifying ? null : _verifyOtp,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextButton(
                    onPressed: _secondsRemaining == 0 && !_isVerifying
                        ? _resendOtp
                        : null,
                    child: Text(
                      _secondsRemaining > 0
                          ? l10n.resendOtpCountdown(_secondsRemaining)
                          : l10n.resendOtpButton,
                    ),
                  ),
                  TextButton(
                    onPressed: _isVerifying ? null : () => context.pop(),
                    child: Text(
                      l10n.changePhoneNumber,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
