/// Interceptor d'authentification pour Dio.
///
/// Gère automatiquement :
/// - L'injection du Bearer Token dans les requêtes
/// - Le refresh automatique du token lors d'un 401
/// - La déconnexion automatique si le refresh échoue
library;

import 'dart:async';

import 'package:dio/dio.dart';

import '../../services/auth_service.dart';
import '../errors/exceptions.dart';

/// Interceptor de gestion automatique des tokens JWT.
///
/// ✅ Utilise [IAuthService] (interface) au lieu de [AuthService] (classe)
/// pour éviter la dépendance circulaire avec [ApiClient].
class AuthInterceptor extends Interceptor {
  final IAuthService _authService;
  bool _isRefreshing = false;
  final List<Function> _refreshQueue = [];

  AuthInterceptor(this._authService);

  @override
  void onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {
    // Ne pas ajouter le token pour les routes publiques
    const publicRoutes = [
      '/auth/login',
      '/auth/register',
      '/auth/refresh',
      '/auth/forgot-password',
      '/auth/reset-password',
      '/auth/verify-email',
      '/auth/resend-verification',
      '/auth/google',
    ];

    final isPublicRoute = publicRoutes.any(
          (route) => options.path.contains(route),
    );

    if (isPublicRoute) {
      handler.next(options);
      return;
    }

    // Récupère le token
    final token = await _authService.getAccessToken();

    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(
      DioException err,
      ErrorInterceptorHandler handler,
      ) async {
    // Vérifie si c'est une erreur 401 (token expiré)
    if (err.response?.statusCode == 401 &&
        err.error is! TokenExpiredException) {
      // Évite les refresh multiples simultanés
      if (_isRefreshing) {
        _refreshQueue.add(() => _retryRequest(err, handler));
        return;
      }

      _isRefreshing = true;

      try {
        // Tente de refresh le token
        final success = await _authService.refreshToken();

        if (success) {
          _isRefreshing = false;

          // Réessaie la requête originale
          await _retryRequest(err, handler);

          // Exécute la queue de requêtes en attente
          for (final callback in _refreshQueue) {
            callback();
          }
          _refreshQueue.clear();
        } else {
          _isRefreshing = false;
          _refreshQueue.clear();

          // Refresh échoué → déconnexion
          await _authService.logout();
          handler.reject(
            DioException(
              requestOptions: err.requestOptions,
              error: const TokenExpiredException(),
              type: DioExceptionType.badResponse,
            ),
          );
        }
      } catch (e) {
        _isRefreshing = false;
        _refreshQueue.clear();

        // Erreur lors du refresh → déconnexion
        await _authService.logout();
        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            error: const TokenExpiredException(),
            type: DioExceptionType.badResponse,
          ),
        );
      }
    } else {
      handler.next(err);
    }
  }

  /// Réessaie une requête avec le nouveau token.
  Future<void> _retryRequest(
      DioException err,
      ErrorInterceptorHandler handler,
      ) async {
    final newToken = await _authService.getAccessToken();

    if (newToken != null) {
      err.requestOptions.headers['Authorization'] = 'Bearer $newToken';

      try {
        final dio = Dio();
        final response = await dio.fetch(err.requestOptions);
        handler.resolve(response);
      } catch (e) {
        handler.next(err);
      }
    } else {
      handler.next(err);
    }
  }
}