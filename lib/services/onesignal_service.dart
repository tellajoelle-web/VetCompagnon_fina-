import 'package:onesignal_flutter/onesignal_flutter.dart';

import 'package:vetcompagnon/config/app_config.dart';

/// Wrapper autour du SDK OneSignal Flutter.
///
/// Chaque appel est enveloppé dans un try/catch car OneSignal peut lever
/// des exceptions sur les plateformes non supportées (web, desktop).
class OneSignalService {
  /// Initialise OneSignal avec l'app ID configuré et demande la permission
  /// de notification.
  void init() {
    try {
      OneSignal.initialize(AppConfig.onesignalAppId);
    } catch (_) {
      // OneSignal non disponible sur cette plateforme.
    }

    try {
      OneSignal.Notifications.requestPermission(true);
    } catch (_) {
      // Permission non disponible sur cette plateforme.
    }
  }

  /// Connecte l'utilisateur à OneSignal via son ID externe.
  Future<void> loginWithUser(String userId) async {
    try {
      await OneSignal.login(userId);
    } catch (_) {
      // Ignore silencieusement.
    }
  }

  /// Déconnecte l'utilisateur actuel de OneSignal.
  Future<void> logout() async {
    try {
      await OneSignal.logout();
    } catch (_) {
      // Ignore silencieusement.
    }
  }

  /// Demande la permission de notification.
  Future<void> requestPermission() async {
    try {
      await OneSignal.Notifications.requestPermission(true);
    } catch (_) {
      // Ignore silencieusement.
    }
  }
}
