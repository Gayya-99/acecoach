import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Watches the phone's network connection (Wi-Fi, mobile data, none).
///
/// Firestore already works offline on its own; this controller only tells
/// the UI, so the player can see when changes are saved on the phone only
/// and when they are being sent to the server.
class ConnectivityController extends ChangeNotifier {
  ConnectivityController({Connectivity? connectivity}) : _connectivity = connectivity ?? Connectivity() {
    _start();
  }

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _sub;
  Timer? _timer;
  bool _disposed = false;

  bool _online = true;
  DateTime? _reconnectedAt;

  /// False when the phone has no network at all.
  bool get isOnline => _online;

  /// True for a few seconds after the connection comes back
  /// (to show "Back online").
  bool get justReconnected =>
      _reconnectedAt != null && DateTime.now().difference(_reconnectedAt!) < const Duration(seconds: 4);

  /// True for a while after the connection comes back, while queued
  /// changes may still be uploading.
  bool get recentlyReconnected =>
      _reconnectedAt != null && DateTime.now().difference(_reconnectedAt!) < const Duration(minutes: 2);

  Future<void> _start() async {
    try {
      _apply(await _connectivity.checkConnectivity(), initial: true);
    } catch (_) {
      // If the check fails, assume online; Firestore still handles offline.
    }
    _sub = _connectivity.onConnectivityChanged.listen(_apply, onError: (_) {});
  }

  void _apply(List<ConnectivityResult> results, {bool initial = false}) {
    final online = results.any((r) => r != ConnectivityResult.none);
    if (online == _online || _disposed) return;
    _online = online;
    _timer?.cancel();
    if (online && !initial) {
      _reconnectedAt = DateTime.now();
      // Refresh the banner when the "Back online" message should disappear.
      _timer = Timer(const Duration(seconds: 4), () {
        if (!_disposed) notifyListeners();
      });
    } else {
      _reconnectedAt = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _sub?.cancel();
    super.dispose();
  }
}
