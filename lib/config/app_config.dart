/// Configuration globale de l'application VetCompagnon.
///
/// Contient toutes les constantes de configuration : URLs API,
/// timeouts, clés OneSignal, etc.
class AppConfig {
  AppConfig._();

  // =========================================================================
  // API
  // =========================================================================

  /// URL de base de l'API (production).
  static const String apiBaseUrl =
      'https://vetcompagnonapi-production.up.railway.app/api/v1';

  /// Préfixe de version de l'API.
  static const String apiVersion = 'v1';

  /// Délai d'attente par défaut pour les requêtes HTTP (en secondes).
  static const int httpTimeoutSeconds = 30;

  /// Délai d'attente pour les uploads de fichiers (en secondes).
  static const int uploadTimeoutSeconds = 60;

  /// Durée de vie du cache local par défaut (en minutes).
  static const int cacheDurationMinutes = 5;

  // =========================================================================
  // Authentification
  // =========================================================================

  /// Durée de vie du token d'accès (en secondes).
  static const int accessTokenLifetimeSeconds = 900; // 15 minutes

  /// Durée de vie du token de session PIN (en secondes).
  static const int pinSessionLifetimeSeconds = 1800; // 30 minutes

  // =========================================================================
  // OneSignal
  // =========================================================================

  /// App ID OneSignal pour les notifications push.
  static const String oneSignalAppId = '53ee147b-f499-488b-ab62-d3b799ac40dd';

  // =========================================================================
  // Stockage
  // =========================================================================

  /// Clés utilisées dans le stockage sécurisé.
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyPinSessionToken = 'pin_session_token';
  static const String keyUserId = 'user_id';
  static const String keyUserRole = 'user_role';
  static const String keyUserEmail = 'user_email';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyIsEmailVerified = 'is_email_verified';
  static const String keyIsSetupCompleted = 'is_setup_completed';
  static const String keyIsPinSet = 'is_pin_set';
  static const String keyClinicId = 'clinic_id';
  static const String keySupplierId = 'supplier_id';
  static const String keyThemeMode = 'theme_mode';
  static const String keyLocale = 'locale';

  // =========================================================================
  // Pagination
  // =========================================================================

  /// Nombre d'éléments par page par défaut.
  static const int defaultPageSize = 15;

  /// Nombre d'éléments par page pour les campagnes (CLIENT).
  static const int campaignPageSizeClient = 20;

  /// Nombre d'éléments par page pour les campagnes (VET/SUPPLIER).
  static const int campaignPageSizePro = 50;

  /// Nombre d'éléments par page pour la comptabilité.
  static const int accountingPageSize = 20;

  // =========================================================================
  // Upload
  // =========================================================================

  /// Taille maximale d'une photo d'animal (en bytes).
  static const int maxAnimalPhotoSize = 5 * 1024 * 1024; // 5 MB

  /// Taille maximale d'une photo de profil (en bytes).
  static const int maxProfilePhotoSize = 2 * 1024 * 1024; // 2 MB

  /// Taille maximale d'un document (PDF/DOCX) (en bytes).
  static const int maxDocumentSize = 2 * 1024 * 1024; // 2 MB

  /// Taille maximale d'une image de document (en bytes).
  static const int maxDocumentImageSize = 512 * 1024; // 512 KB

  /// Formats d'image autorisés.
  static const List<String> allowedImageFormats = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
  ];

  /// Formats de document autorisés.
  static const List<String> allowedDocumentFormats = [
    'pdf',
    'docx',
    'jpg',
    'jpeg',
    'png',
  ];
}