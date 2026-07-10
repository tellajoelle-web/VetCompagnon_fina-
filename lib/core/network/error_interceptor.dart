import 'dart:io';

import 'package:dio/dio.dart';
import 'package:vetcompagnon/core/errors/exceptions.dart';

/// Intercepteur Dio qui mappe les [DioException] vers des [AppException]
/// typées avec des messages en français.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final exception = _mapException(err);
    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        error: exception,
        response: err.response,
        type: err.type,
        stackTrace: err.stackTrace,
        message: exception.message,
      ),
    );
  }

  AppException _mapException(DioException err) {
    // Pas de connexion / timeout.
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError ||
        (err.type == DioExceptionType.unknown && err.error is SocketException)) {
      return const NetworkException(message: 'Pas de connexion internet');
    }

    final statusCode = err.response?.statusCode;
    final data = err.response?.data;
    String message = 'Erreur inconnue';

    if (data is Map && data.containsKey('message')) {
      message = (data['message'] as String?) ?? message;
    }

    switch (statusCode) {
      case 400:
        return AuthException(message: message, statusCode: 400);
      case 401:
        return const AuthException(
            message: 'Non authentifié. Veuillez vous connecter.');
      case 403:
        return const AuthException(
            message: 'Accès refusé. Permissions insuffisantes.');
      case 404:
        return const AuthException(message: 'Ressource introuvable.');
      case 422:
        final errors = data is Map ? data['errors'] : null;
        if (errors is Map) {
          final details = errors.values
              .map((e) => (e is List ? e.join(', ') : e.toString()))
              .join('\n');
          return ValidationException(message: message, data: details);
        }
        return ValidationException(message: message);
      case 429:
        return const ApiException(message: 'Trop de requêtes. Réessayez.');
      case 500:
      case 502:
      case 503:
        return const ServerException(
            message: 'Erreur serveur. Réessayez plus tard.');
      default:
        return ApiException(message: message, statusCode: statusCode);
    }
  }
}
