import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/error_formatter.dart';
import 'package:suken_beje/core/utils/ethiopian_phone_utils.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/authentication/presentation/providers/biometric_lock_provider.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';

class InvitationJoinScreen extends ConsumerStatefulWidget {
  const InvitationJoinScreen({super.key});

  @override
  ConsumerState<InvitationJoinScreen> createState() =>
      _InvitationJoinScreenState();
}

class _InvitationJoinScreenState extends ConsumerState<InvitationJoinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contactController = TextEditingController();
  final _codeController = TextEditingController();
  bool _byEmail = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _contactController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _joinShop() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final contact = _contactController.text.trim();
    final email = _byEmail ? contact.toLowerCase() : null;
    final phoneNumber =
        _byEmail ? null : EthiopianPhoneUtils.normalize(contact);
    if (!_byEmail && phoneNumber == null) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final shopId =
          await ref.read(apiAuthRepositoryProvider).verifyInvitationCode(
                email: email,
                phoneNumber: phoneNumber,
                code: _codeController.text,
              );
      if (!mounted) return;

      ref.read(biometricLockProvider.notifier).markUnlockedForSession();
      await ref.read(activeShopIdProvider.notifier).selectShop(shopId);
      ref.invalidate(userShopsProvider);
      if (!mounted) return;
      context.go(AppRoutes.dashboard);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = ErrorFormatter.friendlyMessage(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.invitationJoinTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ResponsiveContainer(
            maxWidth: 460,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.invitationJoinSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: true,
                        icon: const Icon(Icons.email_outlined, size: 18),
                        label: Text(l10n.email),
                      ),
                      ButtonSegment(
                        value: false,
                        icon: const Icon(Icons.phone_outlined, size: 18),
                        label: Text(l10n.phoneNumberLabel),
                      ),
                    ],
                    selected: {_byEmail},
                    onSelectionChanged: _isSubmitting
                        ? null
                        : (selection) {
                            setState(() {
                              _byEmail = selection.first;
                              _contactController.clear();
                              _errorMessage = null;
                            });
                          },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _contactController,
                    keyboardType: _byEmail
                        ? TextInputType.emailAddress
                        : TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: _byEmail
                          ? l10n.invitationEmailLabel
                          : l10n.invitationPhoneLabel,
                      prefixIcon: Icon(
                        _byEmail ? Icons.email_outlined : Icons.phone_outlined,
                      ),
                    ),
                    validator: (value) {
                      final contact = value?.trim() ?? '';
                      if (_byEmail) {
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(contact)) {
                          return l10n.invalidEmailAddress;
                        }
                      } else if (!EthiopianPhoneUtils.isValid(contact)) {
                        return l10n.phoneValidationInvalid;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _codeController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    maxLength: 6,
                    decoration: InputDecoration(
                      labelText: l10n.invitationCodeLabel,
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                    ),
                    validator: (value) {
                      if (value == null ||
                          !RegExp(r'^\d{6}$').hasMatch(value)) {
                        return l10n.invitationCodeInvalid;
                      }
                      return null;
                    },
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: l10n.joinShopButton,
                    isLoading: _isSubmitting,
                    onPressed: _isSubmitting ? null : _joinShop,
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
