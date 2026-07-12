/// Helper pour la détection de la connectivité réseau.
///
/// Utilise `connectivity_plus` pour surveiller l'état de la connexion
/// et notifier l'application des changements.
library;

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Helper pour la gestion de la connectivité réseau.
class ConnectivityHelper {
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  final StreamController<bool> _connectionStatusController =
  StreamController<bool>.broadcast();

  ConnectivityHelper({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  /// Stream de l'état de connexion (true = connecté, false = déconnecté).
  Stream<bool> get connectionStatus => _connectionStatusController.stream;

  /// Initialise la surveillance de la connectivité.
  Future<void> init() async {
    // Vérifie l'état initial
    final results = await _connectivity.checkConnectivity();
    _connectionStatusController.add(_isConnected(results));

    // Surveille les changements
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      _connectionStatusController.add(_isConnected(results));
    });
  }

  /// Vérifie si l'appareil est connecté à Internet.
  Future<bool> isConnected() async {
    final results = await _connectivity.checkConnectivity();
    return _isConnected(results);
  }

  /// Détermine si au moins une connexion est active.
  bool _isConnected(List<ConnectivityResult> results) {
    return results.any((result) =>
    result != ConnectivityResult.none
    );
  }

  /// Libère les ressources.
  void dispose() {
    _subscription?.cancel();
    _connectionStatusController.close();
  }
}