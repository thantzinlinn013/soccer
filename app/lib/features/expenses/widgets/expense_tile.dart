import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/model_labels.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/expense.dart';
import '../../../providers.dart';
import 'category_icon.dart';

class ExpenseTile extends ConsumerWidget {
  const ExpenseTile({
    super.key,
    required this.expense,
    required this.onTap,
    this.onDelete,
  });

  final Expense expense;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final allCategories =
        ref.watch(allExpenseCategoriesProvider).value ?? const [];
    final matched = allCategories
        .where((category) => category.value == expense.category.value)
        .firstOrNull;
    final category = matched ?? expense.category;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: scheme.surfaceContainerHighest,
          child: Icon(category.icon, color: scheme.primary),
        ),
        title: Text(category.label(context)),
        subtitle: Text(
          [
            formatShortDayLabel(
              expense.date,
              locale: Localizations.localeOf(context).languageCode,
            ),
            if (expense.note != null) expense.note!,
          ].join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatMmk(expense.amount),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (onDelete != null)
              IconButton(
                tooltip: l10n.deleteExpense,
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline, color: scheme.error),
              ),
          ],
        ),
      ),
    );
  }
}
