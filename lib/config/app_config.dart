class AppConfig {
  // --- Backend ---
  static const String baseUrl =
      'https://vetcompagnonapi-06zm-production.up.railway.app';
  static const String apiPrefix = '/api/v1';

  // --- OneSignal ---
  static const String onesignalAppId =
      '53ee147b-f499-488b-ab62-d3b799ac40dd';

  // --- R2 / CDN (préfixe pour les chemins relatifs) ---
  static const String r2BaseUrl = 'https://cdn.vetcompagnon.com';

  // --- Délais ---
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // --- Token ---
  static const Duration tokenRefreshThreshold = Duration(minutes: 2);
  static const Duration pinSessionDuration = Duration(minutes: 30);

  // --- Pagination défaut ---
  static const int defaultPerPage = 20;

  // --- App ---
  static const String appName = 'VetCompagnon';
}
