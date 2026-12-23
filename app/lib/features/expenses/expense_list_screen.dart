import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/mm_time.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/error_state.dart';
import '../../data/repositories/expense_repository.dart';
import '../../domain/models/expense.dart';
import '../../providers.dart';
import 'widgets/delete_expense_dialog.dart';
import 'widgets/expense_tile.dart';
import '../sync/widgets/read_only_banner.dart';

class ExpenseListScreen extends ConsumerStatefulWidget {
  const ExpenseListScreen({super.key, this.initialMonth});

  final String? initialMonth;

  @override
  ConsumerState<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends ConsumerState<ExpenseListScreen> {
  late String _month;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialMonth;
    _month = initial != null && MmtTime.isValidMonth(initial)
        ? initial
        : MmtTime.currentMonth();
  }

  String get _entryDate => _month == MmtTime.currentMonth()
      ? MmtTime.today()
      : MmtTime.firstDateOfMonth(_month);

  void _shiftMonth(int months) {
    setState(() => _month = MmtTime.shiftMonth(_month, months));
  }

  Future<void> _pickMonth() async {
    final initial = MmtTime.parseMonth(_month) ?? DateTime.utc(2026);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.utc(2020),
      lastDate: DateTime.utc(2035),
      helpText: context.l10n.selectMonth,
    );

    if (picked == null || !mounted) return;
    setState(() => _month = MmtTime.monthString(picked));
  }

  Future<void> _delete(Expense expense) async {
    final l10n = context.l10n;
    final confirmed = await confirmExpenseDelete(context);
    if (!confirmed || !mounted) return;

    try {
      await ref.read(expenseRepositoryProvider).softDeleteExpense(expense.id);
      _showMessage(l10n.expenseDeleted);
    } on ExpenseNotFoundException {
      _showMessage(l10n.expenseNotFound);
    } catch (_) {
      _showMessage(l10n.genericError);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final expensesAsync = ref.watch(monthExpensesProvider(_month));
    final expenses = expensesAsync.value ?? const <Expense>[];
    final total = expenses.fold<int>(0, (sum, expense) => sum + expense.amount);
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final readOnly = ref.watch(readOnlyProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.expenseList)),
      floatingActionButton: readOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push('/expenses/new?date=$_entryDate'),
              icon: const Icon(Icons.add),
              label: Text(l10n.newExpense),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: l10n.previousMonth,
                      onPressed: () => _shiftMonth(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: _pickMonth,
                        icon: const Icon(
                          Icons.calendar_month_rounded,
                          size: 20,
                        ),
                        label: Text(
                          formatMonthLabel(
                            _month,
                            locale: Localizations.localeOf(
                              context,
                            ).languageCode,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.nextMonth,
                      onPressed: () => _shiftMonth(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppGradientCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.totalExpense,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: Colors.white.withValues(alpha: 0.84),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.receipt_long_rounded,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatMmk(total),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.recordCount(expenses.length),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: ReadOnlyBanner(),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: expensesAsync.isLoading && !expensesAsync.hasValue
                ? const Center(child: CircularProgressIndicator())
                : expensesAsync.hasError && !expensesAsync.hasValue
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: ErrorState(
                      onRetry: () =>
                          ref.invalidate(monthExpensesProvider(_month)),
                    ),
                  )
                : expenses.isEmpty
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
                    children: [
                      AppEmptyState(
                        icon: Icons.receipt_long_outlined,
                        message: l10n.noExpenses,
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
                    itemCount: expenses.length,
                    itemBuilder: (context, index) {
                      final expense = expenses[index];
                      return ExpenseTile(
                        expense: expense,
                        onTap: () =>
                            context.push('/expenses/${expense.id}/edit'),
                        onDelete: readOnly ? null : () => _delete(expense),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
