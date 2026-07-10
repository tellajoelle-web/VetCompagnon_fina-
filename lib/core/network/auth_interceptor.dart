import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/storage/secure_storage_service.dart';

/// Intercepteur d'authentification.
///
/// - Injecte le `Authorization: Bearer <token>` et `Accept-Language: fr`
///   sur chaque requête sortante.
/// - Sur une erreur 401, tente un rafraîchissement silencieux via le
///   refresh token. Les requêtes concurrentes sont mises en file d'attente
///   et rejouées une fois le nouveau token obtenu.
/// - En cas d'échec du rafraîchissement, déclenche [onLogout].
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage, {this.onLogout});

  final SecureStorageService _storage;
  final Future<void> Function()? onLogout;

  bool _isRefreshing = false;
  final List<_QueuedRequest> _retryQueue = [];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.get(SecureStorageService.accessToken);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['Accept-Language'] = 'fr';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // On ne traite que les 401.
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    // Si l'erreur vient du refresh lui-même, on déconnecte.
    if (err.requestOptions.path.contains(ApiEndpoints.refresh)) {
      await _forceLogout();
      handler.next(err);
      return;
    }

    // Si un rafraîchissement est déjà en cours, on met la requête en file.
    if (_isRefreshing) {
      _retryQueue.add(_QueuedRequest(err.requestOptions, handler));
      return;
    }

    _isRefreshing = true;
    final newToken = await _tryRefresh();

    if (newToken != null) {
      // Rejoue la requête ayant échoué.
      try {
        err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
        final dio = Dio();
        dio.options
          ..baseUrl = AppConfig.baseUrl
          ..connectTimeout = AppConfig.connectTimeout
          ..receiveTimeout = AppConfig.receiveTimeout;
        final response = await dio.fetch(err.requestOptions);
        handler.resolve(response);
      } catch (e) {
        handler.next(err);
      }

      // Rejoue les requêtes en attente.
      final queue = List<_QueuedRequest>.from(_retryQueue);
      _retryQueue.clear();
      for (final req in queue) {
        req.options.headers['Authorization'] = 'Bearer $newToken';
        try {
          final dio = Dio();
          dio.options.baseUrl = AppConfig.baseUrl;
          final response = await dio.fetch(req.options);
          req.handler.resolve(response);
        } catch (_) {
          req.handler.next(err);
        }
      }
    } else {
      // Échec du refresh : on rejette toutes les requêtes en attente.
      final queue = List<_QueuedRequest>.from(_retryQueue);
      _retryQueue.clear();
      for (final req in queue) {
        req.handler.next(err);
      }
      handler.next(err);
    }

    _isRefreshing = false;
  }

  /// Tente de rafraîchir le token. Retourne le nouveau token ou `null`.
  Future<String?> _tryRefresh() async {
    try {
      final refreshToken =
          await _storage.get(SecureStorageService.refreshToken);
      if (refreshToken == null) {
        await _forceLogout();
        return null;
      }

      final response = await Dio().post(
        '${AppConfig.baseUrl}${AppConfig.apiPrefix}${ApiEndpoints.refresh}',
        data: {'refresh_token': refreshToken},
        options: Options(headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        }),
      );

      final data = response.data['data'];
      final newToken = data['access_token'] as String?;
      if (newToken == null) {
        await _forceLogout();
        return null;
      }
      await _storage.save(SecureStorageService.accessToken, newToken);
      if (kDebugMode) {
        debugPrint('[AuthInterceptor] Token rafraîchi avec succès.');
      }
      return newToken;
    } catch (e) {
      await _forceLogout();
      return null;
    }
  }

  Future<void> _forceLogout() async {
    await _storage.clear();
    await onLogout?.call();
  }
}

/// Requête mise en attente pendant un rafraîchissement de token.
class _QueuedRequest {
  _QueuedRequest(this.options, this.handler);

  final RequestOptions options;
  final ErrorInterceptorHandler handler;
}
