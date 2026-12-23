import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/model_labels.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/expense_category.dart';
import '../../../domain/models/report.dart';
import '../../expenses/widgets/category_icon.dart';

/// Shows the five default categories plus any owner-defined categories.
class ExpenseBreakdownList extends StatelessWidget {
  const ExpenseBreakdownList({
    super.key,
    required this.totals,
    this.customCategories = const [],
  });

  final ReportTotals totals;

  /// Custom categories (with their display names) loaded by the reports screen.
  final List<ExpenseCategory> customCategories;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final byValue = {
      for (final category in customCategories) category.value: category,
    };
    final categories = <ExpenseCategory>[...ExpenseCategory.values];
    for (final category in customCategories) {
      if (!categories.any((item) => item.value == category.value)) {
        categories.add(category);
      }
    }
    for (final category in totals.expenseByCategory.keys) {
      if (!categories.any((item) => item.value == category.value)) {
        categories.add(byValue[category.value] ?? category);
      }
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (
            var index = 0;
            index < categories.length;
            index++
          ) ...[
            if (index > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    categories[index].icon,
                    size: 20,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      categories[index].label(context),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    formatMmk(totals.expenseFor(categories[index])),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                const SizedBox(width: 30),
                Expanded(
                  child: Text(
                    context.l10n.totalExpense,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Text(
                  formatMmk(totals.totalExpense),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
