import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soccer/core/l10n/l10n.dart';
import 'package:soccer/data/local/app_database.dart';
import 'package:soccer/data/repositories/booking_repository.dart';
import 'package:soccer/domain/models/booking_input.dart';
import 'package:soccer/features/bookings/booking_form_screen.dart';
import 'package:soccer/providers.dart';

final _my = lookupAppLocalizations(const Locale('my'));

void main() {
  late AppDatabase database;
  late BookingRepository bookings;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    bookings = BookingRepository(database);
  });

  tearDown(() => database.close());

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: MaterialApp(
        locale: const Locale('my'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: child,
      ),
    );
  }

  testWidgets('taken start times are disabled in the slot picker', (
    tester,
  ) async {
    await bookings.createBooking(
      const BookingInput(
        teamName: 'Existing FC',
        date: '2030-12-20',
        startTime: '19:00',
        endTime: '20:00',
        price: 30000,
      ),
    );

    await tester.pumpWidget(
      wrap(
        const BookingFormScreen(
          initialDate: '2030-12-20',
          initialStartTime: '18:00',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();

    expect(find.text('7:00 PM · ${_my.slotTakenShort}'), findsOneWidget);
    // A free slot stays selectable.
    await tester.tap(find.text('9:00 PM').last);
    await tester.pumpAndSettle();
    expect(find.text('9:00 PM'), findsOneWidget);

    // Unmount so drift can finish its stream-cancel microtask/timer.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('a past slot asks for confirmation and only records two states', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const BookingFormScreen(
          initialDate: '2020-01-01',
          initialStartTime: '10:00',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(_my.timePassedTitle), findsOneWidget);
    expect(find.text(_my.timePassedConfirm), findsOneWidget);

    await tester.tap(find.text(_my.confirm));
    await tester.pumpAndSettle();

    expect(find.text(_my.pastBookingNotice), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(_my.recordCancelled),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(_my.recordCompleted), findsOneWidget);
    expect(find.text(_my.recordCancelled), findsOneWidget);
    expect(find.text(_my.save), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('new booking prefills the default field fee of 15000', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const BookingFormScreen(
          initialDate: '2030-12-20',
          initialStartTime: '18:00',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fields = tester.widgetList<TextFormField>(
      find.byType(TextFormField),
    );
    expect(
      fields.any((field) => field.controller?.text == '15000'),
      isTrue,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
