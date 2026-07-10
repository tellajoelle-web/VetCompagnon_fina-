import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityHelper {
  ConnectivityHelper() : _connectivity = Connectivity();

  final Connectivity _connectivity;

  /// A stream that emits `true` when the device has any connectivity and
  /// `false` otherwise.
  Stream<bool> get isOnline {
    try {
      return _connectivity.onConnectivityChanged.map((result) {
        return result.any(
          (connectivityResult) =>
              connectivityResult != ConnectivityResult.none,
        );
      });
    } catch (e) {
      // If the stream itself throws, yield a never-ending false stream so
      // the app always treats the device as offline rather than crashing.
      return Stream<bool>.value(false);
    }
  }

  /// Checks the **current** connectivity state once.
  Future<bool> checkConnection() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result.any(
        (connectivityResult) =>
            connectivityResult != ConnectivityResult.none,
      );
    } catch (e) {
      return false;
    }
  }
}
