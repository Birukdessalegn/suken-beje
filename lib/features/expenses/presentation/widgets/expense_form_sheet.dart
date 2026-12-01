import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/core/utils/error_formatter.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/expenses/presentation/providers/expense_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';
import 'package:uuid/uuid.dart';

class ExpenseFormSheet extends ConsumerStatefulWidget {
  const ExpenseFormSheet({super.key, this.existing});

  final Expense? existing;

  @override
  ConsumerState<ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends ConsumerState<ExpenseFormSheet> {
  static const String _otherSentinel = '__other__';

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _customCategoryController = TextEditingController();
  final _notesController = TextEditingController();

  late String _selectedCategory;
  late DateTime _incurredAtUtc;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _titleController.text = e.title;
      _amountController.text =
          CurrencyFormatter.toMajorUnits(e.amountMinor).toStringAsFixed(2);
      _notesController.text = e.notes ?? '';
      _incurredAtUtc = e.incurredAt;
      if (ExpenseCategories.defaults.contains(e.category)) {
        _selectedCategory = e.category;
      } else {
        _selectedCategory = _otherSentinel;
        _customCategoryController.text = e.category;
      }
    } else {
      _selectedCategory = ExpenseCategories.defaults.first;
      _incurredAtUtc = DateTimeUtils.nowUtc();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _customCategoryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final addis = DateTimeUtils.toAddisAbaba(_incurredAtUtc);
    final picked = await showDatePicker(
      context: context,
      initialDate: addis,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null && mounted) {
      setState(() {
        _incurredAtUtc =
            DateTime.utc(picked.year, picked.month, picked.day, 12);
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final shop = ref.read(activeShopProvider);
    final uid = ref.read(authRepositoryProvider).currentUid;
    if (shop == null || uid == null) return;

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final amountMajor = double.tryParse(_amountController.text.trim()) ?? 0;
      final amountMinor = CurrencyFormatter.toMinorUnits(amountMajor);
      final category = _selectedCategory == _otherSentinel
          ? _customCategoryController.text.trim()
          : _selectedCategory;
      final now = DateTimeUtils.nowUtc();
      final repo = ref.read(expenseRepositoryProvider);

      final expense = Expense(
        id: widget.existing?.id ?? const Uuid().v4(),
        shopId: shop.id,
        title: _titleController.text.trim(),
        category: category,
        amountMinor: amountMinor,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        incurredAt: _incurredAtUtc,
        recordedBy: widget.existing?.recordedBy ?? uid,
        createdAt: widget.existing?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.existing == null) {
        await repo.createExpense(expense);
      } else {
        await repo.updateExpense(expense);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = ErrorFormatter.friendlyMessage(e);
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
                  widget.existing == null ? 'Add Expense' : 'Edit Expense',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _titleController,
                  enabled: !_isSaving,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Expense Title',
                    hintText: 'e.g. Monthly Shop Rent',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter an expense title'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    ...ExpenseCategories.defaults.map(
                      (c) => DropdownMenuItem(value: c, child: Text(c)),
                    ),
                    const DropdownMenuItem(
                      value: _otherSentinel,
                      child: Text('Other (Write your own)'),
                    ),
                  ],
                  onChanged: _isSaving
                      ? null
                      : (val) {
                          if (val != null) {
                            setState(() => _selectedCategory = val);
                          }
                        },
                ),
                if (_selectedCategory == _otherSentinel) ...[
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _customCategoryController,
                    enabled: !_isSaving,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Custom Category',
                    ),
                    validator: (v) {
                      if (_selectedCategory == _otherSentinel &&
                          (v == null || v.trim().isEmpty)) {
                        return 'Please enter a category';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _amountController,
                        enabled: !_isSaving,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Amount (ETB)',
                        ),
                        validator: (v) {
                          final parsed = double.tryParse(v ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Enter amount > 0';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: InkWell(
                        onTap: _isSaving ? null : _pickDate,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Date'),
                          child: Text(
                            DateTimeUtils.formatAddisAbaba(
                              _incurredAtUtc,
                              pattern: 'MMM d, y',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _notesController,
                  enabled: !_isSaving,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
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
                  label: widget.existing == null
                      ? 'Save Expense'
                      : 'Update Expense',
                  isLoading: _isSaving,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
