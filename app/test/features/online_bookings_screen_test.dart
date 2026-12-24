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

import '../helpers/fake_notification_service.dart';
import '../helpers/fake_sync_api.dart';

final _my = lookupAppLocalizations(const Locale('my'));

OnlineBooking _online({
  String id = 'online-1',
  String teamName = 'Client FC',
  String status = 'pending_review',
  bool noRefund = false,
  DateTime? deletedAt,
  String? deletedBy,
  String? deleteReason,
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
    deletedAt: deletedAt,
    deletedBy: deletedBy,
    deleteReason: deleteReason,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  late AppDatabase database;
  late FakeSyncApi api;
  late InMemoryTokenStore tokens;
  late FakeLocalNotificationService notifications;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    api = FakeSyncApi();
    tokens = InMemoryTokenStore();
    notifications = FakeLocalNotificationService();
  });

  tearDown(() => database.close());

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }

  Widget wrap(Widget child, {bool readOnly = false}) {
    final settings = readOnly
        ? AppSettings.defaults().copyWith(accessMode: 'suspended')
        : AppSettings.defaults();
    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        syncApiProvider.overrideWithValue(api),
        tokenStoreProvider.overrideWithValue(tokens),
        localNotificationServiceProvider.overrideWithValue(notifications),
        connectivityServiceProvider.overrideWithValue(
          FixedConnectivityService(false),
        ),
        settingsProvider.overrideWith((ref) => Stream.value(settings)),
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
    // Pending review requests cannot be manually deleted.
    expect(find.byKey(const Key('deleteOnlineBooking-online-1')), findsNothing);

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

  testWidgets('deletes a finished request from the list after confirmation', (
    tester,
  ) async {
    api.onlineBookings.add(
      _online(id: 'confirmed-1', status: 'confirmed'),
    );
    api.onlineBookings.add(_online(id: 'pending-1'));
    await tester.pumpWidget(wrap(const OnlineBookingsScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('deleteOnlineBooking-confirmed-1')), findsOneWidget);
    expect(find.byKey(const Key('deleteOnlineBooking-pending-1')), findsNothing);

    await tester.tap(find.byKey(const Key('deleteOnlineBooking-confirmed-1')));
    await tester.pumpAndSettle();
    expect(find.text(_my.deleteOnlineBookingQuestion), findsOneWidget);
    expect(find.text(_my.deleteOnlineBookingHint), findsOneWidget);

    // Closing the dialog must not delete anything.
    await tester.tap(find.text(_my.close).last);
    await tester.pumpAndSettle();
    expect(api.deleteOnlineBookingCalls, 0);
    expect(find.byKey(const Key('onlineBookingCard-confirmed-1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('deleteOnlineBooking-confirmed-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmDeleteOnlineBooking')));
    await tester.pumpAndSettle();

    expect(api.deleteOnlineBookingCalls, 1);
    expect(find.byKey(const Key('onlineBookingCard-confirmed-1')), findsNothing);
    expect(find.byKey(const Key('onlineBookingCard-pending-1')), findsOneWidget);
    expect(find.text(_my.onlineBookingDeleted), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('deletes a finished request from the detail sheet', (tester) async {
    api.onlineBookings.add(_online(id: 'rejected-1', status: 'rejected'));
    await tester.pumpWidget(wrap(const OnlineBookingsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('onlineBookingCard-rejected-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('deleteOnlineBookingDetail')), findsOneWidget);

    await tester.tap(find.byKey(const Key('deleteOnlineBookingDetail')));
    await tester.pumpAndSettle();
    // Closing the dialog must keep the detail sheet and the request intact.
    await tester.tap(find.text(_my.close).last);
    await tester.pumpAndSettle();
    expect(api.deleteOnlineBookingCalls, 0);
    expect(find.byKey(const Key('deleteOnlineBookingDetail')), findsOneWidget);

    await tester.tap(find.byKey(const Key('deleteOnlineBookingDetail')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmDeleteOnlineBooking')));
    await tester.pumpAndSettle();

    expect(api.deleteOnlineBookingCalls, 1);
    expect(find.byKey(const Key('onlineBookingCard-rejected-1')), findsNothing);
    expect(find.text(_my.onlineBookingDeleted), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('shows a delete error when the server refuses deletion', (
    tester,
  ) async {
    api.onlineBookings.add(_online(id: 'confirmed-1', status: 'confirmed'));
    api.deleteOnlineBookingError = ApiException(
      409,
      'ONLINE_BOOKING_NOT_DELETABLE',
      'Not deletable',
    );
    await tester.pumpWidget(wrap(const OnlineBookingsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('deleteOnlineBooking-confirmed-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmDeleteOnlineBooking')));
    await tester.pumpAndSettle();

    expect(find.text(_my.onlineBookingNotDeletable), findsOneWidget);
    expect(find.byKey(const Key('onlineBookingCard-confirmed-1')), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('shows auto-delete notices inside the requests screen and dismisses them', (
    tester,
  ) async {
    final now = DateTime.now().toUtc();
    api.onlineBookingNotices.add(
      _online(
        id: 'auto-1',
        status: 'confirmed',
        deletedAt: now,
        deletedBy: 'system',
        deleteReason: 'confirmed_ended',
      ),
    );
    await tester.pumpWidget(wrap(const OnlineBookingsScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('onlineBookingNotice-auto-1')), findsOneWidget);
    expect(find.text(_my.onlineBookingAutoDeletedTitle), findsOneWidget);
    expect(find.text(_my.onlineBookingAutoDeletedConfirmed), findsOneWidget);
    expect(find.textContaining('Client FC'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dismissOnlineBookingNotice-auto-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('onlineBookingNotice-auto-1')), findsNothing);

    // Refreshing again keeps the dismissed notice hidden.
    await tester.tap(find.byKey(const Key('refreshOnlineBookings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('onlineBookingNotice-auto-1')), findsNothing);
    await disposeTree(tester);
  });

  testWidgets('disables Delete for read-only accounts in list and detail', (
    tester,
  ) async {
    api.onlineBookings.add(_online(id: 'confirmed-1', status: 'confirmed'));
    await tester.pumpWidget(
      wrap(const OnlineBookingsScreen(), readOnly: true),
    );
    await tester.pumpAndSettle();

    final cardDelete = tester.widget<TextButton>(
      find.byKey(const Key('deleteOnlineBooking-confirmed-1')),
    );
    expect(cardDelete.onPressed, isNull);
    expect(api.deleteOnlineBookingCalls, 0);

    await tester.tap(find.byKey(const Key('onlineBookingCard-confirmed-1')));
    await tester.pumpAndSettle();
    final detailDelete = tester.widget<OutlinedButton>(
      find.byKey(const Key('deleteOnlineBookingDetail')),
    );
    expect(detailDelete.onPressed, isNull);
    await disposeTree(tester);
  });

  testWidgets('shows pending review phone notification when new request arrives', (
    tester,
  ) async {
    api.onlineBookings.add(_online(id: 'online-9', teamName: 'Alert FC'));
    await tester.pumpWidget(wrap(const OnlineBookingsScreen()));
    await tester.pumpAndSettle();

    expect(notifications.shown, hasLength(1));
    expect(notifications.shown.single.title, _my.onlineBookingPendingAlertTitle);
    expect(notifications.shown.single.body, contains('Alert FC'));

    await tester.tap(find.byKey(const Key('refreshOnlineBookings')));
    await tester.pumpAndSettle();
    expect(notifications.shown, hasLength(1));
    await disposeTree(tester);
  });
}
