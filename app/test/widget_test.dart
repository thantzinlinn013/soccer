import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soccer/core/l10n/l10n.dart';
import 'package:soccer/domain/models/booking.dart';
import 'package:soccer/domain/models/booking_status.dart';
import 'package:soccer/domain/models/day_stats.dart';
import 'package:soccer/domain/models/expense_category.dart';
import 'package:soccer/domain/models/report.dart';
import 'package:soccer/features/bookings/widgets/booking_tile.dart';
import 'package:soccer/features/bookings/widgets/day_stats_bar.dart';
import 'package:soccer/features/bookings/widgets/status_chip.dart';
import 'package:soccer/features/reports/widgets/expense_breakdown_list.dart';
import 'package:soccer/features/reports/widgets/monthly_breakdown_list.dart';
import 'package:soccer/features/reports/widgets/report_summary_cards.dart';

final _my = lookupAppLocalizations(const Locale('my'));
final _en = lookupAppLocalizations(const Locale('en'));

Widget _wrap(String language, Widget child) {
  return MaterialApp(
    locale: Locale(language),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('day stats bar shows counts and income', (tester) async {
    await tester.pumpWidget(
      _wrap(
        'my',
        const DayStatsBar(
          stats: DayStats(
            completedCount: 2,
            bookedCount: 1,
            cancelledCount: 0,
            income: 60000,
          ),
        ),
      ),
    );

    expect(find.text('${_my.completed} 2'), findsOneWidget);
    expect(find.textContaining('60,000'), findsOneWidget);
  });

  testWidgets('status chip uses the active language label', (tester) async {
    await tester.pumpWidget(
      _wrap('my', const StatusChip(status: BookingStatus.cancelled)),
    );
    expect(find.text(_my.cancelled), findsOneWidget);

    await tester.pumpWidget(
      _wrap('en', const StatusChip(status: BookingStatus.cancelled)),
    );
    await tester.pumpAndSettle();
    expect(find.text(_en.cancelled), findsOneWidget);
  });

  testWidgets('report summary shows counts, income, expense and net', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        'my',
        ReportSummaryCards(
          totals: ReportTotals(
            completedCount: 3,
            income: 90000,
            expenseByCategory: {
              ExpenseCategory.electricity: 10000,
              ExpenseCategory.water: 0,
              ExpenseCategory.maintenance: 0,
              ExpenseCategory.staff: 0,
              ExpenseCategory.football: 0,
            },
          ),
        ),
      ),
    );

    expect(find.text(_my.matchCount), findsOneWidget);
    expect(find.text(_my.totalIncome), findsOneWidget);
    expect(find.text(_my.totalExpense), findsOneWidget);
    expect(find.text(_my.net), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.textContaining('90,000'), findsOneWidget);
    expect(find.textContaining('10,000'), findsOneWidget);
    expect(find.textContaining('80,000'), findsOneWidget);
  });

  testWidgets('expense breakdown lists all five categories', (tester) async {
    final labels = {
      ExpenseCategory.electricity: _my.categoryElectricity,
      ExpenseCategory.water: _my.categoryWater,
      ExpenseCategory.maintenance: _my.categoryMaintenance,
      ExpenseCategory.staff: _my.categoryStaff,
      ExpenseCategory.football: _my.categoryFootball,
    };

    await tester.pumpWidget(
      _wrap(
        'my',
        ExpenseBreakdownList(
          totals: ReportTotals(
            completedCount: 0,
            income: 0,
            expenseByCategory: {
              for (final category in ExpenseCategory.values) category: 1000,
            },
          ),
        ),
      ),
    );

    expect(find.text(_my.totalExpense), findsOneWidget);
    for (final category in ExpenseCategory.values) {
      expect(find.text(labels[category]!), findsOneWidget);
    }
    // Five rows plus the total line.
    expect(find.text('1,000 ကျပ်'), findsNWidgets(5));
    expect(find.text('5,000 ကျပ်'), findsOneWidget);
  });

  testWidgets('expense breakdown hides categories without expenses', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        'my',
        ExpenseBreakdownList(
          totals: ReportTotals(
            completedCount: 0,
            income: 0,
            expenseByCategory: {
              ExpenseCategory.electricity: 10000,
              ExpenseCategory.water: 0,
              ExpenseCategory.maintenance: 5000,
              ExpenseCategory.staff: 0,
              ExpenseCategory.football: 0,
            },
          ),
        ),
      ),
    );

    expect(find.text(_my.categoryElectricity), findsOneWidget);
    expect(find.text(_my.categoryMaintenance), findsOneWidget);
    expect(find.text(_my.categoryWater), findsNothing);
    expect(find.text(_my.categoryStaff), findsNothing);
    expect(find.text(_my.categoryFootball), findsNothing);
    expect(find.text('15,000 ကျပ်'), findsOneWidget);
  });

  testWidgets('expense breakdown shows empty message without expenses', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        'my',
        ExpenseBreakdownList(
          totals: ReportTotals(
            completedCount: 0,
            income: 0,
            expenseByCategory: {
              for (final category in ExpenseCategory.values) category: 0,
            },
          ),
        ),
      ),
    );

    expect(find.text(_my.noExpenses), findsOneWidget);
    expect(find.text(_my.categoryElectricity), findsNothing);
    expect(find.text(_my.totalExpense), findsNothing);
  });

  testWidgets('monthly breakdown renders twelve months', (tester) async {
    final months = [
      for (var number = 1; number <= 12; number++)
        MonthlyReport(
          month: '2026-${number.toString().padLeft(2, '0')}',
          totals: ReportTotals.empty(),
        ),
    ];

    await tester.pumpWidget(
      _wrap(
        'en',
        SingleChildScrollView(child: MonthlyBreakdownList(months: months)),
      ),
    );

    expect(find.text('Jan'), findsOneWidget);
    expect(find.text('Dec'), findsOneWidget);
    expect(find.textContaining('0 matches'), findsNWidgets(12));
  });

  testWidgets('booking tile shows the now badge when it is ongoing', (
    tester,
  ) async {
    final booking = Booking(
      id: 'now-1',
      teamName: 'Now FC',
      date: '2026-12-22',
      startTime: '19:00',
      durationMinutes: 60,
      endTime: '20:00',
      price: 30000,
      status: BookingStatus.booked,
      createdAt: DateTime.utc(2026, 12, 14),
      updatedAt: DateTime.utc(2026, 12, 14),
    );

    await tester.pumpWidget(
      _wrap('en', BookingTile(booking: booking, isNow: true, onTap: () {})),
    );

    expect(find.text(_en.now), findsOneWidget);
  });

  testWidgets('booking tile survives large text on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final booking = Booking(
      id: 'b1',
      teamName: 'Yangon United Football Club',
      date: '2026-12-20',
      startTime: '19:00',
      durationMinutes: 60,
      endTime: '20:00',
      price: 30000,
      deposit: 10000,
      status: BookingStatus.completed,
      createdAt: DateTime.utc(2026, 12, 14),
      updatedAt: DateTime.utc(2026, 12, 14),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('my'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.4)),
          child: child!,
        ),
        home: Scaffold(
          body: BookingTile(booking: booking, onTap: () {}),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
