import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/report.dart';

/// 12-row breakdown for the yearly report.
class MonthlyBreakdownList extends StatelessWidget {
  const MonthlyBreakdownList({super.key, required this.months});

  final List<MonthlyReport> months;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Column(
        children: [
          for (var index = 0; index < months.length; index++) ...[
            if (index > 0) const Divider(height: 1),
            _MonthRow(report: months[index], theme: theme, scheme: scheme),
          ],
        ],
      ),
    );
  }
}

class _MonthRow extends StatelessWidget {
  const _MonthRow({
    required this.report,
    required this.theme,
    required this.scheme,
  });

  final MonthlyReport report;
  final ThemeData theme;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final totals = report.totals;
    final netColor = totals.net < 0 ? scheme.error : scheme.primary;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(
              formatShortMonthLabel(
                report.month,
                locale: Localizations.localeOf(context).languageCode,
              ),
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${l10n.matchCountValue(totals.completedCount)}'
              ' · ${l10n.income} ${formatMmk(totals.income)}'
              ' · ${l10n.expenses} ${formatMmk(totals.totalExpense)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatMmk(totals.net),
            style: theme.textTheme.titleSmall?.copyWith(
              color: netColor,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
