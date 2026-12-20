import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soccer/core/security/token_store.dart';
import 'package:soccer/data/remote/api_client.dart';

void main() {
  final token = AuthToken(
    token: 'token-1',
    expiresAt: DateTime.now().toUtc().add(const Duration(days: 30)),
  );

  test('setup sends hashed credentials and stores the session', () async {
    late Map<String, dynamic> body;
    final client = MockClient((request) async {
      body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(request.url.path, '/api/v1/auth/setup');
      return http.Response(
        jsonEncode({
          'token': 'issued',
          'expiresAt': DateTime.now()
              .toUtc()
              .add(const Duration(days: 180))
              .toIso8601String(),
        }),
        201,
        headers: {'content-type': 'application/json'},
      );
    });
    final store = InMemoryTokenStore();
    final api = ApiClient(store, client: client, baseUrl: 'http://test/api/v1');

    await api.setup(
      pinHash: r'$2a$04$hash',
      pinSalt: r'$2a$04$salt',
      recoveryCodeHash: r'$2a$04$recovery',
      recoveryCodeSalt: r'$2a$04$salt',
      pinUpdatedAt: '2026-12-14T01:00:00.000Z',
      recoveryCodeCreatedAt: '2026-12-14T01:00:00.000Z',
      deviceId: 'device-1',
    );

    expect(body['pinHash'], r'$2a$04$hash');
    expect(body['deviceId'], 'device-1');
    expect(await store.read(), isNotNull);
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
}
