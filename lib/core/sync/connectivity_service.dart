import 'package:connectivity_plus/connectivity_plus.dart';

/// Tells the app whether the phone is connected to a network.
///
/// "Connected" doesn't always mean the internet works (e.g. Wi-Fi without
/// internet). That's fine: a failed upload just stays in the queue.
class ConnectivityService {
  /// [connectivity] is only passed in tests.
  ConnectivityService([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Future<bool> isOnline() async =>
      _isOnline(await _connectivity.checkConnectivity());

  /// true when the connection comes back, false when it's lost.
  /// Emits only on a change, so Wi-Fi → mobile doesn't start another sync.
  Stream<bool> get onlineChanges =>
      _connectivity.onConnectivityChanged.map(_isOnline).distinct();

  // Online = at least one result that isn't "none".
  static bool _isOnline(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);
}
