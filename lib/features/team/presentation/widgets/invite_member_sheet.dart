import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/ethiopian_phone_utils.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/features/team/presentation/providers/team_providers.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';

class InviteMemberSheet extends ConsumerStatefulWidget {
  const InviteMemberSheet({super.key});

  @override
  ConsumerState<InviteMemberSheet> createState() => _InviteMemberSheetState();
}

class _InviteMemberSheetState extends ConsumerState<InviteMemberSheet> {
  final _formKey = GlobalKey<FormState>();
  final _contactController = TextEditingController();
  bool _byPhone = true;
  ShopRole _selectedRole = ShopRole.salesPerson;
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final shop = ref.read(activeShopProvider);
    final uid = ref.read(authRepositoryProvider).currentUid;
    if (shop == null || uid == null) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      String? phone;
      String? email;
      if (_byPhone) {
        phone = EthiopianPhoneUtils.normalize(_contactController.text);
      } else {
        email = _contactController.text.trim().toLowerCase();
      }

      await ref.read(teamRepositoryProvider).createInvitation(
            shopId: shop.id,
            role: _selectedRole,
            invitedBy: uid,
            phoneNumber: phone,
            email: email,
          );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Invite Team Member',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: true,
                      icon: Icon(Icons.phone_outlined, size: 18),
                      label: Text('Phone (+251)'),
                    ),
                    ButtonSegment(
                      value: false,
                      icon: Icon(Icons.email_outlined, size: 18),
                      label: Text('Email'),
                    ),
                  ],
                  selected: {_byPhone},
                  onSelectionChanged: (s) {
                    setState(() {
                      _byPhone = s.first;
                      _contactController.clear();
                      _error = null;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _contactController,
                  keyboardType: _byPhone
                      ? TextInputType.phone
                      : TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText:
                        _byPhone ? 'Ethiopian Phone Number' : 'Email Address',
                    hintText:
                        _byPhone ? '0911 234 567' : 'employee@example.com',
                    prefixIcon: Icon(
                      _byPhone ? Icons.phone_outlined : Icons.email_outlined,
                    ),
                  ),
                  validator: (val) {
                    final v = val?.trim() ?? '';
                    if (_byPhone) {
                      if (!EthiopianPhoneUtils.isValid(v)) {
                        return 'Enter a valid Ethiopian phone number';
                      }
                    } else {
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
                        return 'Enter a valid email address';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Assign Role',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                RadioGroup<ShopRole>(
                  groupValue: _selectedRole,
                  onChanged: (val) {
                    if (!_isSubmitting && val != null) {
                      setState(() => _selectedRole = val);
                    }
                  },
                  child: Column(
                    children: [
                      for (final role in [
                        ShopRole.salesPerson,
                        ShopRole.inventoryManager,
                        ShopRole.owner,
                      ])
                        RadioListTile<ShopRole>(
                          value: role,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            role.displayName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            _roleDescription(role),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: AppColors.criticalRed,
                      fontSize: 12.5,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: 'Send Invitation',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _roleDescription(ShopRole role) {
    switch (role) {
      case ShopRole.salesPerson:
        return 'Create sales & view stock; cannot see cost prices or profit';
      case ShopRole.inventoryManager:
        return 'Manage products, categories & stock; no team/settings access';
      case ShopRole.owner:
        return 'Full access to all shop features, team & financial reports';
    }
  }
}
