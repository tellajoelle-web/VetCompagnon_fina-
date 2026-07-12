/// Service de stockage local pour les préférences utilisateur et cache simple.
///
/// Utilise `shared_preferences` pour un stockage clé-valeur non sécurisé
/// mais rapide (thème, locale, flags, etc.).
library;

import 'package:shared_preferences/shared_preferences.dart';

import '../../config/app_config.dart';

/// Service de stockage local pour les préférences et données non sensibles.
class StorageService {
  SharedPreferences? _prefs;

  /// Initialise le service (à appeler au démarrage de l'app).
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get _preferences {
    if (_prefs == null) {
      throw StateError(
        'StorageService non initialisé. Appelez init() au démarrage.',
      );
    }
    return _prefs!;
  }

  // =========================================================================
  // 🔑 État de connexion
  // =========================================================================

  /// Sauvegarde l'état de connexion.
  Future<void> setLoggedIn(bool value) async {
    await _preferences.setBool(AppConfig.keyIsLoggedIn, value);
  }

  /// Vérifie si l'utilisateur est connecté.
  bool isLoggedIn() {
    return _preferences.getBool(AppConfig.keyIsLoggedIn) ?? false;
  }

  /// Sauvegarde l'état de vérification email.
  Future<void> setEmailVerified(bool value) async {
    await _preferences.setBool(AppConfig.keyIsEmailVerified, value);
  }

  /// Vérifie si l'email est vérifié.
  bool isEmailVerified() {
    return _preferences.getBool(AppConfig.keyIsEmailVerified) ?? false;
  }

  /// Sauvegarde l'état de complétion du setup.
  Future<void> setSetupCompleted(bool value) async {
    await _preferences.setBool(AppConfig.keyIsSetupCompleted, value);
  }

  /// Vérifie si le setup est complété.
  bool isSetupCompleted() {
    return _preferences.getBool(AppConfig.keyIsSetupCompleted) ?? false;
  }

  /// Sauvegarde l'état du PIN.
  Future<void> setPinSet(bool value) async {
    await _preferences.setBool(AppConfig.keyIsPinSet, value);
  }

  /// Vérifie si le PIN est configuré.
  bool isPinSet() {
    return _preferences.getBool(AppConfig.keyIsPinSet) ?? false;
  }

  // =========================================================================
  // 👤 Informations utilisateur
  // =========================================================================

  /// Sauvegarde l'ID utilisateur.
  Future<void> setUserId(String id) async {
    await _preferences.setString(AppConfig.keyUserId, id);
  }

  /// Récupère l'ID utilisateur.
  String? getUserId() {
    return _preferences.getString(AppConfig.keyUserId);
  }

  /// Sauvegarde le rôle utilisateur.
  Future<void> setUserRole(String role) async {
    await _preferences.setString(AppConfig.keyUserRole, role);
  }

  /// Récupère le rôle utilisateur.
  String? getUserRole() {
    return _preferences.getString(AppConfig.keyUserRole);
  }

  /// Sauvegarde l'email utilisateur.
  Future<void> setUserEmail(String email) async {
    await _preferences.setString(AppConfig.keyUserEmail, email);
  }

  /// Récupère l'email utilisateur.
  String? getUserEmail() {
    return _preferences.getString(AppConfig.keyUserEmail);
  }

  /// Sauvegarde l'ID de la clinique.
  Future<void> setClinicId(String id) async {
    await _preferences.setString(AppConfig.keyClinicId, id);
  }

  /// Récupère l'ID de la clinique.
  String? getClinicId() {
    return _preferences.getString(AppConfig.keyClinicId);
  }

  /// Sauvegarde l'ID du fournisseur.
  Future<void> setSupplierId(String id) async {
    await _preferences.setString(AppConfig.keySupplierId, id);
  }

  /// Récupère l'ID du fournisseur.
  String? getSupplierId() {
    return _preferences.getString(AppConfig.keySupplierId);
  }

  // =========================================================================
  // 🎨 Préférences UI
  // =========================================================================

  /// Sauvegarde le mode thème.
  Future<void> setThemeMode(String mode) async {
    await _preferences.setString(AppConfig.keyThemeMode, mode);
  }

  /// Récupère le mode thème.
  String? getThemeMode() {
    return _preferences.getString(AppConfig.keyThemeMode);
  }

  /// Sauvegarde la locale.
  Future<void> setLocale(String locale) async {
    await _preferences.setString(AppConfig.keyLocale, locale);
  }

  /// Récupère la locale.
  String? getLocale() {
    return _preferences.getString(AppConfig.keyLocale);
  }

  // =========================================================================
  // 🗑️ Nettoyage
  // =========================================================================

  /// Supprime toutes les préférences (déconnexion complète).
  Future<void> clearAll() async {
    await _preferences.clear();
  }
}