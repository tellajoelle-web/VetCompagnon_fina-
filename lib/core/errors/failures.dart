/// Failures utilisés avec le pattern [Result] pour représenter
/// les erreurs de manière typée et exploitable par l'UI.
///
/// Chaque failure transporte un message utilisateur compréhensible
/// et un code optionnel pour le debugging.
library;

import 'package:equatable/equatable.dart';

/// Failure de base.
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];

  @override
  String toString() => '$runtimeType(message: $message, code: $code)';
}

// =============================================================================
// 🔐 Failures d'authentification
// =============================================================================

/// Failure pour les erreurs d'authentification.
/// Failure pour les erreurs d'authentification.
class AuthFailure extends Failure {
  final String? missing;
  final Map<String, dynamic>? data; // ✅ AJOUTÉ — données supplémentaires (user_id, etc.)

  const AuthFailure({
    required String message,
    this.missing,
    this.data, // ✅ AJOUTÉ
    String? code,
  }) : super(message: message, code: code ?? 'AUTH_ERROR');

  @override
  List<Object?> get props => [message, code, missing, data];
}

/// Failure pour un onboarding incomplet.
class OnboardingFailure extends Failure {
  final String missing;

  const OnboardingFailure({
    required String message,
    required this.missing,
  }) : super(message: message, code: 'ONBOARDING_REQUIRED');

  @override
  List<Object?> get props => [message, code, missing];
}

// =============================================================================
// 🌐 Failures réseau
// =============================================================================

/// Failure pour les erreurs réseau (pas d'internet, timeout).
class NetworkFailure extends Failure {
  const NetworkFailure({
    String message = 'Problème de connexion. Vérifiez votre connexion internet.',
    String? code,
  }) : super(message: message, code: code ?? 'NETWORK_ERROR');
}

/// Failure pour les timeouts.
class TimeoutFailure extends Failure {
  const TimeoutFailure({
    String message = 'Le serveur met trop de temps à répondre.',
  }) : super(message: message, code: 'TIMEOUT');
}

// =============================================================================
// 🖥️ Failures serveur
// =============================================================================

/// Failure pour les erreurs serveur (5xx).
class ServerFailure extends Failure {
  final int statusCode;

  const ServerFailure({
    String message = 'Erreur serveur. Veuillez réessayer plus tard.',
    this.statusCode = 500,
    String? code,
  }) : super(message: message, code: code ?? 'SERVER_ERROR');

  @override
  List<Object?> get props => [message, code, statusCode];
}

/// Failure pour une ressource introuvable (404).
class NotFoundFailure extends Failure {
  const NotFoundFailure({
    String message = 'Ressource introuvable.',
    String? code,
  }) : super(message: message, code: code ?? 'NOT_FOUND');
}

/// Failure pour un accès interdit (403).
class ForbiddenFailure extends Failure {
  const ForbiddenFailure({
    String message = 'Vous n\'êtes pas autorisé à effectuer cette action.',
    String? code,
  }) : super(message: message, code: code ?? 'FORBIDDEN');
}

// =============================================================================
// ✏️ Failures de validation
// =============================================================================

/// Failure pour les erreurs de validation (422).
class ValidationFailure extends Failure {
  final Map<String, List<String>> errors;

  const ValidationFailure({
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

  @override
  List<Object?> get props => [message, code, errors];
}

// =============================================================================
// 💾 Failures de cache
// =============================================================================

/// Failure pour les erreurs de cache local.
class CacheFailure extends Failure {
  const CacheFailure({
    String message = 'Erreur de cache local.',
    String? code,
  }) : super(message: message, code: code ?? 'CACHE_ERROR');
}

// =============================================================================
// 📤 Failures d'upload
// =============================================================================

/// Failure pour les erreurs d'upload.
class UploadFailure extends Failure {
  const UploadFailure({
    String message = 'Erreur lors de l\'envoi du fichier.',
    String? code,
  }) : super(message: message, code: code ?? 'UPLOAD_ERROR');
}

