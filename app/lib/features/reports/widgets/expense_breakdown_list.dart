import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/model_labels.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/expense_category.dart';
import '../../../domain/models/report.dart';
import '../../expenses/widgets/category_icon.dart';

/// Shows all five categories, including zero amounts.
class ExpenseBreakdownList extends StatelessWidget {
  const ExpenseBreakdownList({super.key, required this.totals});

  final ReportTotals totals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (
            var index = 0;
            index < ExpenseCategory.values.length;
            index++
          ) ...[
            if (index > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    ExpenseCategory.values[index].icon,
                    size: 20,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      ExpenseCategory.values[index].label(context),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    formatMmk(totals.expenseFor(ExpenseCategory.values[index])),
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
