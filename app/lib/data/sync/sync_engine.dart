import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/booking_status.dart';
import '../../domain/models/expense_category.dart';
import '../../domain/models/online_booking.dart';
import '../local/app_database.dart';
import '../local/online_booking_mapper.dart';
import '../remote/api_client.dart';
import '../repositories/auth_repository.dart';
import '../services/online_booking_alert_service.dart';
import '../../core/security/token_store.dart';

enum SyncOutcomePhase { synced, offline, authRequired, error, restricted }

class SyncOutcome {
  const SyncOutcome({
    required this.phase,
    required this.pendingCount,
    this.lastSyncedAt,
    this.message,
  });

  final SyncOutcomePhase phase;
  final int pendingCount;
  final DateTime? lastSyncedAt;
  final String? message;
}

class SyncLocalState {
  const SyncLocalState({
    required this.deviceId,
    this.lastSyncedAt,
    this.lastError,
  });

  final String deviceId;
  final DateTime? lastSyncedAt;
  final String? lastError;
}

/// Replays the local outbox and applies server changes.
///
/// The engine is intentionally UI-free: a Riverpod controller handles the
/// debounce/connectivity triggers and exposes the status to widgets.
class SyncEngine {
  SyncEngine(
    this._db,
    this._api,
    this._auth,
    this._tokens, {
    Uuid? uuid,
    DateTime Function()? clock,
    this.alerts,
  }) : _uuid = uuid ?? const Uuid(),
       _clock = clock ?? DateTime.now;

  static const String _stateId = 'sync-state';
  static const int _batchSize = 100;
  static const int _maxPullPages = 50;

  final AppDatabase _db;
  final SyncApi _api;
  final AuthRepository _auth;
  final TokenStore _tokens;
  final Uuid _uuid;
  final DateTime Function() _clock;
  final OnlineBookingAlertService? alerts;

  Future<SyncLocalState> localState() async {
    final row = await _ensureState();
    return SyncLocalState(
      deviceId: row.deviceId,
      lastSyncedAt: row.lastSyncedAt,
      lastError: row.lastError,
    );
  }

  Stream<int> watchPendingCount() {
    return _db.select(_db.syncOutbox).watch().map((rows) => rows.length);
  }

  Future<int> pendingCount() async {
    final count = _db.syncOutbox.id.count();
    final query = _db.selectOnly(_db.syncOutbox)..addColumns([count]);
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  /// Refreshes the subscription profile, pushes the outbox, then pulls
  /// server changes. Expired or suspended accounts stay read-only.
  Future<SyncOutcome> syncNow() async {
    final state = await _ensureState();
    final token = await _tokens.read();
    if (token == null) {
      return SyncOutcome(
        phase: SyncOutcomePhase.authRequired,
        pendingCount: await pendingCount(),
        lastSyncedAt: state.lastSyncedAt,
      );
    }

    await _updateState(lastAttemptAt: _clock().toUtc(), clearError: true);

    try {
      // The server is the source of truth for subscription access. A missing
      // or revoked profile falls through to authRequired via ApiException.
      final profile = await _api.fetchProfile();
      await _auth.saveAccountProfile(profile);

      if (!profile.isActive) {
        await _updateState(
          lastSyncedAt: state.lastSyncedAt,
          lastAttemptAt: _clock().toUtc(),
          clearError: true,
        );
        return SyncOutcome(
          phase: SyncOutcomePhase.restricted,
          pendingCount: await pendingCount(),
          lastSyncedAt: state.lastSyncedAt,
          message: profile.access.value,
        );
      }

      final hasPendingSettings = await _hasPendingSettings();
      if (!hasPendingSettings) {
        final remoteSettings = await _api.fetchSettings();
        await _auth.applyServerSettings(remoteSettings);
      }
      await _pushSettings();
      final itemErrors = await _pushPending(state.deviceId);
      final newest = await _pull(state.deviceId, state.lastSyncedAt);

      await _updateState(
        lastSyncedAt: newest,
        lastAttemptAt: _clock().toUtc(),
        error: itemErrors.isEmpty ? null : itemErrors.first,
        clearError: itemErrors.isEmpty,
      );

      return SyncOutcome(
        phase: itemErrors.isEmpty
            ? SyncOutcomePhase.synced
            : SyncOutcomePhase.error,
        pendingCount: await pendingCount(),
        lastSyncedAt: newest ?? state.lastSyncedAt,
        message: itemErrors.isEmpty ? null : itemErrors.first,
      );
    } on ApiException catch (error) {
      final restricted =
          error.code == 'SUBSCRIPTION_EXPIRED' ||
          error.code == 'ACCOUNT_SUSPENDED';
      final phase = restricted
          ? SyncOutcomePhase.restricted
          : error.isNetworkError
          ? SyncOutcomePhase.offline
          : error.isAuthError
          ? SyncOutcomePhase.authRequired
          : SyncOutcomePhase.error;

      await _updateState(
        lastAttemptAt: _clock().toUtc(),
        error: error.message,
      );

      return SyncOutcome(
        phase: phase,
        pendingCount: await pendingCount(),
        lastSyncedAt: state.lastSyncedAt,
        message: error.message,
      );
    } catch (error) {
      await _updateState(
        lastAttemptAt: _clock().toUtc(),
        error: error.toString(),
      );
      return SyncOutcome(
        phase: SyncOutcomePhase.error,
        pendingCount: await pendingCount(),
        lastSyncedAt: state.lastSyncedAt,
        message: error.toString(),
      );
    }
  }

  Future<SyncStateRow> _ensureState() async {
    final existing = await _stateRow();
    if (existing != null) return existing;

    final now = _clock().toUtc();
    await _db
        .into(_db.syncStates)
        .insert(
          SyncStatesCompanion.insert(
            deviceId: _uuid.v4(),
            lastAttemptAt: Value(now),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return (await _stateRow())!;
  }

  Future<SyncStateRow?> _stateRow() {
    final query = _db.select(_db.syncStates)
      ..where((table) => table.id.equals(_stateId));
    return query.getSingleOrNull();
  }

  Future<void> _updateState({
    DateTime? lastSyncedAt,
    DateTime? lastAttemptAt,
    String? error,
    bool clearError = false,
  }) {
    final query = _db.update(_db.syncStates)
      ..where((table) => table.id.equals(_stateId));

    return query.write(
      SyncStatesCompanion(
        lastSyncedAt: lastSyncedAt == null
            ? const Value.absent()
            : Value(lastSyncedAt),
        lastAttemptAt: lastAttemptAt == null
            ? const Value.absent()
            : Value(lastAttemptAt),
        lastError: clearError
            ? const Value(null)
            : error == null
            ? const Value.absent()
            : Value(error),
      ),
    );
  }

  Future<bool> _hasPendingSettings() async {
    final count = _db.syncOutbox.id.count();
    final query = _db.selectOnly(_db.syncOutbox)
      ..addColumns([count])
      ..where(_db.syncOutbox.entity.equals('settings'));
    final row = await query.getSingle();
    return (row.read(count) ?? 0) > 0;
  }

  Future<void> _pushSettings() async {
    final rows =
        await (_db.select(_db.syncOutbox)
              ..where((table) => table.entity.equals('settings'))
              ..orderBy([(table) => OrderingTerm.asc(table.id)]))
            .get();
    if (rows.isEmpty) return;

    // Merge queued setting edits in order so an older owner-phone edit is not
    // lost when newer online booking/MMQR settings were saved afterwards.
    final merged = <String, dynamic>{};
    for (final row in rows) {
      merged.addAll(_decode(row.payload));
    }
    final latest = rows.last;
    await _api.applySettings(merged);

    final query = _db.delete(_db.syncOutbox)
      ..where(
        (table) =>
            table.entity.equals('settings') &
            table.id.isSmallerOrEqualValue(latest.id),
      );
    await query.go();
  }

  Future<List<String>> _pushPending(String deviceId) async {
    final rows =
        await (_db.select(_db.syncOutbox)
              ..where(
                (table) =>
                    table.entity.equals('credentials').not() &
                    table.entity.equals('settings').not(),
              )
              ..orderBy([(table) => OrderingTerm.asc(table.id)]))
            .get();
    if (rows.isEmpty) return const [];

    final groups = <String, SyncOutboxEntry>{};
    for (final row in rows) {
      groups['${row.entity}:${row.entityId}'] = row;
    }
    final entries = groups.values.toList()
      ..sort((left, right) => left.id.compareTo(right.id));

    final errors = <String>[];
    for (var start = 0; start < entries.length; start += _batchSize) {
      final end = (start + _batchSize).clamp(0, entries.length);
      final batch = entries.sublist(start, end);
      final changes = batch.map(_changeFor).toList();
      final result = await _api.push(deviceId: deviceId, changes: changes);
      final byKey = {
        for (final item in result.results) '${item.collection}:${item.id}': item,
      };

      for (final entry in batch) {
        final collection = _collectionFor(entry.entity);
        final item = byKey['$collection:${entry.entityId}'];

        if (item == null) {
          await _markError(entry, 'MISSING_RESULT');
          errors.add('MISSING_RESULT');
          continue;
        }

        if (item.ok) {
          await _markSynced(entry);
          await _deleteOutbox(entry);
          continue;
        }

        if (item.code == 'CONFLICT' && item.data != null) {
          final updatedAt = DateTime.tryParse(item.serverUpdatedAt ?? '') ??
              DateTime.now().toUtc();
          await _applyRemote(collection, entry.entityId, item.data!, updatedAt,
              force: true);
          await _deleteOutbox(entry);
          continue;
        }

        final code = item.code ?? 'SYNC_ERROR';
        await _markError(entry, code);
        errors.add(code);
      }
    }

    return errors;
  }

  Map<String, dynamic> _changeFor(SyncOutboxEntry entry) {
    final data = _decode(entry.payload);
    final updatedAt = data['updatedAt'] as String? ??
        entry.createdAt.toUtc().toIso8601String();
    data.remove('_id');
    data.remove('updatedAt');
    // The server derives endTime from startTime + durationMinutes.
    if (entry.entity == 'booking') data.remove('endTime');

    return {
      'collection': _collectionFor(entry.entity),
      'op': entry.op,
      'id': entry.entityId,
      'data': data,
      'updatedAt': updatedAt,
    };
  }

  String _collectionFor(String entity) {
    return switch (entity) {
      'booking' => 'bookings',
      'expense_category' => 'expenseCategories',
      _ => 'expenses',
    };
  }

  Future<DateTime?> _pull(String deviceId, DateTime? initialSince) async {
    var since = initialSince;
    DateTime? newest;

    for (var page = 0; page < _maxPullPages; page++) {
      final result = await _api.pull(
        deviceId: deviceId,
        since: since?.toUtc().toIso8601String(),
      );

      for (final change in result.changes) {
        await _applyRemote(
          change.collection,
          change.id,
          change.data,
          change.updatedAt,
        );
        if (newest == null || change.updatedAt.isAfter(newest)) {
          newest = change.updatedAt;
        }
      }

      if (!result.hasMore) break;

      final next = DateTime.tryParse(result.nextSince ?? '');
      if (next == null || (since != null && !next.isAfter(since))) break;
      since = next;
    }

    return newest;
  }

  Future<void> _applyRemote(
    String collection,
    String id,
    Map<String, dynamic> data,
    DateTime updatedAt, {
    bool force = false,
  }) async {
    if (collection == 'bookings') {
      final existing = await (_db.select(_db.bookings)
            ..where((table) => table.id.equals(id)))
          .getSingleOrNull();
      if (!force && _keepLocalPending(existing?.syncStatus, existing?.updatedAt, updatedAt)) {
        return;
      }

      final status = BookingStatus.fromValue(
        data['status'] as String? ?? BookingStatus.booked.value,
      );
      final createdAt = _date(data['createdAt']) ?? updatedAt;

      await _db
          .into(_db.bookings)
          .insertOnConflictUpdate(
            BookingsCompanion(
              id: Value(id),
              teamName: Value(data['teamName'] as String? ?? ''),
              phone: Value(data['phone'] as String?),
              date: Value(data['date'] as String? ?? ''),
              startTime: Value(data['startTime'] as String? ?? '00:00'),
              durationMinutes: Value(
                (data['durationMinutes'] as num?)?.toInt() ?? 60,
              ),
              endTime: Value(
                data['endTime'] as String? ?? data['startTime'] as String? ?? '00:00',
              ),
              price: Value((data['price'] as num?)?.toInt() ?? 0),
              deposit: Value((data['deposit'] as num?)?.toInt()),
              depositRefunded: Value(data['depositRefunded'] as bool?),
              status: Value(status.value),
              completedAt: Value(_date(data['completedAt'])),
              cancelledAt: Value(_date(data['cancelledAt'])),
              note: Value(data['note'] as String?),
              source: Value(data['source'] as String? ?? 'manual'),
              paymentStatus: Value(data['paymentStatus'] as String? ?? 'unpaid'),
              paidAmount: Value((data['paidAmount'] as num?)?.toInt() ?? 0),
              cancelledBy: Value(data['cancelledBy'] as String?),
              onlineBookingId: Value(data['onlineBookingId'] as String?),
              createdAt: Value(createdAt),
              updatedAt: Value(updatedAt),
              syncStatus: const Value('synced'),
              lastError: const Value(null),
            ),
          );
      return;
    }

    if (collection == 'onlineBookings') {
      final online = OnlineBooking.fromJson({...data, 'id': id});
      if (online.isDeleted) {
        await (_db.delete(_db.onlineBookings)
              ..where((table) => table.id.equals(id)))
            .go();
        await recordAutoDeletedNotice(_db, online);
        return;
      }
      await _db
          .into(_db.onlineBookings)
          .insertOnConflictUpdate(online.toCompanion());
      await alerts?.notifyPendingReview([online]);
      return;
    }

    if (collection == 'expenseCategories') {
      final existing = await (_db.select(_db.expenseCategories)
            ..where((table) => table.id.equals(id)))
          .getSingleOrNull();
      if (!force &&
          _keepLocalPending(
            existing?.syncStatus,
            existing?.updatedAt,
            updatedAt,
          )) {
        return;
      }

      final createdAt = _date(data['createdAt']) ?? updatedAt;
      await _db
          .into(_db.expenseCategories)
          .insertOnConflictUpdate(
            ExpenseCategoriesCompanion(
              id: Value(id),
              name: Value(data['name'] as String? ?? ''),
              deletedAt: Value(_date(data['deletedAt'])),
              createdAt: Value(createdAt),
              updatedAt: Value(updatedAt),
              syncStatus: const Value('synced'),
              lastError: const Value(null),
            ),
          );
      return;
    }

    final existing = await (_db.select(_db.expenses)
          ..where((table) => table.id.equals(id)))
        .getSingleOrNull();
    if (!force && _keepLocalPending(existing?.syncStatus, existing?.updatedAt, updatedAt)) {
      return;
    }

    final createdAt = _date(data['createdAt']) ?? updatedAt;
    await _db
        .into(_db.expenses)
        .insertOnConflictUpdate(
          ExpensesCompanion(
            id: Value(id),
            date: Value(data['date'] as String? ?? ''),
            category: Value(
              ExpenseCategory.fromValue(
                data['category'] as String? ??
                    ExpenseCategory.electricity.value,
              ).value,
            ),
            amount: Value((data['amount'] as num?)?.toInt() ?? 0),
            note: Value(data['note'] as String?),
            deletedAt: Value(_date(data['deletedAt'])),
            createdAt: Value(createdAt),
            updatedAt: Value(updatedAt),
            syncStatus: const Value('synced'),
            lastError: const Value(null),
          ),
        );
  }

  bool _keepLocalPending(
    String? syncStatus,
    DateTime? localUpdatedAt,
    DateTime remoteUpdatedAt,
  ) {
    return syncStatus == 'pending' &&
        localUpdatedAt != null &&
        !remoteUpdatedAt.isAfter(localUpdatedAt);
  }

  DateTime? _date(Object? value) {
    return value is String ? DateTime.tryParse(value)?.toUtc() : null;
  }

  Map<String, dynamic> _decode(String raw) {
    final value = jsonDecode(raw);
    return value is Map<String, dynamic> ? value : const {};
  }

  Future<void> _markSynced(SyncOutboxEntry entry) async {
    switch (entry.entity) {
      case 'booking':
        final query = _db.update(_db.bookings)
          ..where((table) => table.id.equals(entry.entityId));
        await query.write(
          const BookingsCompanion(
            syncStatus: Value('synced'),
            lastError: Value(null),
          ),
        );
      case 'expense_category':
        final query = _db.update(_db.expenseCategories)
          ..where((table) => table.id.equals(entry.entityId));
        await query.write(
          const ExpenseCategoriesCompanion(
            syncStatus: Value('synced'),
            lastError: Value(null),
          ),
        );
      default:
        final query = _db.update(_db.expenses)
          ..where((table) => table.id.equals(entry.entityId));
        await query.write(
          const ExpensesCompanion(
            syncStatus: Value('synced'),
            lastError: Value(null),
          ),
        );
    }
  }

  Future<void> _markError(SyncOutboxEntry entry, String code) async {
    final outbox = _db.update(_db.syncOutbox)
      ..where((table) => table.id.equals(entry.id));
    await outbox.write(
      SyncOutboxCompanion(lastError: Value(code)),
    );

    switch (entry.entity) {
      case 'booking':
        final query = _db.update(_db.bookings)
          ..where((table) => table.id.equals(entry.entityId));
        await query.write(
          BookingsCompanion(
            syncStatus: const Value('error'),
            lastError: Value(code),
          ),
        );
      case 'expense_category':
        final query = _db.update(_db.expenseCategories)
          ..where((table) => table.id.equals(entry.entityId));
        await query.write(
          ExpenseCategoriesCompanion(
            syncStatus: const Value('error'),
            lastError: Value(code),
          ),
        );
      default:
        final query = _db.update(_db.expenses)
          ..where((table) => table.id.equals(entry.entityId));
        await query.write(
          ExpensesCompanion(
            syncStatus: const Value('error'),
            lastError: Value(code),
          ),
        );
    }
  }

  Future<void> _deleteOutbox(SyncOutboxEntry entry) {
    final query = _db.delete(_db.syncOutbox)
      ..where(
        (table) =>
            table.entity.equals(entry.entity) &
            table.entityId.equals(entry.entityId) &
            table.id.isSmallerOrEqualValue(entry.id),
      );
    return query.go();
  }
}
