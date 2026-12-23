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
    // Only categories that actually have expenses in this report period.
    final activeCategories = categories
        .where((category) => totals.expenseFor(category) > 0)
        .toList(growable: false);

    if (activeCategories.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.receipt_long_outlined,
                  color: scheme.onSurfaceVariant,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.noExpenses,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Column(
        children: [
          for (var index = 0; index < activeCategories.length; index++) ...[
            if (index > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      activeCategories[index].icon,
                      size: 18,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      activeCategories[index].label(context),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    formatMmk(totals.expenseFor(activeCategories[index])),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.totalExpense,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  formatMmk(totals.totalExpense),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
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
