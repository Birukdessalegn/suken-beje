import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/core/utils/error_formatter.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense_reminder.dart';
import 'package:suken_beje/features/expenses/presentation/providers/expense_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/shared/widgets/app_buttons.dart';
import 'package:uuid/uuid.dart';

class MonthlyBillSheet extends ConsumerStatefulWidget {
  const MonthlyBillSheet({super.key, this.existing});

  final ExpenseReminder? existing;

  static Future<bool?> show(
    BuildContext context, {
    ExpenseReminder? existing,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => MonthlyBillSheet(existing: existing),
    );
  }

  @override
  ConsumerState<MonthlyBillSheet> createState() => _MonthlyBillSheetState();
}

class _MonthlyBillSheetState extends ConsumerState<MonthlyBillSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _category = ExpenseCategories.defaults.first;
  late DateTime _dueDate;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _titleCtrl.text = existing.title;
      _amountCtrl.text =
          CurrencyFormatter.toMajorUnits(existing.amountMinor).toStringAsFixed(2);
      _category = existing.category;
      _dueDate = existing.nextDueDate;
    } else {
      final now = DateTime.now();
      _dueDate = DateTime(now.year, now.month, now.day);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _dueDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final shop = ref.read(activeShopProvider);
    if (shop == null) {
      setState(() => _error = 'No active shop selected.');
      return;
    }

    final now = DateTimeUtils.nowUtc();
    final amountMinor =
        CurrencyFormatter.toMinorUnits(double.parse(_amountCtrl.text.trim()));

    final reminder = ExpenseReminder(
      id: widget.existing?.id ?? const Uuid().v4(),
      shopId: shop.id,
      title: _titleCtrl.text.trim(),
      category: _category,
      amountMinor: amountMinor,
      dayOfMonth: _dueDate.day,
      nextDueDate: _dueDate,
      isActive: true,
      lastPaidYearMonth: widget.existing?.lastPaidYearMonth,
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      await ref.read(expenseRepositoryProvider).saveExpenseReminder(reminder);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _error = ErrorFormatter.friendlyMessage(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd/MM/yyyy').format(_dueDate);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null
                    ? 'Add Monthly Bill Reminder'
                    : 'Edit Monthly Bill Reminder',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Repeats monthly from the due date you pick (DD/MM/YYYY).',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Bill Name (e.g. Shop Rent, Electric Bill)',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ExpenseCategories.defaults
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _amountCtrl,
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
                        final val = double.tryParse(v?.trim() ?? '');
                        if (val == null || val <= 0) return 'Invalid amount';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: InkWell(
                      onTap: _isSaving ? null : _pickDueDate,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Due Date (DD/MM/YYYY)',
                          suffixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                        ),
                        child: Text(
                          formattedDate,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  _error!,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: 'Save Monthly Bill',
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
