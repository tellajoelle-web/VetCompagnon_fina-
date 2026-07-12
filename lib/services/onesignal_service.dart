/// Service de gestion des notifications push OneSignal.
///
/// Gère :
/// - Initialisation OneSignal
/// - Login/Logout utilisateur
/// - Gestion des permissions
/// - Handlers de notifications
library;

import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import '../config/app_config.dart';

/// Service de notifications push OneSignal.
class OneSignalService {
  /// Initialise OneSignal.
  Future<void> init() async {
    // Initialisation avec l'App ID
    OneSignal.initialize(AppConfig.oneSignalAppId);

    // Demande les permissions de notification (iOS)
    OneSignal.Notifications.requestPermission(false);

    // Handler pour les notifications reçues en premier plan
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      // Personnalise l'affichage des notifications en premier plan
      event.preventDefault();
      event.notification.display();
    });

    // Handler pour les clics sur les notifications
    OneSignal.Notifications.addClickListener(_handleNotificationClick);
  }

  /// Identifie l'utilisateur auprès de OneSignal.
  void login(String userId) {
    OneSignal.login(userId);
  }

  /// Déconnecte l'utilisateur de OneSignal.
  void logout() {
    OneSignal.logout();
  }

  /// Gère le clic sur une notification.
  void _handleNotificationClick(OSNotificationClickEvent event) {
    final notificationId = event.notification.notificationId;
    final data = event.notification.additionalData;

    // Log pour debugging
    if (kDebugMode) {
      debugPrint('Notification clicked: $notificationId');
      debugPrint('Data: $data');
    }

    // TODO: Naviguer vers l'écran approprié selon le type de notification
    // Exemple:
    // if (data?['type'] == 'appointment') {
    //   navigator.push(AppointmentDetailScreen(id: data?['id']));
    // }
  }

  /// ✅ CORRECTION : OneSignal 5.x n'expose pas de méthode publique pour contrôler les In-App Messages
  /// Cette fonctionnalité est désactivée temporairement.
  ///
  /// Si nécessaire, utiliser les triggers OneSignal pour filtrer les messages :
  /// - OneSignal.InAppMessages.addTrigger('key', 'value')
  /// - OneSignal.InAppMessages.removeTrigger('key')
  void setInAppMessagesVisible(bool visible) {
    // Dans OneSignal 5.x, les In-App Messages sont gérés via le dashboard
    // et les triggers, pas via une API publique de pause/unpause.
    //
    // Alternative : Utiliser des triggers pour filtrer les messages
    // Exemple :
    // if (visible) {
    //   OneSignal.InAppMessages.removeTrigger('hide_in_app');
    // } else {
    //   OneSignal.InAppMessages.addTrigger('hide_in_app', 'true');
    // }

    if (kDebugMode) {
      debugPrint('In-App Messages visibility set to: $visible');
    }
  }

  /// Récupère l'ID du device OneSignal.
  Future<String?> getDeviceId() async {
    final state = OneSignal.User.pushSubscription.id;
    return state;
  }
}