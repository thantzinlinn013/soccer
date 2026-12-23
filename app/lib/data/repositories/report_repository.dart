import 'package:drift/drift.dart';

import '../../domain/models/booking_status.dart';
import '../../domain/models/expense_category.dart';
import '../../domain/models/report.dart';
import '../local/app_database.dart';

/// Read-only report queries derived from bookings + expenses.
///
/// Income includes `completed` booking prices plus retained online
/// prepayments or deposits on `cancelled` bookings; the match count includes
/// `completed` bookings only. Expenses always exclude soft-deleted
/// rows (`deletedAt is null`). Date ranges use the stored Myanmar wall-clock
/// date strings.
class ReportRepository {
  ReportRepository(this._db);

  final AppDatabase _db;

  Future<MonthlyReport> getMonthlyReport(String month) async {
    final start = '$month-01';
    final end = '$month-31';
    final (bookings, expenses) = await (
      _incomeBookings(start, end).get(),
      _activeExpenses(start, end).get(),
    ).wait;

    return MonthlyReport(month: month, totals: _totals(bookings, expenses));
  }

  Stream<MonthlyReport> watchMonthlyReport(String month) {
    return _changes().asyncMap((_) => getMonthlyReport(month));
  }

  Future<YearlyReport> getYearlyReport(int year) async {
    final start = '$year-01-01';
    final end = '$year-12-31';
    final (bookings, expenses) = await (
      _incomeBookings(start, end).get(),
      _activeExpenses(start, end).get(),
    ).wait;

    final months = <MonthlyReport>[];
    for (var monthNumber = 1; monthNumber <= 12; monthNumber++) {
      final month = '$year-${monthNumber.toString().padLeft(2, '0')}';
      final prefix = '$month-';

      months.add(
        MonthlyReport(
          month: month,
          totals: _totals(
            bookings.where((row) => row.date.startsWith(prefix)),
            expenses.where((row) => row.date.startsWith(prefix)),
          ),
        ),
      );
    }

    return YearlyReport(
      year: year,
      totals: _totals(bookings, expenses),
      months: months,
    );
  }

  Stream<YearlyReport> watchYearlyReport(int year) {
    return _changes().asyncMap((_) => getYearlyReport(year));
  }

  SimpleSelectStatement<$BookingsTable, BookingRow> _incomeBookings(
    String start,
    String end,
  ) {
    return _db.select(_db.bookings)..where(
      (table) =>
          table.date.isBiggerOrEqualValue(start) &
          table.date.isSmallerOrEqualValue(end) &
          table.status.isIn([
            BookingStatus.completed.value,
            BookingStatus.cancelled.value,
          ]),
    );
  }

  SimpleSelectStatement<$ExpensesTable, ExpenseRow> _activeExpenses(
    String start,
    String end,
  ) {
    return _db.select(_db.expenses)..where(
      (table) =>
          table.date.isBiggerOrEqualValue(start) &
          table.date.isSmallerOrEqualValue(end) &
          table.deletedAt.isNull(),
    );
  }

  /// Re-runs the report whenever either source table changes.
  Stream<void> _changes() {
    return _db
        .customSelect('SELECT 1', readsFrom: {_db.bookings, _db.expenses})
        .watch();
  }

  ReportTotals _totals(
    Iterable<BookingRow> bookings,
    Iterable<ExpenseRow> expenses,
  ) {
    final byCategory = {
      for (final category in ExpenseCategory.values) category: 0,
    };

    var income = 0;
    var completedCount = 0;
    for (final booking in bookings) {
      if (booking.status == BookingStatus.completed.value) {
        completedCount++;
        income += booking.price;
      } else if (booking.status == BookingStatus.cancelled.value) {
        if (booking.paymentStatus == 'paid' && booking.paidAmount > 0) {
          // Online prepayments are non-refundable once cancelled.
          income += booking.paidAmount;
        } else if ((booking.deposit ?? 0) > 0 &&
            booking.depositRefunded != true) {
          income += booking.deposit!;
        }
      }
    }

    for (final expense in expenses) {
      final category = ExpenseCategory.fromValue(expense.category);
      byCategory[category] = (byCategory[category] ?? 0) + expense.amount;
    }

    return ReportTotals(
      completedCount: completedCount,
      income: income,
      expenseByCategory: byCategory,
    );
  }
}
