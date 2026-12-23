import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/error_messages.dart';
import '../../core/l10n/l10n.dart';
import '../../core/l10n/model_labels.dart';
import '../../core/utils/mm_time.dart';
import '../../data/repositories/expense_repository.dart';
import '../../domain/models/expense.dart';
import '../../domain/models/expense_category.dart';
import '../../domain/models/expense_input.dart';
import '../../providers.dart';
import 'widgets/category_icon.dart';
import 'widgets/category_name_dialog.dart';
import 'widgets/delete_expense_dialog.dart';
import '../sync/widgets/read_only_banner.dart';

class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({super.key, this.expenseId, this.initialDate});

  final String? expenseId;
  final String? initialDate;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  late String _date;
  ExpenseCategory _category = ExpenseCategory.electricity;
  Expense? _existing;
  bool _loading = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDate;
    _date = initial != null && MmtTime.isValidDate(initial)
        ? initial
        : MmtTime.today();
    _dateController.text = _date;

    final expenseId = widget.expenseId;
    if (expenseId != null) {
      _loading = true;
      _load(expenseId);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _load(String expenseId) async {
    final expense = await ref
        .read(expenseRepositoryProvider)
        .getById(expenseId);

    if (!mounted) return;

    if (expense == null || expense.isDeleted) {
      setState(() => _loading = false);
      _showMessage(context.l10n.expenseNotFound);
      _close(_date);
      return;
    }

    setState(() {
      _existing = expense;
      _date = expense.date;
      _dateController.text = expense.date;
      _category = expense.category;
      _amountController.text = expense.amount.toString();
      _noteController.text = expense.note ?? '';
      _loading = false;
    });
  }

  Future<void> _pickDate() async {
    final initial = MmtTime.parseDateTime(_date, '00:00');
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.utc(2026),
      firstDate: DateTime.utc(2020),
      lastDate: DateTime.utc(2035),
      helpText: context.l10n.date,
    );

    if (picked == null) return;
    setState(() {
      _date = MmtTime.dateString(picked);
      _dateController.text = _date;
    });
  }

  Future<void> _addCategory() async {
    final l10n = context.l10n;
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const CategoryNameDialog(
        fieldKey: Key('customCategoryNameField'),
        confirmKey: Key('confirmAddCategory'),
      ),
    );
    if (name == null || !mounted) return;

    try {
      final category = await ref
          .read(expenseRepositoryProvider)
          .createCustomCategory(name);
      if (!mounted) return;
      setState(() => _category = category);
      _showMessage(l10n.categoryAdded);
    } on ExpenseValidationException catch (error) {
      _showMessage(localizedErrorOf(l10n, error.errors.values.first));
    } catch (_) {
      _showMessage(l10n.genericError);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final l10n = context.l10n;
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) return;

    final input = ExpenseInput(
      date: _date,
      category: _category,
      amount: amount,
      note: _noteController.text,
    );

    setState(() => _saving = true);

    try {
      final repository = ref.read(expenseRepositoryProvider);
      final isNew = _existing == null;

      if (isNew) {
        await repository.createExpense(input);
      } else {
        await repository.updateExpense(current: _existing!, input: input);
      }

      _showMessage(isNew ? l10n.expenseSaved : l10n.expenseUpdated);
      _close(_date);
    } on ExpenseValidationException catch (error) {
      _showMessage(localizedErrorOf(l10n, error.errors.values.first));
    } on ExpenseStateException catch (error) {
      _showMessage(localizedErrorOf(l10n, error.message));
    } on ExpenseNotFoundException {
      _showMessage(l10n.expenseNotFound);
    } catch (_) {
      _showMessage(l10n.genericError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final expense = _existing;
    if (expense == null) return;
    final l10n = context.l10n;

    final confirmed = await confirmExpenseDelete(context);
    if (!confirmed || !mounted) return;

    setState(() => _saving = true);
    try {
      await ref.read(expenseRepositoryProvider).softDeleteExpense(expense.id);
      _showMessage(l10n.expenseDeleted);
      _close(expense.date);
    } on ExpenseNotFoundException {
      _showMessage(l10n.expenseNotFound);
    } catch (_) {
      _showMessage(l10n.genericError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _close(String date) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/expenses?month=${MmtTime.monthOf(date)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _existing != null;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final readOnly = ref.watch(readOnlyProvider);
    final watchedCategories =
        ref.watch(expenseCategoriesProvider).value ??
        const <ExpenseCategory>[];
    final categories = [
      ...ExpenseCategory.values,
      ...watchedCategories.where((category) => !category.isDefault),
    ];
    if (!categories.any((category) => category.value == _category.value)) {
      categories.add(_category);
    }
    final selectedCategory = categories.firstWhere(
      (category) => category.value == _category.value,
    );

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? l10n.editExpense : l10n.newExpense)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  const ReadOnlyBanner(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<ExpenseCategory>(
                          key: ValueKey(selectedCategory.value),
                          initialValue: selectedCategory,
                          disabledHint: Text(selectedCategory.label(context)),
                          decoration: InputDecoration(labelText: l10n.category),
                          items: categories
                              .map(
                                (category) => DropdownMenuItem<ExpenseCategory>(
                                  value: category,
                                  child: Row(
                                    children: [
                                      Icon(category.icon, size: 20),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          category.label(context),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: readOnly
                              ? null
                              : (value) {
                                  if (value == null) return;
                                  setState(() => _category = value);
                                },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        key: const Key('addCategoryButton'),
                        tooltip: l10n.newCategory,
                        onPressed: readOnly ? null : _addCategory,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _amountController,
                    enabled: !readOnly,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(labelText: l10n.amount),
                    validator: (value) {
                      final amount = int.tryParse((value ?? '').trim());
                      if (amount == null) return l10n.invalidNumber;
                      if (amount <= 0) return l10n.amountPositive;
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _dateController,
                    readOnly: true,
                    enabled: !readOnly,
                    onTap: readOnly ? null : _pickDate,
                    decoration: InputDecoration(
                      labelText: l10n.date,
                      suffixIcon: const Icon(Icons.calendar_today),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _noteController,
                    enabled: !readOnly,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: l10n.note,
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      final note = (value ?? '').trim();
                      if (note.length > 200) return l10n.noteTooLong;
                      return null;
                    },
                  ),
                  if (!readOnly) ...[
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.save),
                    ),
                  ],
                  if (!readOnly && isEdit) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _saving ? null : _delete,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n.deleteExpense),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
