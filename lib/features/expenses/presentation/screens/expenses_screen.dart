import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/expenses/presentation/providers/expense_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';
import 'package:suken_beje/shared/widgets/app_text_fields.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';
import 'package:suken_beje/shared/widgets/state_widgets.dart';

class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final expensesAsync = ref.watch(shopExpensesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.expensesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddExpenseSheet(context),
        backgroundColor: AppColors.primaryPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addExpense),
      ),
      body: expensesAsync.when(
        loading: () => const LoadingIndicator(),
        error: (err, _) => ErrorStateWidget(
          message: err.toString(),
          onRetry: () => ref.invalidate(shopExpensesProvider),
        ),
        data: (expenses) {
          final totalMinor = expenses.fold<int>(
            0,
            (sum, e) => sum + e.amountMinor,
          );

          return ResponsiveContainer(
            maxWidth: 760,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.md,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: AppShadows.card,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.totalExpenses,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          CurrencyFormatter.formatEtb(
                            totalMinor,
                            currencyLabel: l10n.currencyEtb,
                          ),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.criticalRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: expenses.isEmpty
                      ? EmptyStateWidget(
                          title: l10n.expensesTitle,
                          subtitle: l10n.noExpensesYet,
                          icon: Icons.receipt_outlined,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            AppSpacing.xs,
                            AppSpacing.xl,
                            96,
                          ),
                          itemCount: expenses.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final expense = expenses[index];
                            return _ExpenseCard(
                              expense: expense,
                              onDelete: () => _confirmDelete(
                                context,
                                ref,
                                expense,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openAddExpenseSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _AddExpenseSheet(),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Expense expense,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.deleteExpenseConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.criticalRed,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(expenseRepositoryProvider).deleteExpense(
            shopId: expense.shopId,
            expenseId: expense.id,
          );
    }
  }
}

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard({
    required this.expense,
    required this.onDelete,
  });

  final Expense expense;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.criticalRedBg,
            child: Icon(
              Icons.money_off_rounded,
              color: AppColors.criticalRed,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${expense.category} • ${DateTimeUtils.formatAddisAbaba(expense.incurredAt, pattern: 'MMM d, yyyy')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            '-${CurrencyFormatter.formatEtb(expense.amountMinor, currencyLabel: l10n.currencyEtb)}',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.criticalRed,
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: AppColors.textMuted,
            ),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _AddExpenseSheet extends ConsumerStatefulWidget {
  const _AddExpenseSheet();

  @override
  ConsumerState<_AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends ConsumerState<_AddExpenseSheet> {
  static const List<String> _categories = [
    'Rent',
    'Utilities',
    'Salary',
    'Transport',
    'Supplies',
    'Other',
  ];

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedCategory = 'Rent';
  DateTime _incurredAt = DateTime.now();
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final shop = ref.read(activeShopProvider);
    final uid = ref.read(authRepositoryProvider).currentUid;
    if (shop == null || uid == null) return;

    setState(() => _isSaving = true);
    try {
      final major = double.tryParse(_amountController.text.trim()) ?? 0;
      await ref.read(expenseRepositoryProvider).createExpense(
            shopId: shop.id,
            title: _titleController.text.trim(),
            category: _selectedCategory,
            amountMinor: CurrencyFormatter.toMinorUnits(major),
            incurredAt: _incurredAt,
            recordedBy: uid,
            notes: _notesController.text.trim().isEmpty
                ? null
                : _notesController.text.trim(),
          );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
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
                l10n.addExpense,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.lg),
              CustomTextField(
                controller: _titleController,
                enabled: !_isSaving,
                labelText: l10n.expenseTitleLabel,
                textCapitalization: TextCapitalization.sentences,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.expenseTitleLabel
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              CustomTextField(
                controller: _amountController,
                enabled: !_isSaving,
                labelText: l10n.expenseAmountLabel,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                validator: (v) {
                  final parsed = double.tryParse(v ?? '');
                  if (parsed == null || parsed <= 0) {
                    return l10n.priceValidation;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.expenseCategoryLabel,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: AppSpacing.sm,
                children: _categories.map((cat) {
                  return ChoiceChip(
                    selected: _selectedCategory == cat,
                    label: Text(cat),
                    onSelected: _isSaving
                        ? null
                        : (_) => setState(() => _selectedCategory = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: _isSaving
                    ? null
                    : () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _incurredAt,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now().add(const Duration(days: 1)),
                        );
                        if (picked != null && mounted) {
                          setState(() => _incurredAt = picked);
                        }
                      },
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(
                  '${l10n.expenseDateLabel}: ${DateTimeUtils.formatAddisAbaba(_incurredAt.toUtc(), pattern: 'MMM d, yyyy')}',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              CustomTextField(
                controller: _notesController,
                enabled: !_isSaving,
                labelText: l10n.reasonLabel,
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: l10n.save,
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
