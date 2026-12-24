import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/connectivity_service.dart';
import '../../data/sync/sync_engine.dart';
import '../../providers.dart';

enum SyncStatus {
  idle,
  syncing,
  synced,
  pending,
  offline,
  authRequired,
  error,
  restricted,
}

class SyncUiState {
  const SyncUiState({
    this.status = SyncStatus.idle,
    this.pendingCount = 0,
    this.lastSyncedAt,
    this.message,
    this.online = true,
  });

  final SyncStatus status;
  final int pendingCount;
  final DateTime? lastSyncedAt;
  final String? message;
  final bool online;

  bool get isSyncing => status == SyncStatus.syncing;

  SyncUiState copyWith({
    SyncStatus? status,
    int? pendingCount,
    Object? lastSyncedAt = _unset,
    Object? message = _unset,
    bool? online,
  }) {
    return SyncUiState(
      status: status ?? this.status,
      pendingCount: pendingCount ?? this.pendingCount,
      lastSyncedAt: identical(lastSyncedAt, _unset)
          ? this.lastSyncedAt
          : lastSyncedAt as DateTime?,
      message: identical(message, _unset) ? this.message : message as String?,
      online: online ?? this.online,
    );
  }
}

const Object _unset = Object();

class SyncController extends Notifier<SyncUiState> {
  Timer? _debounce;
  Timer? _periodic;
  StreamSubscription<bool>? _connectivitySubscription;
  StreamSubscription<int>? _outboxSubscription;
  bool _started = false;

  SyncEngine get _engine => ref.read(syncEngineProvider);

  ConnectivityService get _connectivity =>
      ref.read(connectivityServiceProvider);

  @override
  SyncUiState build() {
    ref.onDispose(() {
      _debounce?.cancel();
      _periodic?.cancel();
      _connectivitySubscription?.cancel();
      _outboxSubscription?.cancel();
    });

    return const SyncUiState();
  }

  /// Starts connectivity/outbox listeners. Called once from the app shell so
  /// widget tests that mount single screens do not create background timers.
  void start() {
    unawaited(_start());
  }

  Future<void> _start() async {
    if (_started) return;
    _started = true;

    try {
      final local = await _engine.localState();
      _patch((state) => state.copyWith(lastSyncedAt: local.lastSyncedAt));
    } catch (_) {
      // The database may still be opening; the first sync will retry.
    }

    _connectivitySubscription = _connectivity.onlineChanges.listen((online) {
      _patch((state) {
        if (!online) {
          return state.copyWith(
            online: false,
            status: state.pendingCount > 0
                ? SyncStatus.offline
                : state.status,
          );
        }
        return state.copyWith(online: true);
      });
      if (online) _schedule(immediate: true);
    });

    _outboxSubscription = _engine.watchPendingCount().listen((count) {
      _patch(
        (state) => state.copyWith(
          pendingCount: count,
          status: _statusForPending(state, count),
        ),
      );
      if (count > 0 && state.online && !state.isSyncing) _schedule();
    });

    final online = await _connectivity.isOnline();
    _patch(
      (state) => state.copyWith(
        online: online,
        status: online ? state.status : SyncStatus.offline,
      ),
    );

    // Poll periodically so online booking payment alerts arrive even when
    // the owner is not on the Home screen.
    _periodic?.cancel();
    _periodic = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!ref.mounted) return;
      if (state.online &&
          !state.isSyncing &&
          state.status != SyncStatus.authRequired &&
          state.status != SyncStatus.restricted) {
        unawaited(syncNow());
      }
    });

    if (online) _schedule(immediate: true);
  }

  SyncStatus _statusForPending(SyncUiState state, int count) {
    if (state.isSyncing) return SyncStatus.syncing;
    if (state.status == SyncStatus.restricted) return SyncStatus.restricted;
    if (count == 0) {
      return switch (state.status) {
        SyncStatus.error => SyncStatus.error,
        SyncStatus.authRequired => SyncStatus.authRequired,
        SyncStatus.offline => SyncStatus.offline,
        _ => SyncStatus.synced,
      };
    }
    return state.online ? SyncStatus.pending : SyncStatus.offline;
  }

  /// Called after unlock/setup to kick off a sync.
  Future<void> connect() async {
    if (!ref.mounted) return;

    var online = true;
    try {
      online = await _connectivity.isOnline();
    } catch (_) {
      // Treat unknown connectivity as online; syncNow handles failures.
    }
    if (!ref.mounted) return;

    _patch(
      (state) => state.copyWith(
        online: online,
        status: online ? state.status : SyncStatus.offline,
      ),
    );
    if (!online) return;
    await syncNow();
  }

  /// Clears UI sync state after signing out.
  void reset() {
    _debounce?.cancel();
    _patch(
      (state) => state.copyWith(
        status: SyncStatus.idle,
        pendingCount: 0,
        lastSyncedAt: null,
        message: null,
      ),
    );
  }

  /// Runs immediately (manual retry / pull-to-refresh).
  Future<void> syncNow() async {
    if (!ref.mounted || state.isSyncing) return;

    _debounce?.cancel();
    _patch((state) => state.copyWith(status: SyncStatus.syncing, message: null));

    SyncOutcome outcome;
    try {
      outcome = await _engine.syncNow();
    } catch (error) {
      // The database can already be closed during teardown; never leak an
      // unhandled rejection to the caller.
      _patch(
        (state) => state.copyWith(
          status: SyncStatus.error,
          message: error.toString(),
        ),
      );
      return;
    }

    _patch(
      (state) => state.copyWith(
        status: switch (outcome.phase) {
          SyncOutcomePhase.synced => outcome.pendingCount == 0
              ? SyncStatus.synced
              : SyncStatus.pending,
          SyncOutcomePhase.offline => SyncStatus.offline,
          SyncOutcomePhase.authRequired => SyncStatus.authRequired,
          SyncOutcomePhase.error => SyncStatus.error,
          SyncOutcomePhase.restricted => SyncStatus.restricted,
        },
        pendingCount: outcome.pendingCount,
        lastSyncedAt: outcome.lastSyncedAt,
        message: outcome.message,
      ),
    );
  }

  void _schedule({bool immediate = false}) {
    _debounce?.cancel();
    if (!ref.mounted || !state.online) return;
    _debounce = Timer(
      immediate ? Duration.zero : const Duration(milliseconds: 1500),
      () => unawaited(syncNow()),
    );
  }

  /// Applies a state change only while the provider is still alive. Reading
  /// `state` after disposal throws, so the update is a callback instead.
  void _patch(SyncUiState Function(SyncUiState state) update) {
    if (!ref.mounted) return;
    state = update(state);
  }
}
