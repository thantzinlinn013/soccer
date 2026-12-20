import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import '../../core/security/token_store.dart';

class ApiException implements Exception {
  ApiException(
    this.statusCode,
    this.code,
    this.message, {
    this.details,
  });

  final int statusCode;
  final String code;
  final String message;
  final Object? details;

  bool get isAuthError => code == 'UNAUTHORIZED' || code == 'TOKEN_REVOKED';

  bool get isNetworkError => code == 'NETWORK_ERROR';

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}

class PushItemResult {
  const PushItemResult({
    required this.collection,
    required this.id,
    required this.ok,
    this.status,
    this.code,
    this.message,
    this.serverUpdatedAt,
    this.data,
  });

  factory PushItemResult.fromJson(Map<String, dynamic> json) {
    return PushItemResult(
      collection: json['collection'] as String? ?? '',
      id: json['id'] as String? ?? '',
      ok: json['ok'] as bool? ?? false,
      status: json['status'] as String?,
      code: json['code'] as String?,
      message: json['message'] as String?,
      serverUpdatedAt: json['serverUpdatedAt'] as String?,
      data: json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : null,
    );
  }

  final String collection;
  final String id;
  final bool ok;
  final String? status;
  final String? code;
  final String? message;
  final String? serverUpdatedAt;
  final Map<String, dynamic>? data;
}

class PushResult {
  const PushResult({required this.results, this.serverTime});

  factory PushResult.fromJson(Map<String, dynamic> json) {
    return PushResult(
      results: (json['results'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PushItemResult.fromJson)
          .toList(),
      serverTime: json['serverTime'] as String?,
    );
  }

  final List<PushItemResult> results;
  final String? serverTime;
}

class RemoteChange {
  const RemoteChange({
    required this.collection,
    required this.op,
    required this.id,
    required this.data,
    required this.updatedAt,
  });

  factory RemoteChange.fromJson(Map<String, dynamic> json) {
    return RemoteChange(
      collection: json['collection'] as String? ?? '',
      op: json['op'] as String? ?? 'update',
      id: json['id'] as String? ?? '',
      data: json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : const {},
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
    );
  }

  final String collection;
  final String op;
  final String id;
  final Map<String, dynamic> data;
  final DateTime updatedAt;
}

class PullResult {
  const PullResult({
    required this.changes,
    required this.hasMore,
    this.nextSince,
    this.serverTime,
  });

  factory PullResult.fromJson(Map<String, dynamic> json) {
    return PullResult(
      changes: (json['changes'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RemoteChange.fromJson)
          .toList(),
      hasMore: json['hasMore'] as bool? ?? false,
      nextSince: json['nextSince'] as String?,
      serverTime: json['serverTime'] as String?,
    );
  }

  final List<RemoteChange> changes;
  final bool hasMore;
  final String? nextSince;
  final String? serverTime;
}

/// Remote contract used by [SyncEngine]. A fake implements this in tests.
abstract class SyncApi {
  Future<AuthToken> setup({
    required String pinHash,
    required String pinSalt,
    required String recoveryCodeHash,
    required String recoveryCodeSalt,
    required String pinUpdatedAt,
    required String recoveryCodeCreatedAt,
    required String deviceId,
  });

  Future<AuthToken> login({required String pin, required String deviceId});

  Future<AuthToken> refresh();

  Future<void> applyCredentials(Map<String, dynamic> credentials);

  Future<void> applySettings(Map<String, dynamic> settings);

  Future<PushResult> push({
    required String deviceId,
    required List<Map<String, dynamic>> changes,
  });

  Future<PullResult> pull({required String deviceId, String? since});
}

class ApiClient implements SyncApi {
  ApiClient(
    this._tokens, {
    http.Client? client,
    String? baseUrl,
    this.timeout = const Duration(seconds: 20),
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? AppConfig.apiBaseUrl;

  final TokenStore _tokens;
  final http.Client _client;
  final String _baseUrl;
  final Duration timeout;

  Uri _uri(String path, [Map<String, String>? query]) {
    return Uri.parse('$_baseUrl$path').replace(queryParameters: query);
  }

  @override
  Future<AuthToken> setup({
    required String pinHash,
    required String pinSalt,
    required String recoveryCodeHash,
    required String recoveryCodeSalt,
    required String pinUpdatedAt,
    required String recoveryCodeCreatedAt,
    required String deviceId,
  }) async {
    final json = await _send(
      'POST',
      '/auth/setup',
      body: {
        'pinHash': pinHash,
        'pinSalt': pinSalt,
        'recoveryCodeHash': recoveryCodeHash,
        'recoveryCodeSalt': recoveryCodeSalt,
        'pinUpdatedAt': pinUpdatedAt,
        'recoveryCodeCreatedAt': recoveryCodeCreatedAt,
        'deviceId': deviceId,
      },
    );
    final session = _session(json);
    await _tokens.write(session);
    return session;
  }

  @override
  Future<AuthToken> login({
    required String pin,
    required String deviceId,
  }) async {
    final json = await _send(
      'POST',
      '/auth/login',
      body: {'pin': pin, 'deviceId': deviceId},
    );
    final session = _session(json);
    await _tokens.write(session);
    return session;
  }

  @override
  Future<AuthToken> refresh() async {
    final current = await _tokens.read();
    if (current == null) {
      throw ApiException(401, 'UNAUTHORIZED', 'No token to refresh');
    }

    try {
      final json = await _send(
        'POST',
        '/auth/refresh',
        token: current.token,
      );
      final session = _session(json);
      await _tokens.write(session);
      return session;
    } catch (_) {
      await _tokens.clear();
      rethrow;
    }
  }

  @override
  Future<void> applyCredentials(Map<String, dynamic> credentials) async {
    await _authorized(
      'POST',
      '/auth/credentials',
      body: credentials,
    );
  }

  @override
  Future<void> applySettings(Map<String, dynamic> settings) async {
    await _authorized('PATCH', '/settings', body: settings);
  }

  @override
  Future<PushResult> push({
    required String deviceId,
    required List<Map<String, dynamic>> changes,
  }) async {
    final json = await _authorized(
      'POST',
      '/sync/push',
      body: {'deviceId': deviceId, 'changes': changes},
    );
    return PushResult.fromJson(json);
  }

  @override
  Future<PullResult> pull({
    required String deviceId,
    String? since,
  }) async {
    final json = await _authorized(
      'GET',
      '/sync/pull',
      query: {'deviceId': deviceId, 'since': ?since},
    );
    return PullResult.fromJson(json);
  }

  AuthToken _session(Map<String, dynamic> json) {
    final token = json['token'] as String?;
    final expiresAt = DateTime.tryParse(json['expiresAt'] as String? ?? '');
    if (token == null || token.isEmpty || expiresAt == null) {
      throw ApiException(
        500,
        'INVALID_RESPONSE',
        'Server did not return a valid token',
      );
    }
    return AuthToken(token: token, expiresAt: expiresAt.toUtc());
  }

  Future<Map<String, dynamic>> _authorized(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    final stored = await _tokens.read();
    if (stored == null) {
      throw ApiException(401, 'UNAUTHORIZED', 'Please unlock with your PIN');
    }

    var token = stored;
    if (token.expiresSoon) {
      try {
        token = await refresh();
      } on ApiException catch (error) {
        if (token.isExpired || error.isAuthError) {
          await _tokens.clear();
          rethrow;
        }
      }
    }

    try {
      return await _send(
        method,
        path,
        body: body,
        query: query,
        token: token.token,
      );
    } on ApiException catch (error) {
      if (!error.isAuthError) rethrow;

      // A token revoked on another install can still be refreshed once; if
      // that fails the user has to unlock with the PIN again.
      try {
        final refreshed = await refresh();
        return await _send(
          method,
          path,
          body: body,
          query: query,
          token: refreshed.token,
        );
      } catch (_) {
        await _tokens.clear();
        rethrow;
      }
    }
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    String? token,
  }) async {
    final request = http.Request(method, _uri(path, query));
    request.headers['Accept'] = 'application/json';
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    late http.Response response;
    try {
      final streamed = await _client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } on TimeoutException {
      throw ApiException(0, 'NETWORK_ERROR', 'The server took too long');
    } catch (error) {
      throw ApiException(0, 'NETWORK_ERROR', 'Cannot reach the server: $error');
    }

    final decoded = _decode(response);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final error = decoded['error'];
    if (error is Map<String, dynamic>) {
      throw ApiException(
        response.statusCode,
        error['code'] as String? ?? 'HTTP_${response.statusCode}',
        error['message'] as String? ?? 'Request failed',
        details: error['details'],
      );
    }

    throw ApiException(
      response.statusCode,
      'HTTP_${response.statusCode}',
      'Request failed',
    );
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.body.isEmpty) return const {};
    try {
      final value = jsonDecode(response.body);
      return value is Map<String, dynamic> ? value : const {};
    } on FormatException {
      return const {};
    }
  }

  void close() => _client.close();
}
