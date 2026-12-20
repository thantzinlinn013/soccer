import 'expense_category.dart';

/// Derived money/count totals for a date range (no stored report rows).
class ReportTotals {
  const ReportTotals({
    required this.completedCount,
    required this.income,
    required this.expenseByCategory,
  });

  factory ReportTotals.empty() {
    return ReportTotals(
      completedCount: 0,
      income: 0,
      expenseByCategory: {
        for (final category in ExpenseCategory.values) category: 0,
      },
    );
  }

  final int completedCount;
  final int income;
  final Map<ExpenseCategory, int> expenseByCategory;

  int expenseFor(ExpenseCategory category) => expenseByCategory[category] ?? 0;

  int get totalExpense =>
      expenseByCategory.values.fold(0, (sum, amount) => sum + amount);

  int get net => income - totalExpense;
}

class MonthlyReport {
  const MonthlyReport({required this.month, required this.totals});

  /// `YYYY-MM`.
  final String month;
  final ReportTotals totals;
}

class YearlyReport {
  const YearlyReport({
    required this.year,
    required this.totals,
    required this.months,
  });

  final int year;
  final ReportTotals totals;

  /// 12 entries, January → December.
  final List<MonthlyReport> months;
}
