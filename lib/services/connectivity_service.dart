import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Tracks whether the device currently has a network path available.
///
/// This is purely a UX signal (for the offline banner) -- it is NOT what
/// makes the app work offline. Firestore's own local cache + write queue
/// (enabled in main.dart) is what actually lets reads/writes succeed while
/// offline and sync automatically once connectivity returns.
class ConnectivityService extends ChangeNotifier {
  bool _isOnline = true;
  bool get isOnline => _isOnline;

  StreamSubscription<List<ConnectivityResult>>? _sub;

  Future<void> start() async {
    final initial = await Connectivity().checkConnectivity();
    _isOnline = _resultIndicatesOnline(initial);
    notifyListeners();

    _sub = Connectivity().onConnectivityChanged.listen((results) {
      final online = _resultIndicatesOnline(results);
      if (online != _isOnline) {
        _isOnline = online;
        notifyListeners();
      }
    });
  }

  bool _resultIndicatesOnline(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
