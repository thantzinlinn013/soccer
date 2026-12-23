import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/core/security/biometric_service.dart';
import 'package:soccer/core/security/credential_store.dart';
import 'package:soccer/core/security/pin.dart';
import 'package:soccer/core/security/token_store.dart';
import 'package:soccer/data/local/app_database.dart';
import 'package:soccer/data/remote/api_client.dart';
import 'package:soccer/data/repositories/auth_repository.dart';
import 'package:soccer/data/repositories/booking_repository.dart';
import 'package:soccer/data/repositories/online_booking_repository.dart';
import 'package:soccer/data/repositories/report_repository.dart';
import 'package:soccer/data/sync/sync_engine.dart';
import 'package:soccer/domain/models/app_settings.dart';
import 'package:soccer/domain/models/booking_status.dart';
import 'package:soccer/domain/models/online_booking.dart';

import '../helpers/fake_sync_api.dart';

Map<String, dynamic> _onlineJson({
  String id = 'online-1',
  String status = 'pending_review',
  bool noRefund = false,
}) {
  return {
    'id': id,
    'teamName': 'Client FC',
    'phone': '09987654321',
    'date': '2026-12-25',
    'startTime': '16:00',
    'endTime': '17:00',
    'durationMinutes': 60,
    'price': 25000,
    'status': status,
    'holdExpiresAt': DateTime.now()
        .toUtc()
        .add(const Duration(minutes: 10))
        .toIso8601String(),
    'payment': {
      'senderName': 'Client Payer',
      'senderPhone': '09987654321',
      'transactionRef': 'TXN-123456',
      'slipImage': null,
      'submittedAt': DateTime.now().toUtc().toIso8601String(),
    },
    'reviewNote': null,
    'reviewedAt': null,
    'bookingId': null,
    'cancelledAt': null,
    'cancelledBy': null,
    'noRefund': noRefund,
    'noRefundNotice': noRefund ? 'No refund after payment once cancelled.' : null,
    'createdAt': DateTime.now().toUtc().toIso8601String(),
    'updatedAt': DateTime.now().toUtc().toIso8601String(),
  };
}

void main() {
  late AppDatabase database;
  late FakeSyncApi api;
  late OnlineBookingRepository onlineRepo;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    api = FakeSyncApi();
    onlineRepo = OnlineBookingRepository(database, api);
  });

  tearDown(() => database.close());

  test('refresh caches requests and approve/reject update the local copy', () async {
    api.onlineBookings.add(OnlineBooking.fromJson(_onlineJson()));
    await onlineRepo.refresh();

    var cached = await onlineRepo.cached();
    expect(cached, hasLength(1));
    expect(cached.single.isPendingReview, isTrue);
    expect(cached.single.payment!.transactionRef, 'TXN-123456');
    expect(cached.single.price, 25000);

    final approved = await onlineRepo.approve('online-1', reviewNote: 'Seen');
    expect(api.approveOnlineBookingCalls, 1);
    expect(approved.status, 'confirmed');
    expect(approved.reviewNote, 'Seen');

    cached = await onlineRepo.cached();
    expect(cached.single.status, 'confirmed');
    expect(cached.single.reviewNote, 'Seen');
    expect(cached.single.canApprove, isFalse);

    api.onlineBookings.add(
      OnlineBooking.fromJson(_onlineJson(id: 'online-2', status: 'pending_review')),
    );
    await onlineRepo.refresh();
    final rejected = await onlineRepo.reject('online-2', reviewNote: 'Not found');
    expect(api.rejectOnlineBookingCalls, 1);
    expect(rejected.status, 'rejected');
    expect((await onlineRepo.cached()).first.status, 'rejected');
  });

  test('offline refresh keeps the cached requests visible', () async {
    api.onlineBookings.add(OnlineBooking.fromJson(_onlineJson()));
    await onlineRepo.refresh();

    api.onlineBookingsError = ApiException(0, 'NETWORK_ERROR', 'offline');
    await expectLater(onlineRepo.refresh(), throwsA(isA<ApiException>()));
    expect((await onlineRepo.cached()).single.id, 'online-1');
  });

  test('paid cancelled local booking counts the prepayment as income', () async {
    final bookings = BookingRepository(database);
    final now = DateTime.now().toUtc();
    await database
        .into(database.bookings)
        .insert(
          BookingsCompanion.insert(
            id: 'booking-paid',
            teamName: 'Client FC',
            date: '2026-12-25',
            startTime: '16:00',
            endTime: '17:00',
            price: 25000,
            status: const Value('cancelled'),
            source: const Value('online'),
            paymentStatus: const Value('paid'),
            paidAmount: const Value(25000),
            cancelledBy: const Value('client'),
            createdAt: now,
            updatedAt: now,
            syncStatus: const Value('synced'),
          ),
        );
    final booking = await bookings.getById('booking-paid');
    expect(booking, isNotNull);
    expect(booking!.isPaidOnline, isTrue);
    expect(booking.hasNoRefund, isTrue);
    expect(booking.recognizedIncome, 25000);

    final report = await ReportRepository(
      database,
    ).getMonthlyReport('2026-12');
    expect(report.totals.income, 25000);
    expect(report.totals.completedCount, 0);
  });

  test('sync pull caches online bookings and new booking fields', () async {
    final tokens = InMemoryTokenStore();
    await tokens.write(
      AuthToken(
        token: 'token',
        expiresAt: DateTime.now().toUtc().add(const Duration(days: 30)),
      ),
    );
    final auth = AuthRepository(
      database,
      credentials: InMemoryCredentialStore(),
      biometrics: FakeBiometricService(available: false),
      hasher: const PinHasher(logRounds: 4),
    );
    final engine = SyncEngine(database, api, auth, tokens);
    final updatedAt = DateTime.now().toUtc();

    api.pullResult = PullResult(
      changes: [
        RemoteChange(
          collection: 'bookings',
          op: 'update',
          id: 'booking-online',
          updatedAt: updatedAt,
          data: {
            'teamName': 'Client FC',
            'phone': '09987654321',
            'date': '2026-12-25',
            'startTime': '16:00',
            'durationMinutes': 60,
            'endTime': '17:00',
            'price': 25000,
            'deposit': null,
            'depositRefunded': null,
            'status': 'cancelled',
            'completedAt': null,
            'cancelledAt': updatedAt.toIso8601String(),
            'note': 'Online booking',
            'source': 'online',
            'paymentStatus': 'paid',
            'paidAmount': 25000,
            'cancelledBy': 'owner',
            'onlineBookingId': 'online-1',
            'createdAt': updatedAt.toIso8601String(),
          },
        ),
        RemoteChange(
          collection: 'onlineBookings',
          op: 'create',
          id: 'online-1',
          updatedAt: updatedAt,
          data: _onlineJson(status: 'confirmed'),
        ),
      ],
      hasMore: false,
    );

    final outcome = await engine.syncNow();
    expect(outcome.phase, SyncOutcomePhase.synced);

    final booking = await BookingRepository(database).getById('booking-online');
    expect(booking, isNotNull);
    expect(booking!.status, BookingStatus.cancelled);
    expect(booking.source, 'online');
    expect(booking.paymentStatus, 'paid');
    expect(booking.paidAmount, 25000);
    expect(booking.cancelledBy, 'owner');
    expect(booking.onlineBookingId, 'online-1');
    expect(booking.hasNoRefund, isTrue);

    final cached = await onlineRepo.cached();
    expect(cached, hasLength(1));
    expect(cached.single.status, 'confirmed');
    expect(cached.single.payment!.senderName, 'Client Payer');
  });

  test('online booking settings are queued and pushed with owner phone', () async {
    final tokens = InMemoryTokenStore();
    await tokens.write(
      AuthToken(
        token: 'token',
        expiresAt: DateTime.now().toUtc().add(const Duration(days: 30)),
      ),
    );
    final auth = AuthRepository(
      database,
      credentials: InMemoryCredentialStore(),
      biometrics: FakeBiometricService(available: false),
      hasher: const PinHasher(logRounds: 4),
    );
    final engine = SyncEngine(database, api, auth, tokens);

    await auth.setOwnerPhone('09 123 456 789');
    await auth.saveOnlineBookingSettings(
      enabled: true,
      price: 25000,
      accountName: 'Test Field KBZPay',
      accountPhone: '09555000111',
      qrImage: 'data:image/png;base64,AAAA',
      instructions: 'Transfer the exact amount.',
    );

    final settings = await auth.getSettings();
    expect(settings.onlineBookingEnabled, isTrue);
    expect(settings.effectiveOnlineBookingPrice, 25000);
    expect(settings.paymentQrImage, 'data:image/png;base64,AAAA');

    final outcome = await engine.syncNow();
    expect(outcome.phase, SyncOutcomePhase.synced);
    expect(api.settings, hasLength(1));
    expect(api.settings.single, {
      'ownerPhone': '09 123 456 789',
      'onlineBookingEnabled': true,
      'onlineBookingPrice': 25000,
      'paymentAccountName': 'Test Field KBZPay',
      'paymentAccountPhone': '09555000111',
      'paymentQrImage': 'data:image/png;base64,AAAA',
      'paymentInstructions': 'Transfer the exact amount.',
    });
    expect(await engine.pendingCount(), 0);
  });

  test('default online booking price falls back to 15000', () {
    final defaults = AppSettings.defaults();
    expect(defaults.onlineBookingEnabled, isFalse);
    expect(defaults.effectiveOnlineBookingPrice, 15000);
    expect(
      defaults.copyWith(onlineBookingPrice: 30000).effectiveOnlineBookingPrice,
      30000,
    );
  });
}
