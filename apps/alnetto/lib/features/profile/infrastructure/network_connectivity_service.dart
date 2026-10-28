import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Service contract abstracting device network connectivity.
abstract interface class NetworkConnectivityService {
  /// Stream emitting connectivity status changes (`true` if connected, `false` if offline).
  Stream<bool> watchIsConnected();

  /// Checks the current immediate network connectivity status.
  Future<bool> isConnected();
}

/// Production implementation of [NetworkConnectivityService] backed by `connectivity_plus`.
class ConnectivityPlusNetworkService implements NetworkConnectivityService {
  /// Creates a [ConnectivityPlusNetworkService].
  ConnectivityPlusNetworkService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Stream<bool> watchIsConnected() {
    return _connectivity.onConnectivityChanged.map(_isOnline).distinct();
  }

  @override
  Future<bool> isConnected() async {
    final results = await _connectivity.checkConnectivity();
    return _isOnline(results);
  }

  static bool _isOnline(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }
}

/// Fake implementation of [NetworkConnectivityService] for deterministic testing and previews.
class FakeNetworkConnectivityService implements NetworkConnectivityService {
  /// Creates a [FakeNetworkConnectivityService].
  FakeNetworkConnectivityService({bool initialIsConnected = true})
    : _isConnected = initialIsConnected,
      _controller = StreamController<bool>.broadcast();

  bool _isConnected;
  final StreamController<bool> _controller;

  @override
  Stream<bool> watchIsConnected() => _controller.stream;

  @override
  Future<bool> isConnected() async => _isConnected;

  /// Updates the connectivity state and notifies stream listeners.
  void setConnected({required bool isConnected}) {
    if (_isConnected != isConnected) {
      _isConnected = isConnected;
      _controller.add(_isConnected);
    }
  }

  /// Closes the underlying stream controller.
  Future<void> dispose() => _controller.close();
}
