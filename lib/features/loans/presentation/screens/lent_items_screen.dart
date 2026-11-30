import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/core/utils/error_formatter.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/loans/domain/entities/item_loan.dart';
import 'package:suken_beje/features/loans/presentation/providers/loan_providers.dart';
import 'package:suken_beje/features/loans/presentation/widgets/lend_item_sheet.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/curved_purple_header.dart';
import 'package:suken_beje/shared/widgets/state_widgets.dart';

class LentItemsScreen extends ConsumerStatefulWidget {
  const LentItemsScreen({super.key});

  @override
  ConsumerState<LentItemsScreen> createState() => _LentItemsScreenState();
}

class _LentItemsScreenState extends ConsumerState<LentItemsScreen> {
  LoanStatus? _filter = LoanStatus.lent;

  Future<void> _handleMarkPaid(ItemLoan loan) async {
    final method = await showModalBottomSheet<PaymentMethod>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              child: Text(
                'Settle Deal (${CurrencyFormatter.formatEtb(loan.agreedTotalMinor)})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final m in PaymentMethod.values)
              ListTile(
                leading: const Icon(
                  Icons.payments_outlined,
                  color: AppColors.primaryPurple,
                ),
                title: Text(m.displayName),
                onTap: () => Navigator.pop(ctx, m),
              ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
    if (method == null || !mounted) return;

    final uid = ref.read(authRepositoryProvider).currentUid;
    final profile = ref.read(currentUserProfileProvider).valueOrNull;
    if (uid == null) return;

    try {
      await ref.read(loanRepositoryProvider).markAsPaid(
            loan: loan,
            paymentMethod: method,
            actorId: uid,
            actorName: profile?.fullName,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Deal settled with ${loan.borrowerShopName} (${method.displayName}).',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorFormatter.friendlyMessage(e))),
        );
      }
    }
  }

  Future<void> _handleMarkReturned(ItemLoan loan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mark as Returned?'),
        content: Text(
          'Restore ${loan.quantity} ${loan.unit} of ${loan.productName} back to inventory?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Return to Stock'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final uid = ref.read(authRepositoryProvider).currentUid;
    if (uid == null) return;

    try {
      await ref.read(loanRepositoryProvider).markAsReturned(
            loan: loan,
            actorId: uid,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Item returned and stock restored.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorFormatter.friendlyMessage(e))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final loansAsync = ref.watch(shopLoansProvider);
    final outstandingMinor = ref.watch(outstandingLoansTotalMinorProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => LendItemSheet.show(context),
        backgroundColor: AppColors.primaryPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.handshake_outlined),
        label: const Text('Lend Item'),
      ),
      body: Column(
        children: [
          const CurvedPurpleHeader(
            title: 'Neighbor Loans',
            showBackButton: true,
          ),
          Expanded(
            child: loansAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorStateWidget(
                message: e.toString(),
                onRetry: () => ref.invalidate(shopLoansProvider),
              ),
              data: (loans) {
                final filtered = _filter == null
                    ? loans
                    : loans.where((l) => l.status == _filter).toList();

                return ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    96,
                  ),
                  children: [
                    // Outstanding Deal Value Card
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceChampagne,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: AppColors.champagneGold,
                            child: Icon(
                              Icons.handshake_rounded,
                              color: AppColors.textDarkNavy,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Outstanding Deal Value',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.formatEtb(
                                    outstandingMinor,
                                    currencyLabel: l10n.currencyEtb,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textDarkNavy,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final status in LoanStatus.values)
                            Padding(
                              padding:
                                  const EdgeInsets.only(right: AppSpacing.sm),
                              child: ChoiceChip(
                                selected: _filter == status,
                                label: Text(status.displayName),
                                onSelected: (_) =>
                                    setState(() => _filter = status),
                              ),
                            ),
                          ChoiceChip(
                            selected: _filter == null,
                            label: const Text('All'),
                            onSelected: (_) => setState(() => _filter = null),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    if (filtered.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.xxl),
                        child: EmptyStateWidget(
                          title: 'No neighbor loans here',
                          subtitle:
                              'Lend items to neighbor shops at an agreed deal price and settle when paid or returned.',
                          icon: Icons.handshake_outlined,
                        ),
                      )
                    else
                      for (final loan in filtered)
                        _LoanCard(
                          loan: loan,
                          currencyLabel: l10n.currencyEtb,
                          onMarkPaid: () => _handleMarkPaid(loan),
                          onMarkReturned: () => _handleMarkReturned(loan),
                        ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  const _LoanCard({
    required this.loan,
    required this.currencyLabel,
    required this.onMarkPaid,
    required this.onMarkReturned,
  });

  final ItemLoan loan;
  final String currencyLabel;
  final VoidCallback onMarkPaid;
  final VoidCallback onMarkReturned;

  @override
  Widget build(BuildContext context) {
    final qtyDisplay = loan.quantity % 1 == 0
        ? loan.quantity.toInt().toString()
        : loan.quantity.toStringAsFixed(1);

    final (Color badgeFg, Color badgeBg) = switch (loan.status) {
      LoanStatus.lent => (AppColors.warningOrange, AppColors.warningOrangeBg),
      LoanStatus.paid => (AppColors.positiveGreen, AppColors.positiveGreenBg),
      LoanStatus.returned => (
          AppColors.primaryPurple,
          AppColors.surfaceLightPurple
        ),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  loan.borrowerShopName,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDarkNavy,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  loan.status.displayName,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${loan.productName} • $qtyDisplay ${loan.unit} @ ${CurrencyFormatter.formatEtb(loan.agreedUnitPriceMinor, currencyLabel: currencyLabel)}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateTimeUtils.formatAddisAbaba(loan.lentAt, pattern: 'MMM d, y'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                CurrencyFormatter.formatEtb(
                  loan.agreedTotalMinor,
                  currencyLabel: currencyLabel,
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryPurple,
                ),
              ),
            ],
          ),
          if (loan.isLent) ...[
            const Divider(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onMarkReturned,
                    icon: const Icon(Icons.assignment_return_outlined, size: 17),
                    label: const Text('Returned'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onMarkPaid,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.positiveGreen,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 17),
                    label: const Text('Mark Paid'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
