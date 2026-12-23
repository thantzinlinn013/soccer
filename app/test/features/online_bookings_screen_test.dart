import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soccer/core/l10n/l10n.dart';
import 'package:soccer/core/network/connectivity_service.dart';
import 'package:soccer/core/security/token_store.dart';
import 'package:soccer/data/local/app_database.dart';
import 'package:soccer/data/remote/api_client.dart';
import 'package:soccer/domain/models/app_settings.dart';
import 'package:soccer/domain/models/online_booking.dart';
import 'package:soccer/features/online_bookings/online_bookings_screen.dart';
import 'package:soccer/providers.dart';

import '../helpers/fake_sync_api.dart';

final _my = lookupAppLocalizations(const Locale('my'));

OnlineBooking _online({
  String id = 'online-1',
  String teamName = 'Client FC',
  String status = 'pending_review',
  bool noRefund = false,
}) {
  final now = DateTime.now().toUtc();
  return OnlineBooking(
    id: id,
    teamName: teamName,
    phone: '09987654321',
    date: '2026-12-25',
    startTime: '16:00',
    endTime: '17:00',
    durationMinutes: 60,
    price: 25000,
    status: status,
    holdExpiresAt: now.add(const Duration(minutes: 10)),
    payment: OnlineBookingPayment(
      senderName: 'Client Payer',
      senderPhone: '09987654321',
      transactionRef: 'TXN-123456',
      submittedAt: now,
    ),
    noRefund: noRefund,
    noRefundNotice: noRefund ? _my.noRefundNotice : null,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  late AppDatabase database;
  late FakeSyncApi api;
  late InMemoryTokenStore tokens;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    api = FakeSyncApi();
    tokens = InMemoryTokenStore();
  });

  tearDown(() => database.close());

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        syncApiProvider.overrideWithValue(api),
        tokenStoreProvider.overrideWithValue(tokens),
        connectivityServiceProvider.overrideWithValue(
          FixedConnectivityService(false),
        ),
        settingsProvider.overrideWith(
          (ref) => Stream.value(AppSettings.defaults()),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('my'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: child,
      ),
    );
  }

  testWidgets('lists online requests and approves with a review note', (
    tester,
  ) async {
    api.onlineBookings.add(_online());
    await tester.pumpWidget(wrap(const OnlineBookingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text(_my.onlineBookingRequests), findsOneWidget);
    expect(find.text('Client FC'), findsOneWidget);
    expect(find.text(_my.onlineStatusPendingReview), findsWidgets);
    expect(find.byKey(const Key('onlineBookingCard-online-1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('onlineBookingCard-online-1')));
    await tester.pumpAndSettle();

    expect(find.text(_my.paymentSenderName), findsOneWidget);
    expect(find.text('TXN-123456'), findsOneWidget);
    expect(find.byKey(const Key('approveOnlineBooking')), findsOneWidget);
    expect(find.byKey(const Key('rejectOnlineBooking')), findsOneWidget);

    await tester.tap(find.byKey(const Key('approveOnlineBooking')));
    await tester.pumpAndSettle();
    expect(find.text(_my.approveRequestQuestion), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('reviewNoteField')),
      'Payment received',
    );
    await tester.tap(find.byKey(const Key('confirmApproveOnlineBooking')));
    await tester.pumpAndSettle();

    expect(api.approveOnlineBookingCalls, 1);
    expect(api.onlineBookings.single.status, 'confirmed');
    expect(api.onlineBookings.single.reviewNote, 'Payment received');
    expect(find.text(_my.onlineBookingApproved), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('rejects a request with a review note', (tester) async {
    api.onlineBookings.add(_online());
    await tester.pumpWidget(wrap(const OnlineBookingsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('onlineBookingCard-online-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rejectOnlineBooking')));
    await tester.pumpAndSettle();
    expect(find.text(_my.rejectRequestQuestion), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('reviewNoteField')),
      'Slip not found',
    );
    await tester.tap(find.byKey(const Key('confirmRejectOnlineBooking')));
    await tester.pumpAndSettle();

    expect(api.rejectOnlineBookingCalls, 1);
    expect(api.onlineBookings.single.status, 'rejected');
    expect(api.onlineBookings.single.reviewNote, 'Slip not found');
    expect(find.text(_my.onlineBookingRejected), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('shows the no-refund notice for a paid cancellation', (
    tester,
  ) async {
    api.onlineBookings.add(
      _online(status: 'cancelled', noRefund: true),
    );
    await tester.pumpWidget(wrap(const OnlineBookingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text(_my.onlineBookingPaidCancelled), findsOneWidget);
    await tester.tap(find.byKey(const Key('onlineBookingCard-online-1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('noRefundNoticeBox')), findsOneWidget);
    expect(find.text(_my.noRefundNotice), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('filters requests by status and shows cached data offline', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(3000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    api.onlineBookings.addAll([
      _online(),
      _online(id: 'online-2', teamName: 'Offline FC', status: 'confirmed'),
    ]);
    await tester.pumpWidget(wrap(const OnlineBookingsScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('onlineBookingCard-online-1')), findsOneWidget);
    expect(find.byKey(const Key('onlineBookingCard-online-2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('onlineFilter-confirmed')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('onlineBookingCard-online-1')), findsNothing);
    expect(find.byKey(const Key('onlineBookingCard-online-2')), findsOneWidget);

    api.onlineBookingsError = ApiException(
      0,
      'NETWORK_ERROR',
      'Cannot reach the server',
    );
    await tester.tap(find.byKey(const Key('refreshOnlineBookings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('onlineBookingsError')), findsOneWidget);
    expect(find.byKey(const Key('onlineBookingCard-online-2')), findsOneWidget);
    await disposeTree(tester);
  });
}
