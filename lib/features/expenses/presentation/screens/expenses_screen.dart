import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/core/utils/error_formatter.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense_reminder.dart';
import 'package:suken_beje/features/expenses/presentation/providers/expense_providers.dart';
import 'package:suken_beje/features/expenses/presentation/widgets/expense_form_sheet.dart';
import 'package:suken_beje/features/expenses/presentation/widgets/monthly_bill_sheet.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/curved_purple_header.dart';
import 'package:suken_beje/shared/widgets/state_widgets.dart';

class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canManage = ref.watch(canManageExpensesProvider);
    if (!canManage) {
      return Scaffold(
        appBar: AppBar(title: const Text('Expenses')),
        body: const EmptyStateWidget(
          title: 'Owner Access Required',
          subtitle: 'Only shop owners can view and manage operating expenses.',
          icon: Icons.lock_outline_rounded,
        ),
      );
    }

    final expensesAsync = ref.watch(shopExpensesProvider);
    final reminders =
        ref.watch(shopExpenseRemindersProvider).valueOrNull ?? const [];

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Expense'),
      ),
      body: Column(
        children: [
          CurvedPurpleHeader(
            title: 'Expenses',
            showBackButton: true,
            actions: [
              TextButton.icon(
                onPressed: () async {
                  final saved = await MonthlyBillSheet.show(context);
                  if (saved == true && context.mounted) {
                    await _showSavedDialog(
                      context,
                      'Monthly bill reminder saved.',
                    );
                  }
                },
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                icon: const Icon(Icons.event_repeat_rounded, size: 18),
                label: const Text('Monthly Bill'),
              ),
            ],
          ),
          Expanded(
            child: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(shopExpensesProvider),
        ),
        data: (expenses) {
          if (expenses.isEmpty && reminders.isEmpty) {
            return const EmptyStateWidget(
              title: 'No expenses recorded',
              subtitle:
                  'Track rent, utilities, salaries, and transport to calculate accurate Net Profit.',
              icon: Icons.receipt_long_outlined,
            );
          }

          final totalMinor = expenses.fold<int>(
            0,
            (sum, e) => sum + e.amountMinor,
          );
          final nowAddis = DateTimeUtils.toAddisAbaba(DateTimeUtils.nowUtc());

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              96,
            ),
            children: [
              if (reminders.isNotEmpty) ...[
                Text(
                  'Monthly Bills',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final reminder in reminders)
                  _MonthlyReminderCard(
                    reminder: reminder,
                    nowAddis: nowAddis,
                    currencyLabel: l10n.currencyEtb,
                    onPay: () => _payReminder(context, ref, reminder),
                    onDelete: () =>
                        ref.read(expenseRepositoryProvider).deleteExpenseReminder(
                              shopId: reminder.shopId,
                              reminderId: reminder.id,
                            ),
                  ),
                const SizedBox(height: AppSpacing.md),
              ],
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.criticalRedBg,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppColors.criticalRed,
                      child: Icon(
                        Icons.money_off_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Recorded Expenses',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            CurrencyFormatter.formatEtb(
                              totalMinor,
                              currencyLabel: l10n.currencyEtb,
                            ),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.criticalRed,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final expense in expenses) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Material(
                    color: AppColors.surfaceWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      side: const BorderSide(color: AppColors.borderLight),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                    onTap: () => _openForm(context, existing: expense),
                    title: Text(
                      expense.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${expense.category} • ${DateTimeUtils.formatAddisAbaba(expense.incurredAt, pattern: 'MMM d, y')}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          CurrencyFormatter.formatEtb(
                            expense.amountMinor,
                            currencyLabel: l10n.currencyEtb,
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.criticalRed,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: AppColors.textMuted,
                          ),
                          onPressed: () =>
                              _confirmDelete(context, ref, expense),
                        ),
                      ],
                    ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {Expense? existing}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ExpenseFormSheet(existing: existing),
    );
    if (saved == true && context.mounted) {
      await _showSavedDialog(context, 'Expense saved.');
    }
  }

  Future<void> _showSavedDialog(BuildContext context, String message) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.positiveGreen,
          size: 44,
        ),
        title: const Text('Saved!'),
        content: Text(message, textAlign: TextAlign.center),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Expense expense,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense?'),
        content: Text('Delete "${expense.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.criticalRed,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(expenseRepositoryProvider).deleteExpense(
            shopId: expense.shopId,
            expenseId: expense.id,
          );
    }
  }

  Future<void> _payReminder(
    BuildContext context,
    WidgetRef ref,
    ExpenseReminder reminder,
  ) async {
    final uid = ref.read(authRepositoryProvider).currentUid;
    if (uid == null) return;
    try {
      await ref.read(expenseRepositoryProvider).markReminderPaid(
            reminder: reminder,
            recordedBy: uid,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${reminder.title} recorded as paid for this month.'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorFormatter.friendlyMessage(e))),
        );
      }
    }
  }
}

class _MonthlyReminderCard extends StatelessWidget {
  const _MonthlyReminderCard({
    required this.reminder,
    required this.nowAddis,
    required this.currencyLabel,
    required this.onPay,
    required this.onDelete,
  });

  final ExpenseReminder reminder;
  final DateTime nowAddis;
  final String currencyLabel;
  final VoidCallback onPay;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isPaid = reminder.isPaidForMonth(nowAddis);
    final isDue = reminder.isDueOrUpcoming(nowAddis);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDue ? AppColors.warningOrangeBg : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: isDue
              ? AppColors.warningOrange.withValues(alpha: 0.45)
              : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  'Due ${DateFormat('dd/MM/yyyy').format(reminder.nextDueDate)} • ${CurrencyFormatter.formatEtb(reminder.amountMinor, currencyLabel: currencyLabel)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (isPaid)
            const Chip(
              label: Text('Paid'),
              backgroundColor: AppColors.positiveGreenBg,
              labelStyle: TextStyle(
                color: AppColors.positiveGreen,
                fontWeight: FontWeight.w700,
              ),
            )
          else
            ElevatedButton(
              onPressed: onPay,
              style: ElevatedButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              child: const Text('Pay & Record'),
            ),
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 19,
              color: AppColors.textMuted,
            ),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
