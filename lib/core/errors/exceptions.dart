/// Exceptions personnalisées de l'application VetCompagnon.
///
/// Chaque exception transporte les informations nécessaires pour
/// construire un [Failure] cohérent et afficher un message utilisateur
/// approprié.
library;

/// Exception de base pour toutes les erreurs applicatives.
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic data;

  const AppException({
    required this.message,
    this.code,
    this.data,
  });

  @override
  String toString() => '$runtimeType(message: $message, code: $code)';
}

// =============================================================================
// 🔐 Exceptions d'authentification
// =============================================================================

/// Exception levée lors d'une erreur d'authentification.
///
/// Le champ [missing] correspond au champ `missing` retourné par l'API
/// dans les réponses 400 (`email_verification` ou `onboarding_info`).
class AuthException extends AppException {
  final String? missing;
  final int statusCode;

  const AuthException({
    required String message,
    this.missing,
    this.statusCode = 401,
    String? code,
    dynamic data,
  }) : super(message: message, code: code, data: data);
}

/// Exception levée lorsque l'onboarding n'est pas terminé.
class OnboardingRequiredException extends AuthException {
  const OnboardingRequiredException({
    required String message,
    required String missing,
    dynamic data,
  }) : super(
    message: message,
    missing: missing,
    statusCode: 400,
    data: data,
  );
}

/// Exception levée lorsque le token est expiré ou révoqué.
class TokenExpiredException extends AuthException {
  const TokenExpiredException({
    String message = 'Session expirée. Veuillez vous reconnecter.',
  }) : super(message: message, statusCode: 401, code: 'TOKEN_EXPIRED');
}

// =============================================================================
// 🌐 Exceptions réseau
// =============================================================================

/// Exception levée en cas de problème réseau (pas d'internet, timeout).
class NetworkException extends AppException {
  const NetworkException({
    String message = 'Problème de connexion. Vérifiez votre connexion internet.',
    String? code,
  }) : super(message: message, code: code ?? 'NETWORK_ERROR');
}

/// Exception levée en cas de timeout de requête.
class TimeoutException extends AppException {
  const TimeoutException({
    String message = 'Le serveur met trop de temps à répondre.',
  }) : super(message: message, code: 'TIMEOUT');
}

// =============================================================================
// 🖥️ Exceptions serveur
// =============================================================================

/// Exception levée pour les erreurs serveur (5xx).
class ServerException extends AppException {
  final int statusCode;

  const ServerException({
    String message = 'Erreur serveur. Veuillez réessayer plus tard.',
    this.statusCode = 500,
    String? code,
    dynamic data,
  }) : super(message: message, code: code, data: data);
}

/// Exception levée pour une ressource introuvable (404).
class NotFoundException extends AppException {
  const NotFoundException({
    String message = 'Ressource introuvable.',
    String? code,
    dynamic data,
  }) : super(message: message, code: code ?? 'NOT_FOUND', data: data);
}

/// Exception levée pour un accès interdit (403).
class ForbiddenException extends AppException {
  const ForbiddenException({
    String message = 'Vous n\'êtes pas autorisé à effectuer cette action.',
    String? code,
    dynamic data,
  }) : super(message: message, code: code ?? 'FORBIDDEN', data: data);
}

// =============================================================================
// ✏️ Exceptions de validation
// =============================================================================

/// Exception levée pour les erreurs de validation (422).
///
/// Le champ [errors] contient la map des erreurs par champ retournée
/// par l'API (ex: `{ "email": ["Format invalide"] }`).
class ValidationException extends AppException {
  final Map<String, List<String>> errors;

  const ValidationException({
    String message = 'Les données fournies sont invalides.',
    required this.errors,
    String? code,
  }) : super(message: message, code: code ?? 'VALIDATION_ERROR');

  /// Retourne le premier message d'erreur trouvé.
  String get firstErrorMessage {
    if (errors.isEmpty) return message;
    final firstKey = errors.keys.first;
    final firstValue = errors[firstKey];
    if (firstValue == null || firstValue.isEmpty) return message;
    return firstValue.first;
  }
}

// =============================================================================
// 💾 Exceptions de cache
// =============================================================================

/// Exception levée en cas d'erreur de cache local.
class CacheException extends AppException {
  const CacheException({
    String message = 'Erreur de cache local.',
    String? code,
  }) : super(message: message, code: code ?? 'CACHE_ERROR');
}

// =============================================================================
// 📤 Exceptions d'upload
// =============================================================================

/// Exception levée en cas d'erreur lors de l'upload d'un fichier.
class UploadException extends AppException {
  const UploadException({
    String message = 'Erreur lors de l\'envoi du fichier.',
    String? code,
  }) : super(message: message, code: code ?? 'UPLOAD_ERROR');
}