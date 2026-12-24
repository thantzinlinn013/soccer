import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soccer/core/security/token_store.dart';
import 'package:soccer/data/remote/api_client.dart';
import 'package:soccer/domain/models/billing.dart';

void main() {
  final token = AuthToken(
    token: 'token-1',
    expiresAt: DateTime.now().toUtc().add(const Duration(days: 30)),
  );

  Map<String, dynamic> ownerJson() => {
    'id': 'owner-1',
    'phone': '09111111111',
    'ownerName': 'Owner',
    'fieldName': 'Field',
    'publicId': 'abc123def0',
    'status': 'active',
    'plan': 'trial',
    'planExpiresAt': DateTime.now()
        .toUtc()
        .add(const Duration(days: 7))
        .toIso8601String(),
    'access': 'active',
    'trial': true,
  };

  test('register sends the account fields and stores the session', () async {
    late Map<String, dynamic> body;
    final client = MockClient((request) async {
      body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(request.url.path, '/api/v1/auth/register');
      return http.Response(
        jsonEncode({
          'token': 'issued',
          'expiresAt': DateTime.now()
              .toUtc()
              .add(const Duration(days: 180))
              .toIso8601String(),
          'owner': ownerJson(),
        }),
        201,
        headers: {'content-type': 'application/json'},
      );
    });
    final store = InMemoryTokenStore();
    final api = ApiClient(store, client: client, baseUrl: 'http://test/api/v1');

    final profile = await api.register(
      ownerName: 'Owner',
      fieldName: 'Field',
      phone: '09111111111',
      password: 'secret1',
    );

    expect(body['phone'], '09111111111');
    expect(body['password'], 'secret1');
    expect(body['ownerName'], 'Owner');
    expect(body['fieldName'], 'Field');
    expect(profile.publicId, 'abc123def0');
    expect((await store.read())!.token, 'issued');
  });

  test('login stores the session and logout clears it', () async {
    var logoutCalled = false;
    final client = MockClient((request) async {
      if (request.url.path == '/api/v1/auth/login') {
        return http.Response(
          jsonEncode({
            'token': 'issued',
            'expiresAt': DateTime.now()
                .toUtc()
                .add(const Duration(days: 180))
                .toIso8601String(),
            'owner': ownerJson(),
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      expect(request.url.path, '/api/v1/auth/logout');
      expect(request.headers['Authorization'], 'Bearer issued');
      logoutCalled = true;
      return http.Response(
        jsonEncode({'ok': true}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final store = InMemoryTokenStore();
    final api = ApiClient(store, client: client, baseUrl: 'http://test/api/v1');

    final profile = await api.login(phone: '09111111111', password: 'secret1');
    expect(profile.ownerName, 'Owner');
    expect((await store.read())!.token, 'issued');

    await api.logout();
    expect(logoutCalled, isTrue);
    expect(await store.read(), isNull);
  });

  test('submits a payment notice and reads platform locations', () async {
    final client = MockClient((request) async {
      if (request.url.path == '/api/v1/public/platform') {
        return http.Response(
          jsonEncode({
            'locations': [
              {
                'id': 'yangon-hlaing',
                'region': 'Yangon Region',
                'township': 'Hlaing',
                'monthlyPrice': 30000,
              },
              {
                'id': 'shan-taunggyi',
                'region': 'Shan State',
                'township': 'Taunggyi',
                'monthlyPrice': 0,
              },
            ],
            'kbzpayName': 'KBZ',
            'kbzpayPhone': '0999',
            'wavepayName': '',
            'wavepayPhone': '',
            'bankName': '',
            'bankAccountName': '',
            'bankAccountNumber': '',
            'instructions': 'Pay first',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      expect(request.url.path, '/api/v1/account/payments');
      expect(request.headers['Authorization'], 'Bearer token-1');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['plan'], 'monthly');
      expect(body['method'], 'kbzpay');
      expect(body['senderName'], 'U Kyaw');
      return http.Response(
        jsonEncode({
          'payment': {
            'id': 'payment-1',
            'ownerId': 'owner-1',
            'plan': 'monthly',
            'amount': 30000,
            'method': 'kbzpay',
            'senderPhone': '09111111111',
            'senderName': 'U Kyaw',
            'status': 'pending',
            'createdAt': DateTime.now().toUtc().toIso8601String(),
          },
        }),
        201,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = ApiClient(
      InMemoryTokenStore(token),
      client: client,
      baseUrl: 'http://test/api/v1',
    );

    final info = await api.fetchPlatformInfo();
    expect(info.locations, hasLength(2));
    final hlaing = info.locations.firstWhere(
      (location) => location.id == 'yangon-hlaing',
    );
    expect(hlaing.region, 'Yangon Region');
    expect(hlaing.township, 'Hlaing');
    expect(hlaing.monthlyPrice, 30000);
    expect(hlaing.displayName, 'Yangon Region · Hlaing');
    expect(hlaing.hasConfiguredPrice, isTrue);
    final taunggyi = info.locations.firstWhere(
      (location) => location.id == 'shan-taunggyi',
    );
    expect(taunggyi.monthlyPrice, 0);
    expect(taunggyi.hasConfiguredPrice, isFalse);

    final payment = await api.submitPayment(
      plan: 'monthly',
      method: 'kbzpay',
      senderPhone: '09111111111',
      senderName: 'U Kyaw',
    );
    expect(payment.id, 'payment-1');
    expect(payment.status, 'pending');
    expect(payment.senderName, 'U Kyaw');
  });

  test('submits custom months and deletes a reviewed payment notice', () async {
    final client = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer token-1');
      if (request.method == 'DELETE') {
        expect(request.url.path, '/api/v1/account/payments/payment-3');
        return http.Response(
          jsonEncode({'ok': true}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/account/payments');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['plan'], 'custom');
      expect(body['durationMonths'], 7);
      expect(body['senderName'], 'Daw Hla');
      return http.Response(
        jsonEncode({
          'payment': {
            'id': 'payment-3',
            'ownerId': 'owner-1',
            'plan': 'custom-7m',
            'durationMonths': 7,
            'amount': 210000,
            'method': 'kbzpay',
            'senderPhone': '09111111111',
            'senderName': 'Daw Hla',
            'status': 'pending',
            'createdAt': DateTime.now().toUtc().toIso8601String(),
          },
        }),
        201,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = ApiClient(
      InMemoryTokenStore(token),
      client: client,
      baseUrl: 'http://test/api/v1',
    );

    final payment = await api.submitPayment(
      plan: 'custom',
      durationMonths: 7,
      method: 'kbzpay',
      senderPhone: '09111111111',
      senderName: 'Daw Hla',
    );
    expect(payment.plan, 'custom-7m');
    expect(payment.durationMonths, 7);
    expect(payment.amount, 210000);

    await api.deletePayment('payment-3');
  });

  test('updates account name and phone', () async {
    final client = MockClient((request) async {
      expect(request.method, 'PATCH');
      expect(request.url.path, '/api/v1/account/me');
      expect(request.headers['Authorization'], 'Bearer token-1');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['ownerName'], 'Ko Zaw');
      expect(body['phone'], '09777111222');
      return http.Response(
        jsonEncode({
          'owner': ownerJson()
            ..['ownerName'] = 'Ko Zaw'
            ..['phone'] = '09777111222',
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = ApiClient(
      InMemoryTokenStore(token),
      client: client,
      baseUrl: 'http://test/api/v1',
    );

    final profile = await api.updateAccount(
      ownerName: 'Ko Zaw',
      phone: '09777111222',
    );
    expect(profile.ownerName, 'Ko Zaw');
    expect(profile.phone, '09777111222');
  });

  test('push parses per-item results', () async {
    final client = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer token-1');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['deviceId'], 'device-1');
      return http.Response(
        jsonEncode({
          'results': [
            {
              'collection': 'bookings',
              'id': '11111111-1111-4111-8111-111111111111',
              'ok': true,
              'status': 'applied',
            },
            {
              'collection': 'expenses',
              'id': '22222222-2222-4222-8222-222222222222',
              'ok': false,
              'code': 'CONFLICT',
              'serverUpdatedAt': '2026-12-14T02:00:00.000Z',
              'data': {'amount': 9000},
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = ApiClient(
      InMemoryTokenStore(token),
      client: client,
      baseUrl: 'http://test/api/v1',
    );

    final result = await api.push(
      deviceId: 'device-1',
      changes: [
        {
          'collection': 'bookings',
          'op': 'create',
          'id': '11111111-1111-4111-8111-111111111111',
          'data': {},
          'updatedAt': '2026-12-14T01:00:00.000Z',
        },
      ],
    );

    expect(result.results, hasLength(2));
    expect(result.results.first.ok, isTrue);
    expect(result.results.last.code, 'CONFLICT');
    expect(result.results.last.data!['amount'], 9000);
  });

  test('maps API errors and keeps details', () async {
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'error': {
            'code': 'SLOT_TAKEN',
            'message': 'This time slot is already booked',
            'details': {'id': 'existing'},
          },
        }),
        409,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = ApiClient(
      InMemoryTokenStore(token),
      client: client,
      baseUrl: 'http://test/api/v1',
    );

    await expectLater(
      api.pull(deviceId: 'device-1'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'status', 409)
            .having((error) => error.code, 'code', 'SLOT_TAKEN')
            .having(
              (error) => (error.details as Map)['id'],
              'details id',
              'existing',
            ),
      ),
    );
  });

  test('maps a lost connection to NETWORK_ERROR', () async {
    final client = MockClient((_) async {
      throw http.ClientException('connection refused');
    });
    final api = ApiClient(
      InMemoryTokenStore(token),
      client: client,
      baseUrl: 'http://test/api/v1',
    );

    await expectLater(
      api.pull(deviceId: 'device-1'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.code,
          'code',
          'NETWORK_ERROR',
        ),
      ),
    );
  });

  test('refreshes a revoked token once and retries the request', () async {
    var pullCalls = 0;
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/auth/refresh')) {
        return http.Response(
          jsonEncode({
            'token': 'token-2',
            'expiresAt': DateTime.now()
                .toUtc()
                .add(const Duration(days: 180))
                .toIso8601String(),
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      pullCalls += 1;
      if (pullCalls == 1) {
        return http.Response(
          jsonEncode({
            'error': {'code': 'TOKEN_REVOKED', 'message': 'revoked'},
          }),
          401,
          headers: {'content-type': 'application/json'},
        );
      }

      expect(request.headers['Authorization'], 'Bearer token-2');
      return http.Response(
        jsonEncode({'changes': [], 'hasMore': false}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final store = InMemoryTokenStore(token);
    final api = ApiClient(store, client: client, baseUrl: 'http://test/api/v1');

    final result = await api.pull(deviceId: 'device-1');

    expect(result.changes, isEmpty);
    expect((await store.read())!.token, 'token-2');
  });

  test('reads platform locations sorted by region and township', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/v1/public/platform');
      return http.Response(
        jsonEncode({
          'locations': [
            {
              'id': 'yangon-hlaing',
              'region': 'Yangon Region',
              'township': 'Hlaing',
              'monthlyPrice': 30000,
            },
            {
              'id': 'mandalay-chanayethazan',
              'region': 'Mandalay Region',
              'township': 'Chanayethazan',
              'monthlyPrice': 25000,
            },
            {
              'id': 'yangon-mayangone',
              'region': 'Yangon Region',
              'township': 'Mayangone',
              'monthlyPrice': 35000,
            },
          ],
          'kbzpayName': 'KBZ',
          'kbzpayPhone': '0999',
          'wavepayName': '',
          'wavepayPhone': '',
          'bankName': '',
          'bankAccountName': '',
          'bankAccountNumber': '',
          'instructions': '',
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = ApiClient(
      InMemoryTokenStore(token),
      client: client,
      baseUrl: 'http://test/api/v1',
    );

    final info = await api.fetchPlatformInfo();
    expect(info.locations, hasLength(3));
    expect(info.locations.map((location) => location.id).toList(), [
      'mandalay-chanayethazan',
      'yangon-hlaing',
      'yangon-mayangone',
    ]);
  });

  test('reads assigned location pricing on the owner profile', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/v1/account/me');
      expect(request.headers['Authorization'], 'Bearer token-1');
      return http.Response(
        jsonEncode({
          'owner': ownerJson()
            ..['locationId'] = 'yangon-hlaing'
            ..['location'] = {
              'id': 'yangon-hlaing',
              'region': 'Yangon Region',
              'township': 'Hlaing',
              'monthlyPrice': 45000,
            },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = ApiClient(
      InMemoryTokenStore(token),
      client: client,
      baseUrl: 'http://test/api/v1',
    );

    final profile = await api.fetchProfile();
    expect(profile.location, isNotNull);
    expect(profile.location!.displayName, 'Yangon Region · Hlaing');
    expect(profile.location!.monthlyPrice, 45000);
    expect(profile.pricingConfigured, isTrue);
  });

  test('reads settings, lists online bookings and approves or rejects them', () async {
    final requests = <String>[];
    Map<String, dynamic> onlineJson({String status = 'pending_review'}) => {
      'id': 'online-1',
      'teamName': 'Client FC',
      'phone': '09987654321',
      'date': '2026-12-25',
      'startTime': '16:00',
      'endTime': '17:00',
      'durationMinutes': 60,
      'price': 25000,
      'status': status,
      'holdExpiresAt': '2026-12-23T10:00:00.000Z',
      'payment': {
        'senderName': 'Client Payer',
        'senderPhone': '09987654321',
        'transactionRef': 'TXN-1',
        'slipImage': null,
        'submittedAt': '2026-12-23T09:00:00.000Z',
      },
      'reviewNote': null,
      'reviewedAt': null,
      'bookingId': null,
      'cancelledAt': null,
      'cancelledBy': null,
      'noRefund': false,
      'noRefundNotice': null,
      'createdAt': '2026-12-23T08:00:00.000Z',
      'updatedAt': '2026-12-23T09:00:00.000Z',
    };
    final client = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer token-1');
      requests.add(
        '${request.method} ${request.url.path}${request.url.hasQuery ? '?${request.url.query}' : ''}',
      );
      if (request.url.path.endsWith('/settings')) {
        return http.Response(
          jsonEncode({
            'onlineBookingEnabled': true,
            'onlineBookingPrice': 25000,
            'effectiveOnlineBookingPrice': 25000,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path.endsWith('/online-bookings')) {
        return http.Response(
          jsonEncode({
            'items': [onlineJson()],
            'total': 1,
            'page': 1,
            'limit': 200,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final body = request.body.isEmpty
          ? const <String, dynamic>{}
          : jsonDecode(request.body) as Map<String, dynamic>;
      if (request.url.path.endsWith('/approve')) {
        expect(body['reviewNote'], 'Paid');
        return http.Response(
          jsonEncode({'onlineBooking': onlineJson(status: 'confirmed')}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path.endsWith('/reject')) {
        expect(body['reviewNote'], 'No slip');
        return http.Response(
          jsonEncode({'onlineBooking': onlineJson(status: 'rejected')}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('{}', 404);
    });
    final api = ApiClient(
      InMemoryTokenStore(token),
      client: client,
      baseUrl: 'http://test/api/v1',
    );

    final settings = await api.fetchSettings();
    expect(settings['onlineBookingPrice'], 25000);

    final list = await api.fetchOnlineBookings(
      status: 'pending_review',
      limit: 200,
    );
    expect(list, hasLength(1));
    expect(list.single.payment!.transactionRef, 'TXN-1');
    expect(list.single.price, 25000);

    final approved = await api.approveOnlineBooking(
      'online-1',
      reviewNote: 'Paid',
    );
    expect(approved.status, 'confirmed');
    final rejected = await api.rejectOnlineBooking(
      'online-1',
      reviewNote: 'No slip',
    );
    expect(rejected.status, 'rejected');

    expect(requests, [
      'GET /api/v1/settings',
      'GET /api/v1/online-bookings?status=pending_review&page=1&limit=200',
      'POST /api/v1/online-bookings/online-1/approve',
      'POST /api/v1/online-bookings/online-1/reject',
    ]);
  });

  test('reads admin contact channels and exchanges support messages', () async {
    final messages = <Map<String, dynamic>>[
      {
        'id': 'm1',
        'ownerId': 'owner-1',
        'sender': 'admin',
        'body': 'Hello from admin',
        'createdAt': DateTime.utc(2026, 12, 24, 8).toIso8601String(),
      },
    ];
    late Map<String, dynamic> posted;
    final client = MockClient((request) async {
      if (request.url.path == '/api/v1/public/platform') {
        return http.Response(
          jsonEncode({
            'locations': const [],
            'adminContactPhone': '09-450516036',
            'adminTelegramUrl': 'https://t.me/thant013',
            'adminContactNote': 'Reply within 24 hours',
            'kbzpayName': '',
            'kbzpayPhone': '',
            'wavepayName': '',
            'wavepayPhone': '',
            'bankName': '',
            'bankAccountName': '',
            'bankAccountNumber': '',
            'instructions': '',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      expect(request.headers['Authorization'], 'Bearer token-1');
      if (request.url.path == '/api/v1/support/messages' &&
          request.method == 'GET') {
        return http.Response(
          jsonEncode({'items': messages, 'unread': 0}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path == '/api/v1/support/messages' &&
          request.method == 'POST') {
        posted = jsonDecode(request.body) as Map<String, dynamic>;
        final message = {
          'id': 'm2',
          'ownerId': 'owner-1',
          'sender': 'owner',
          'body': posted['body'],
          'createdAt': DateTime.utc(2026, 12, 24, 9).toIso8601String(),
        };
        messages.add(message);
        return http.Response(
          jsonEncode({'message': message}),
          201,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path == '/api/v1/support/unread') {
        return http.Response(
          jsonEncode({'unread': 1}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      fail('Unexpected request ${request.method} ${request.url}');
    });
    final store = InMemoryTokenStore();
    await store.write(token);
    final api = ApiClient(store, client: client, baseUrl: 'http://test/api/v1');

    final info = await api.fetchPlatformInfo();
    expect(info.adminContactPhone, '09-450516036');
    expect(info.adminTelegramUrl, 'https://t.me/thant013');
    expect(info.adminContactNote, 'Reply within 24 hours');
    expect(info.hasAdminTelegram, isTrue);
    expect(info.hasAdminPhone, isTrue);
    expect(info.adminTelegramUri.toString(), 'https://t.me/thant013');
    expect(info.adminPhoneUri.toString(), 'tel:09450516036');

    final listed = await api.fetchSupportMessages();
    expect(listed, hasLength(1));
    expect(listed.single.isAdmin, isTrue);
    expect(listed.single.body, 'Hello from admin');

    expect(await api.fetchSupportUnread(), 1);
    final sent = await api.sendSupportMessage('Please help');
    expect(posted['body'], 'Please help');
    expect(sent.sender, 'owner');
    expect(sent.body, 'Please help');
  });

  test('normalizes telegram handles and phone numbers for contact links', () {
    const byHandle = PlatformInfo(
      adminContactPhone: '09 450 516 036',
      adminTelegramUrl: '@thant013',
      kbzpayName: '',
      kbzpayPhone: '',
      wavepayName: '',
      wavepayPhone: '',
      bankName: '',
      bankAccountName: '',
      bankAccountNumber: '',
      instructions: '',
    );
    expect(byHandle.adminTelegramUri.toString(), 'https://t.me/thant013');
    expect(byHandle.adminPhoneUri.toString(), 'tel:09450516036');

    const empty = PlatformInfo(
      kbzpayName: '',
      kbzpayPhone: '',
      wavepayName: '',
      wavepayPhone: '',
      bankName: '',
      bankAccountName: '',
      bankAccountNumber: '',
      instructions: '',
    );
    expect(empty.hasAdminTelegram, isFalse);
    expect(empty.hasAdminPhone, isFalse);
  });

  test(
    'registers and unregisters a push token with the owner session',
    () async {
      final calls = <Map<String, dynamic>>[];
      final client = MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer token-1');
        expect(request.method, 'POST');
        calls.add({'path': request.url.path, 'body': jsonDecode(request.body)});
        return http.Response(
          jsonEncode({'ok': true}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final store = InMemoryTokenStore();
      await store.write(token);
      final api = ApiClient(
        store,
        client: client,
        baseUrl: 'http://test/api/v1',
      );

      await api.registerPushToken(token: 'fcm-token-1234567890');
      await api.unregisterPushToken('fcm-token-1234567890');

      expect(calls, [
        {
          'path': '/api/v1/push/register',
          'body': {'token': 'fcm-token-1234567890', 'platform': 'android'},
        },
        {
          'path': '/api/v1/push/unregister',
          'body': {'token': 'fcm-token-1234567890'},
        },
      ]);
    },
  );
}
