import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/error_formatter.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/authentication/presentation/providers/biometric_lock_provider.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/shared/widgets/suken_logo.dart';

/// Displays a biometric unlock screen over the app when the user is signed in,
/// has enabled app lock, and the device has not yet unlocked the current session.
class BiometricLockGate extends ConsumerStatefulWidget {
  const BiometricLockGate({
    super.key,
    required this.router,
    required this.child,
  });

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<BiometricLockGate> createState() => _BiometricLockGateState();
}

class _BiometricLockGateState extends ConsumerState<BiometricLockGate>
    with WidgetsBindingObserver {
  bool _promptedForCurrentLock = false;
  bool _isUsingEmail = false;
  String? _emailFallbackError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _promptedForCurrentLock = false;
      ref.read(biometricLockProvider.notifier).lockIfEnabled();
    }
  }

  Future<void> _useEmailInstead() async {
    if (_isUsingEmail) return;
    setState(() {
      _isUsingEmail = true;
      _emailFallbackError = null;
    });
    try {
      await ref.read(activeShopIdProvider.notifier).clear();
      await ref.read(authRepositoryProvider).signOut();
      if (mounted) widget.router.go(AppRoutes.login);
    } catch (error) {
      if (mounted) {
        setState(() {
          _emailFallbackError = ErrorFormatter.friendlyMessage(error);
        });
      }
    } finally {
      if (mounted) setState(() => _isUsingEmail = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uid = ref.watch(authStateProvider).valueOrNull;
    final lockState = ref.watch(biometricLockProvider);
    final showLock = uid != null && lockState.shouldShowLock;

    if (showLock && !_promptedForCurrentLock && !lockState.isAuthenticating) {
      _promptedForCurrentLock = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(biometricLockProvider.notifier).unlock();
        }
      });
    } else if (!showLock) {
      _promptedForCurrentLock = false;
    }

    return Stack(
      children: [
        widget.child,
        if (showLock)
          Positioned.fill(
            child: Material(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.brandGradient,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxxl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SukenLogo(size: 84, inverted: true),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          l10n.biometricLockTitle,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          l10n.biometricLockMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        if (lockState.errorMessage != null ||
                            _emailFallbackError != null) ...[
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            _emailFallbackError ?? lockState.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.champagneGold,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xxxl),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: lockState.isAuthenticating
                                ? null
                                : () => ref
                                    .read(biometricLockProvider.notifier)
                                    .unlock(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primaryPurple,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon:
                                const Icon(Icons.fingerprint_rounded, size: 24),
                            label: Text(
                              lockState.isAuthenticating
                                  ? l10n.biometricVerifying
                                  : l10n.biometricUnlockNow,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextButton(
                          onPressed: _isUsingEmail ? null : _useEmailInstead,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white70,
                          ),
                          child: Text(
                            _isUsingEmail
                                ? l10n.biometricVerifying
                                : l10n.biometricEmailFallback,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
