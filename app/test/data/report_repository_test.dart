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

  Future<void> addExpense({
    required String date,
    required ExpenseCategory category,
    required int amount,
  }) {
    return expenses.createExpense(
      ExpenseInput(date: date, category: category, amount: amount),
    );
  }

  test('monthly report counts only completed bookings', () async {
    await completedBooking(
      date: '2026-12-05',
      startTime: '08:00',
      price: 30000,
    );
    await completedBooking(
      date: '2026-12-20',
      startTime: '09:00',
      price: 45000,
    );
    await bookings.createBooking(
      BookingInput(
        teamName: 'Booked only',
        date: '2026-12-06',
        startTime: '10:00',
        endTime: '11:00',
        price: 25000,
      ),
    );
    final cancelled = await bookings.createBooking(
      BookingInput(
        teamName: 'Cancelled',
        date: '2026-12-07',
        startTime: '11:00',
        endTime: '12:00',
        price: 20000,
      ),
    );
    await bookings.cancelBooking(cancelled.id);

    // Different month must not leak in.
    await completedBooking(
      date: '2026-11-30',
      startTime: '12:00',
      price: 99000,
    );

    final report = await reports.getMonthlyReport('2026-12');

    expect(report.totals.completedCount, 2);
    expect(report.totals.income, 75000);
  });

  test('cancelled booking retained deposit counts as income', () async {
    final kept = await bookings.createBooking(
      const BookingInput(
        teamName: 'Deposit kept',
        date: '2026-12-08',
        startTime: '10:00',
        endTime: '11:00',
        price: 30000,
        deposit: 10000,
      ),
    );
    await bookings.cancelBooking(kept.id, refundDeposit: false);

    final refunded = await bookings.createBooking(
      const BookingInput(
        teamName: 'Deposit refunded',
        date: '2026-12-09',
        startTime: '10:00',
        endTime: '11:00',
        price: 30000,
        deposit: 5000,
      ),
    );
    await bookings.cancelBooking(refunded.id, refundDeposit: true);

    final noDeposit = await bookings.createBooking(
      const BookingInput(
        teamName: 'No deposit',
        date: '2026-12-10',
        startTime: '10:00',
        endTime: '11:00',
        price: 30000,
      ),
    );
    await bookings.cancelBooking(noDeposit.id);

    await completedBooking(
      date: '2026-12-11',
      startTime: '10:00',
      price: 20000,
    );

    final report = await reports.getMonthlyReport('2026-12');

    expect(report.totals.completedCount, 1);
    expect(report.totals.income, 30000);
  });

  test(
    'monthly expenses are grouped by category and skip soft deletes',
    () async {
      await addExpense(
        date: '2026-12-01',
        category: ExpenseCategory.electricity,
        amount: 5000,
      );
      await addExpense(
        date: '2026-12-02',
        category: ExpenseCategory.water,
        amount: 3000,
      );
      final deleted = await expenses.createExpense(
        const ExpenseInput(
          date: '2026-12-03',
          category: ExpenseCategory.maintenance,
          amount: 7000,
        ),
      );
      await expenses.softDeleteExpense(deleted.id);
      await addExpense(
        date: '2026-11-30',
        category: ExpenseCategory.electricity,
        amount: 1000,
      );

      final report = await reports.getMonthlyReport('2026-12');

      expect(
        report.totals.expenseByCategory.keys,
        containsAll(ExpenseCategory.values),
      );
      expect(report.totals.expenseFor(ExpenseCategory.electricity), 5000);
      expect(report.totals.expenseFor(ExpenseCategory.water), 3000);
      expect(report.totals.expenseFor(ExpenseCategory.maintenance), 0);
      expect(report.totals.expenseFor(ExpenseCategory.staff), 0);
      expect(report.totals.expenseFor(ExpenseCategory.football), 0);
      expect(report.totals.totalExpense, 8000);
    },
  );

  test('net is income minus expense', () async {
    await completedBooking(date: '2026-12-05', startTime: '08:00');
    await addExpense(
      date: '2026-12-05',
      category: ExpenseCategory.football,
      amount: 12000,
    );

    final report = await reports.getMonthlyReport('2026-12');

    expect(report.totals.net, 18000);
  });

  test('empty month reports zeros for all categories', () async {
    final report = await reports.getMonthlyReport('2026-12');

    expect(report.month, '2026-12');
    expect(report.totals.completedCount, 0);
    expect(report.totals.income, 0);
    expect(report.totals.totalExpense, 0);
    expect(report.totals.net, 0);
    expect(report.totals.expenseByCategory, hasLength(5));
    expect(report.totals.expenseByCategory.values, everyElement(0));
  });

  test('yearly report totals and gives 12 monthly entries', () async {
    await completedBooking(
      date: '2026-01-10',
      startTime: '08:00',
      price: 10000,
    );
    await addExpense(
      date: '2026-01-10',
      category: ExpenseCategory.water,
      amount: 2000,
    );
    await completedBooking(
      date: '2026-12-05',
      startTime: '08:00',
      price: 30000,
    );
    await addExpense(
      date: '2026-12-05',
      category: ExpenseCategory.electricity,
      amount: 5000,
    );
    await addExpense(
      date: '2026-11-05',
      category: ExpenseCategory.staff,
      amount: 1000,
    );
    await completedBooking(date: '2025-12-31', startTime: '08:00', price: 7000);

    final report = await reports.getYearlyReport(2026);

    expect(report.year, 2026);
    expect(report.months, hasLength(12));
    expect(report.months.first.month, '2026-01');
    expect(report.months.last.month, '2026-12');
    expect(report.totals.completedCount, 2);
    expect(report.totals.income, 40000);
    expect(report.totals.totalExpense, 8000);
    expect(report.totals.net, 32000);

    expect(report.months[0].totals.income, 10000);
    expect(report.months[0].totals.totalExpense, 2000);
    expect(report.months[11].totals.income, 30000);
    expect(report.months[10].totals.totalExpense, 1000);
    expect(report.months[5].totals.completedCount, 0);
    expect(report.months[5].totals.net, 0);
  });

  test('watch emits the current report immediately', () async {
    final report = await reports.watchMonthlyReport('2026-12').first;

    expect(report.totals.income, 0);
    expect(report.totals.expenseByCategory, hasLength(5));
  });

  test('custom expense category is grouped in monthly reports', () async {
    final custom = await expenses.createCustomCategory('ဂိုးဘောလုံး');
    await addExpense(
      date: '2026-12-04',
      category: custom,
      amount: 15000,
    );
    await addExpense(
      date: '2026-12-05',
      category: ExpenseCategory.water,
      amount: 2000,
    );

    final report = await reports.getMonthlyReport('2026-12');

    expect(report.totals.expenseFor(custom), 15000);
    expect(report.totals.expenseFor(ExpenseCategory.water), 2000);
    expect(report.totals.totalExpense, 17000);
    expect(report.totals.expenseByCategory.keys, contains(custom));
  });
}
