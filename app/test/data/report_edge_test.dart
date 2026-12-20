import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/data/local/app_database.dart';
import 'package:soccer/data/repositories/booking_repository.dart';
import 'package:soccer/data/repositories/expense_repository.dart';
import 'package:soccer/data/repositories/report_repository.dart';
import 'package:soccer/domain/models/booking_input.dart';
import 'package:soccer/domain/models/expense_category.dart';
import 'package:soccer/domain/models/expense_input.dart';

final DateTime _fixedNow = DateTime.utc(2026, 12, 13, 10, 0);

void main() {
  late AppDatabase database;
  late BookingRepository bookings;
  late ExpenseRepository expenses;
  late ReportRepository reports;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    bookings = BookingRepository(database, clock: () => _fixedNow);
    expenses = ExpenseRepository(database, clock: () => _fixedNow);
    reports = ReportRepository(database);
  });

  tearDown(() => database.close());

  Future<void> completedBooking({
    required String date,
    required String startTime,
    int price = 30000,
  }) async {
    final hour = int.parse(startTime.substring(0, 2));
    final booking = await bookings.createBooking(
      BookingInput(
        teamName: 'Team $date $startTime',
        date: date,
        startTime: startTime,
        endTime: '${(hour + 1).toString().padLeft(2, '0')}:00',
        price: price,
      ),
    );
    await bookings.markCompleted(booking.id);
  }

  test('year boundary keeps December and January apart', () async {
    await completedBooking(
      date: '2026-12-31',
      startTime: '19:00',
      price: 30000,
    );
    await completedBooking(
      date: '2027-01-01',
      startTime: '19:00',
      price: 50000,
    );

    final december = await reports.getMonthlyReport('2026-12');
    final january = await reports.getMonthlyReport('2027-01');
    final year2026 = await reports.getYearlyReport(2026);
    final year2027 = await reports.getYearlyReport(2027);

    expect(december.totals.completedCount, 1);
    expect(december.totals.income, 30000);
    expect(january.totals.completedCount, 1);
    expect(january.totals.income, 50000);

    expect(year2026.totals.income, 30000);
    expect(year2026.months, hasLength(12));
    expect(year2026.months.last.month, '2026-12');
    expect(year2026.months.last.totals.completedCount, 1);

    expect(year2027.totals.income, 50000);
    expect(year2027.months.first.month, '2027-01');
    expect(year2027.months.first.totals.completedCount, 1);
  });

  test('leap day is counted in its month and year', () async {
    await completedBooking(
      date: '2028-02-29',
      startTime: '18:00',
      price: 40000,
    );

    final february = await reports.getMonthlyReport('2028-02');
    final year = await reports.getYearlyReport(2028);

    expect(february.totals.completedCount, 1);
    expect(february.totals.income, 40000);
    expect(year.totals.completedCount, 1);
    expect(year.months[1].month, '2028-02');
    expect(year.months[1].totals.income, 40000);
  });

  test('month boundary excludes the next month expenses', () async {
    await expenses.createExpense(
      const ExpenseInput(
        date: '2026-12-31',
        category: ExpenseCategory.water,
        amount: 7000,
      ),
    );
    await expenses.createExpense(
      const ExpenseInput(
        date: '2027-01-01',
        category: ExpenseCategory.water,
        amount: 9000,
      ),
    );

    final december = await reports.getMonthlyReport('2026-12');
    final january = await reports.getMonthlyReport('2027-01');

    expect(december.totals.expenseByCategory[ExpenseCategory.water], 7000);
    expect(january.totals.expenseByCategory[ExpenseCategory.water], 9000);
  });

  test('reports stay under one second with a year of data', () async {
    // 12 months x 20 matches = 240 completed bookings, plus expenses.
    for (var month = 1; month <= 12; month++) {
      for (var day = 1; day <= 20; day++) {
        await completedBooking(
          date:
              '2026-${month.toString().padLeft(2, '0')}-'
              '${day.toString().padLeft(2, '0')}',
          startTime: '18:00',
          price: 30000,
        );
      }
      await expenses.createExpense(
        ExpenseInput(
          date: '2026-${month.toString().padLeft(2, '0')}-05',
          category: ExpenseCategory.electricity,
          amount: 50000,
        ),
      );
    }

    final monthlyWatch = Stopwatch()..start();
    final monthly = await reports.getMonthlyReport('2026-12');
    monthlyWatch.stop();

    final yearlyWatch = Stopwatch()..start();
    final yearly = await reports.getYearlyReport(2026);
    yearlyWatch.stop();

    expect(monthly.totals.completedCount, 20);
    expect(yearly.totals.completedCount, 240);
    expect(yearly.months, hasLength(12));
    expect(monthlyWatch.elapsedMilliseconds, lessThan(1000));
    expect(yearlyWatch.elapsedMilliseconds, lessThan(1000));
  });
}
