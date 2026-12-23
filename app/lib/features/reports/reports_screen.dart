import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/mm_time.dart';
import '../../core/widgets/error_state.dart';
import '../../providers.dart';
import 'widgets/expense_breakdown_list.dart';
import 'widgets/monthly_breakdown_list.dart';
import 'widgets/report_summary_cards.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.reports),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.monthly),
              Tab(text: l10n.yearly),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_MonthlyReportView(), _YearlyReportView()],
        ),
      ),
    );
  }
}

class _MonthlyReportView extends ConsumerStatefulWidget {
  const _MonthlyReportView();

  @override
  ConsumerState<_MonthlyReportView> createState() => _MonthlyReportViewState();
}

class _MonthlyReportViewState extends ConsumerState<_MonthlyReportView> {
  String _month = MmtTime.currentMonth();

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

  @override
  Widget build(BuildContext context) {
    final reportAsync = ref.watch(monthlyReportProvider(_month));
    final report = reportAsync.value;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final customCategories = [
      ...?ref.watch(allExpenseCategoriesProvider).value?.where(
        (category) => !category.isDefault,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _PeriodNavigator(
          label: formatMonthLabel(_month, locale: locale),
          onPick: _pickMonth,
          onPrevious: () => _shiftMonth(-1),
          onNext: () => _shiftMonth(1),
          previousTooltip: l10n.previousMonth,
          nextTooltip: l10n.nextMonth,
        ),
        const SizedBox(height: 8),
        if (report == null)
          _ReportPlaceholder(
            hasError: reportAsync.hasError,
            onRetry: () => ref.invalidate(monthlyReportProvider(_month)),
          )
        else ...[
          ReportSummaryCards(totals: report.totals),
          const SizedBox(height: 20),
          _SectionTitle(l10n.expenseByCategory),
          const SizedBox(height: 8),
          ExpenseBreakdownList(
            totals: report.totals,
            customCategories: customCategories,
          ),
        ],
      ],
    );
  }
}

class _YearlyReportView extends ConsumerStatefulWidget {
  const _YearlyReportView();

  @override
  ConsumerState<_YearlyReportView> createState() => _YearlyReportViewState();
}

class _YearlyReportViewState extends ConsumerState<_YearlyReportView> {
  int _year = MmtTime.now().year;

  void _shiftYear(int years) => setState(() => _year += years);

  Future<void> _pickYear() async {
    final currentYear = MmtTime.now().year;
    final years = [for (var year = 2020; year <= currentYear + 1; year++) year];

    final picked = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(context.l10n.selectYear),
        children: [
          for (final year in years)
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(year),
              child: Text('$year'),
            ),
        ],
      ),
    );

    if (picked == null || !mounted) return;
    setState(() => _year = picked);
  }

  @override
  Widget build(BuildContext context) {
    final reportAsync = ref.watch(yearlyReportProvider(_year));
    final report = reportAsync.value;
    final l10n = context.l10n;
    final customCategories = [
      ...?ref.watch(allExpenseCategoriesProvider).value?.where(
        (category) => !category.isDefault,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _PeriodNavigator(
          label: l10n.yearLabel(_year),
          onPick: _pickYear,
          onPrevious: () => _shiftYear(-1),
          onNext: () => _shiftYear(1),
          previousTooltip: l10n.previousYear,
          nextTooltip: l10n.nextYear,
        ),
        const SizedBox(height: 8),
        if (report == null)
          _ReportPlaceholder(
            hasError: reportAsync.hasError,
            onRetry: () => ref.invalidate(yearlyReportProvider(_year)),
          )
        else ...[
          ReportSummaryCards(totals: report.totals),
          const SizedBox(height: 20),
          _SectionTitle(l10n.expenseByCategory),
          const SizedBox(height: 8),
          ExpenseBreakdownList(
            totals: report.totals,
            customCategories: customCategories,
          ),
          const SizedBox(height: 20),
          _SectionTitle(l10n.monthlyBreakdown),
          const SizedBox(height: 8),
          MonthlyBreakdownList(months: report.months),
        ],
      ],
    );
  }
}

class _PeriodNavigator extends StatelessWidget {
  const _PeriodNavigator({
    required this.label,
    required this.onPick,
    required this.onPrevious,
    required this.onNext,
    required this.previousTooltip,
    required this.nextTooltip,
  });

  final String label;
  final VoidCallback onPick;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final String previousTooltip;
  final String nextTooltip;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          children: [
            IconButton(
              tooltip: previousTooltip,
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: TextButton.icon(
                onPressed: onPick,
                icon: const Icon(Icons.calendar_month_rounded, size: 20),
                label: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            IconButton(
              tooltip: nextTooltip,
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.1,
      ),
    );
  }
}

class _ReportPlaceholder extends StatelessWidget {
  const _ReportPlaceholder({required this.hasError, required this.onRetry});

  final bool hasError;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (hasError) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: ErrorState(onRetry: onRetry),
      );
    }

    return const Padding(
      padding: EdgeInsets.all(32),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
