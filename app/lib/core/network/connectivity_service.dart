import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Thin wrapper so sync logic can be tested without platform channels.
abstract class ConnectivityService {
  Future<bool> isOnline();
  Stream<bool> get onlineChanges;
}

class PlatformConnectivityService implements ConnectivityService {
  PlatformConnectivityService([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> isOnline() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return _online(results);
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<bool> get onlineChanges => _connectivity.onConnectivityChanged
      .map(_online)
      .distinct();

  bool _online(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}

/// Test helper; production always uses the platform service.
class FixedConnectivityService implements ConnectivityService {
  FixedConnectivityService([this._online = true]);

  bool _online;
  final _controller = StreamController<bool>.broadcast();

  set online(bool value) {
    if (_online == value) return;
    _online = value;
    _controller.add(value);
  }

  @override
  Future<bool> isOnline() async => _online;

  @override
  Stream<bool> get onlineChanges => _controller.stream;
}
