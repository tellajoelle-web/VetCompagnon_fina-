/// Client HTTP principal de l'application.
///
/// Configure Dio avec :
/// - Base URL de l'API
/// - Timeouts
/// - Interceptors (Auth, Logging, Error)
/// - Gestion du cache
library;

import 'package:dio/dio.dart';

import '../../config/app_config.dart';
import '../../services/auth_service.dart';
import 'auth_interceptor.dart';
import 'error_interceptor.dart';
import 'logging_interceptor.dart';

/// Client HTTP centralisé pour toutes les requêtes API.
class ApiClient {
  late final Dio _dio;
  IAuthService? _authService;

  // =========================================================================
  // Constructeur classique (avec auth service)
  // =========================================================================

  /// Crée un [ApiClient] avec un service d'authentification.
  ///
  /// Utilise ce constructeur quand [AuthService] est déjà disponible
  /// (cas d'usage normal après bootstrap).
  ApiClient({required IAuthService authService}) : _authService = authService {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: AppConfig.httpTimeoutSeconds),
        receiveTimeout: const Duration(seconds: AppConfig.httpTimeoutSeconds),
        sendTimeout: const Duration(seconds: AppConfig.httpTimeoutSeconds),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    _setupInterceptors();
  }

  // =========================================================================
  // Constructeur bootstrap (sans auth service)
  // =========================================================================

  /// ✅ Crée un [ApiClient] SANS service d'authentification.
  ///
  /// Utilisé au démarrage de l'application pour briser la dépendance
  /// circulaire entre [ApiClient] et [AuthService].
  ///
  /// **Workflow** :
  /// 1. `ApiClient.bootstrap()` — crée le client sans auth
  /// 2. `AuthService(apiClient: client, ...)` — crée le service avec ce client
  /// 3. `client.enableAuth(authService)` — active l'auth interceptor
  ApiClient.bootstrap() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: AppConfig.httpTimeoutSeconds),
        receiveTimeout: const Duration(seconds: AppConfig.httpTimeoutSeconds),
        sendTimeout: const Duration(seconds: AppConfig.httpTimeoutSeconds),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    // Interceptors de base SANS AuthInterceptor
    _dio.interceptors.addAll([
      LoggingInterceptor(),
      ErrorInterceptor(),
    ]);
  }

  // =========================================================================
  // Activation de l'auth après bootstrap
  // =========================================================================

  /// ✅ Active l'[AuthInterceptor] après le bootstrap.
  ///
  /// À appeler une seule fois, après avoir créé le [AuthService].
  void enableAuth(IAuthService authService) {
    _authService = authService;
    _dio.interceptors.add(AuthInterceptor(authService));
  }

  // =========================================================================
  // Configuration des intercepteurs
  // =========================================================================

  /// Configure les intercepteurs Dio (avec auth).
  void _setupInterceptors() {
    _dio.interceptors.addAll([
      LoggingInterceptor(),
      ErrorInterceptor(),
      if (_authService != null) AuthInterceptor(_authService!),
    ]);
  }

  /// Instance Dio (pour usage avancé).
  Dio get dio => _dio;

  // =========================================================================
  // Méthodes HTTP simplifiées
  // =========================================================================

  /// GET request.
  Future<Response<T>> get<T>(
      String path, {
        Map<String, dynamic>? queryParameters,
        Options? options,
        CancelToken? cancelToken,
        void Function(int, int)? onReceiveProgress,
      }) async {
    return await _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    );
  }

  /// POST request.
  Future<Response<T>> post<T>(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
        CancelToken? cancelToken,
        void Function(int, int)? onSendProgress,
        void Function(int, int)? onReceiveProgress,
      }) async {
    return await _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }

  /// PUT request.
  Future<Response<T>> put<T>(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
        CancelToken? cancelToken,
      }) async {
    return await _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// PATCH request.
  Future<Response<T>> patch<T>(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
        CancelToken? cancelToken,
      }) async {
    return await _dio.patch<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// DELETE request.
  Future<Response<T>> delete<T>(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
        CancelToken? cancelToken,
      }) async {
    return await _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Upload de fichier (multipart/form-data).
  Future<Response<T>> upload<T>(
      String path, {
        required FormData formData,
        Options? options,
        CancelToken? cancelToken,
        void Function(int, int)? onSendProgress,
        void Function(int, int)? onReceiveProgress,
      }) async {
    final uploadOptions = options ??
        Options(
          sendTimeout:
          const Duration(seconds: AppConfig.uploadTimeoutSeconds),
          receiveTimeout:
          const Duration(seconds: AppConfig.uploadTimeoutSeconds),
        );

    return await _dio.post<T>(
      path,
      data: formData,
      options: uploadOptions,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }
}