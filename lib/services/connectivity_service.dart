import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Tracks whether the device has a network connection (Wi-Fi / mobile /
/// ethernet). Drives the "Offline Mode" banner and the chat's offline state.
///
/// Note: being connected to a network does not guarantee internet access;
/// the chat still handles request failures on its own.
class ConnectivityService extends ChangeNotifier {
  /// Online/offline events; injectable for tests (default: connectivity_plus).
  final Stream<bool>? changes;

  /// Initial check; injectable for tests (default: connectivity_plus).
  final Future<bool> Function()? check;

  StreamSubscription<bool>? _sub;

  ConnectivityService({this.changes, this.check});

  bool _isOnline = true;
  bool get isOnline => _isOnline;
  bool get isOffline => !_isOnline;

  static bool _online(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  Future<void> init() async {
    try {
      final Stream<bool> source =
          changes ?? Connectivity().onConnectivityChanged.map(_online);
      _sub = source.listen(_set, onError: (_) {});
      final initial =
          check ??
          () async => _online(await Connectivity().checkConnectivity());
      _set(await initial());
    } catch (_) {
      // Plugin unavailable (tests / unsupported platform): assume online.
      _set(true);
    }
  }

  void _set(bool online) {
    if (online == _isOnline) return;
    _isOnline = online;
    notifyListeners();
  }

  /// For tests and manual overrides.
  @visibleForTesting
  void debugSetOnline(bool online) => _set(online);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
