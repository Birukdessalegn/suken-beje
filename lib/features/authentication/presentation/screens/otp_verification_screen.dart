import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    required this.verificationId,
    this.resendToken,
    this.isLinking = false,
  });

  final String phoneNumber;
  final String verificationId;
  final int? resendToken;
  final bool isLinking;

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final _otpController = TextEditingController();
  late String _verificationId;
  int? _resendToken;
  Timer? _timer;
  int _secondsRemaining = 60;
  bool _isVerifying = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _verificationId = widget.verificationId;
    _resendToken = widget.resendToken;
    _startCountdown();
  }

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

  Future<void> _verifyOtp() async {
    final l10n = AppLocalizations.of(context);
    final code = _otpController.text.trim();
    if (code.length != 6) {
      setState(() => _errorMessage = l10n.otpInvalid);
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(authRepositoryProvider);
      if (widget.isLinking) {
        await repo.linkPhoneCredential(
          verificationId: _verificationId,
          smsCode: code,
        );
        if (!mounted) return;
        ref.invalidate(currentUserProfileProvider);
        context.pop(true);
        return;
      }

      final uid = await repo.verifyOtp(
        verificationId: _verificationId,
        smsCode: code,
      );
      if (!mounted) return;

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
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _resendOtp() async {
    if (_secondsRemaining > 0) return;
    setState(() => _errorMessage = null);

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
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.otpTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.otpSubtitle(widget.phoneNumber),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _otpController,
                enabled: !_isVerifying,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 6,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 12,
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  hintText: '••••••',
                  counterText: '',
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.criticalRedBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: AppColors.criticalRed,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isVerifying ? null : _verifyOtp,
                child: _isVerifying
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : Text(l10n.verifyOtpButton),
              ),
              const SizedBox(height: 16),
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
            ],
          ),
        ),
      ),
    );
  }
}
