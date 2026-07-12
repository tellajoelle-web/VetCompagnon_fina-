/// Interceptor de gestion des erreurs Dio.
///
/// Convertit les `DioException` en `AppException` pour une gestion
/// centralisée et typée des erreurs dans l'application.
library;

import 'dart:io';

import 'package:dio/dio.dart';

import '../errors/exceptions.dart';

/// Exception concrète pour les requêtes annulées.
///
/// Utilisée quand un `CancelToken` déclenche une annulation.
/// `AppException` étant abstraite, on ne peut pas l'instancier directement.
class CancelledRequestException extends AppException {
  const CancelledRequestException({
    String message = 'Requête annulée.',
    String code = 'REQUEST_CANCELLED',
  }) : super(message: message, code: code);
}

/// Interceptor de conversion des erreurs Dio en AppException.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final AppException exception = _mapDioExceptionToAppException(err);
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: exception,
        message: exception.message,
      ),
    );
  }

  /// Convertit un DioException en AppException.
  AppException _mapDioExceptionToAppException(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutException();

      case DioExceptionType.connectionError:
        if (err.error is SocketException) {
          return const NetworkException();
        }
        return const NetworkException(
          message: 'Problème de connexion au serveur.',
        );

      case DioExceptionType.badResponse:
        return _handleBadResponse(err);

      case DioExceptionType.cancel:
      // ✅ CORRECTION : Utilise CancelledRequestException (classe concrète)
        return const CancelledRequestException();

      default:
        return const NetworkException(
          message: 'Une erreur inattendue est survenue.',
        );
    }
  }

  /// Gère les erreurs de réponse HTTP.
  AppException _handleBadResponse(DioException err) {
    final response = err.response;
    if (response == null) {
      return const ServerException();
    }

    final statusCode = response.statusCode ?? 500;
    final data = response.data;

    final message = _extractMessage(data) ?? _getDefaultMessage(statusCode);

    switch (statusCode) {
      case 400:
        if (data is Map<String, dynamic> && data.containsKey('missing')) {
          return OnboardingRequiredException(
            message: message,
            missing: data['missing'] as String,
            data: data['data'],
          );
        }
        return AuthException(
          message: message,
          statusCode: statusCode,
          data: data,
        );

      case 401:
        return const TokenExpiredException();

      case 403:
        return ForbiddenException(message: message, data: data);

      case 404:
        return NotFoundException(message: message, data: data);

      case 409:
        return AuthException(
          message: message,
          statusCode: statusCode,
          data: data,
        );

      case 422:
        final errors = _extractErrors(data);
        return ValidationException(message: message, errors: errors);

      case 429:
        return AuthException(
          message: 'Trop de tentatives. Réessayez plus tard.',
          statusCode: statusCode,
          data: data,
        );

      case >= 500:
        return ServerException(
          message: message,
          statusCode: statusCode,
          data: data,
        );

      default:
        return ServerException(
          message: message,
          statusCode: statusCode,
          data: data,
        );
    }
  }

  /// Extrait le message de la réponse API.
  String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message'] as String?;
    }
    return null;
  }

  /// Extrait les erreurs de validation de la réponse API.
  Map<String, List<String>> _extractErrors(dynamic data) {
    if (data is Map<String, dynamic> && data.containsKey('errors')) {
      final errors = data['errors'];
      if (errors is Map<String, dynamic>) {
        return errors.map(
              (key, value) => MapEntry(
            key,
            value is List ? value.cast<String>() : [value.toString()],
          ),
        );
      }
    }
    return {};
  }

  /// Retourne un message par défaut selon le code HTTP.
  String _getDefaultMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Requête invalide.';
      case 401:
        return 'Non authentifié.';
      case 403:
        return 'Accès refusé.';
      case 404:
        return 'Ressource introuvable.';
      case 500:
        return 'Erreur serveur interne.';
      case 502:
        return 'Mauvaise passerelle.';
      case 503:
        return 'Service temporairement indisponible.';
      default:
        return 'Erreur inattendue.';
    }
  }
}