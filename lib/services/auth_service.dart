/// Service d'authentification.
///
/// Gère :
/// - Login/Register/Logout
/// - Refresh token automatique
/// - Vérification email
/// - Gestion du PIN
/// - Onboarding
library;

import 'package:dio/dio.dart';

import '../core/network/api_client.dart';
import '../core/storage/secure_storage_service.dart';
import '../core/storage/storage_service.dart';
import '../data/models/auth_response_model.dart';

// =============================================================================
// Interface minimale requise par l'AuthInterceptor
// =============================================================================

/// ✅ Interface minimale requise par l'AuthInterceptor.
///
/// Permet de casser la dépendance circulaire entre ApiClient et AuthService.
/// L'interceptor n'a besoin que de ces 3 méthodes pour fonctionner.
///
/// Cette interface est définie dans ce fichier (et non dans api_client.dart)
/// pour éviter les imports circulaires.
abstract class IAuthService {
  /// Récupère le token d'accès actuel depuis le stockage sécurisé.
  Future<String?> getAccessToken();

  /// Tente de rafraîchir le token d'accès avec le refresh token.
  /// Retourne `true` si le refresh a réussi, `false` sinon.
  Future<bool> refreshToken();

  /// Déconnecte l'utilisateur (nettoie les tokens et l'état).
  Future<void> logout();
}

// =============================================================================
// Implémentation concrète
// =============================================================================

/// Service d'authentification centralisé.
///
/// ✅ Implémente [IAuthService] pour pouvoir être injecté dans [ApiClient]
/// via l'[AuthInterceptor].
class AuthService implements IAuthService {
  final ApiClient _apiClient;
  final SecureStorageService _secureStorage;
  final StorageService _storage;

  AuthService({
    required ApiClient apiClient,
    required SecureStorageService secureStorage,
    required StorageService storage,
  })  : _apiClient = apiClient,
        _secureStorage = secureStorage,
        _storage = storage;

  // =========================================================================
  // 🔐 Implémentation de IAuthService (utilisé par AuthInterceptor)
  // =========================================================================

  @override
  Future<String?> getAccessToken() async {
    return await _secureStorage.getAccessToken();
  }

  @override
  Future<bool> refreshToken() async {
    try {
      final refreshTokenValue = await _secureStorage.getRefreshToken();
      if (refreshTokenValue == null) return false;

      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refresh_token': refreshTokenValue},
      );

      final data = response.data?['data'] as Map<String, dynamic>?;
      final newAccessToken = data?['access_token'] as String?;

      if (newAccessToken != null) {
        await _secureStorage.saveAccessToken(newAccessToken);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> logout() async {
    try {
      final refreshTokenValue = await _secureStorage.getRefreshToken();
      if (refreshTokenValue != null) {
        await _apiClient.post(
          '/auth/logout',
          data: {'refresh_token': refreshTokenValue},
        );
      }
    } catch (e) {
      // Ignore les erreurs de logout API
    } finally {
      await _secureStorage.clearAll();
      await _storage.clearAll();
    }
  }

  // =========================================================================
  // 🔐 Authentification
  // =========================================================================

  /// Connexion email/password.
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    final authResponse = AuthResponse.fromJson(response.data ?? {});
    await _saveAuthData(authResponse);
    return authResponse;
  }

  /// Inscription.
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String role,
    String? firstName,
    String? lastName,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'email': email,
        'password': password,
        'password_confirmation': password,
        'role': role,
        if (firstName != null) 'first_name': firstName,
        if (lastName != null) 'last_name': lastName,
      },
    );

    return AuthResponse.fromJson(response.data ?? {});
  }

  /// Connexion Google OAuth.
  Future<AuthResponse> loginWithGoogle({
    required String idToken,
    String role = 'CLIENT',
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/google',
      data: {
        'id_token': idToken,
        'role': role,
      },
    );

    final authResponse = AuthResponse.fromJson(response.data ?? {});
    await _saveAuthData(authResponse);
    return authResponse;
  }

  /// Déconnexion explicite (appelée par l'utilisateur).
  Future<void> logoutExplicit() async {
    await logout();
  }

  // =========================================================================
  // 📧 Vérification email
  // =========================================================================

  /// Vérifie l'email avec un code OTP.
  Future<AuthResponse> verifyEmail({
    required String userId,
    required String code,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/verify-email',
      data: {
        'user_id': userId,
        'code': code,
      },
    );

    final authResponse = AuthResponse.fromJson(response.data ?? {});
    await _saveAuthData(authResponse);
    return authResponse;
  }

  /// Renvoie un code OTP.
  Future<void> resendVerificationCode(String userId) async {
    await _apiClient.post(
      '/auth/resend-verification',
      data: {'user_id': userId},
    );
  }

  // =========================================================================
  // 🔑 Mot de passe
  // =========================================================================

  /// Demande un reset de mot de passe.
  Future<void> forgotPassword(String email) async {
    await _apiClient.post(
      '/auth/forgot-password',
      data: {'email': email},
    );
  }

  /// Réinitialise le mot de passe.
  Future<void> resetPassword({
    required String token,
    required String email,
    required String password,
  }) async {
    await _apiClient.post(
      '/auth/reset-password',
      data: {
        'token': token,
        'email': email,
        'password': password,
        'password_confirmation': password,
      },
    );
  }

  /// Change le mot de passe (utilisateur connecté).
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _apiClient.patch(
      '/me/password',
      data: {
        'old_password': oldPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPassword,
      },
    );
  }

  // =========================================================================
  // 🔢 PIN
  // =========================================================================

  /// Configure le PIN.
  Future<void> setupPin(String pin) async {
    await _apiClient.post(
      '/me/pin/setup',
      data: {
        'pin_code': pin,
        'pin_code_confirmation': pin,
      },
    );
    await _storage.setPinSet(true);
  }

  /// Vérifie le PIN et retourne un token de session.
  Future<String> verifyPin(String pin) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/me/pin/verify',
      data: {'pin_code': pin},
    );

    final data = response.data?['data'] as Map<String, dynamic>? ?? {};
    final pinSessionToken = data['pin_session_token'] as String? ?? '';
    await _secureStorage.savePinSessionToken(pinSessionToken);
    return pinSessionToken;
  }

  // =========================================================================
  // 🏥 Onboarding
  // =========================================================================

  /// Onboarding clinique (VET).
  Future<void> onboardingClinic({
    required String clinicName,
    required String address,
    required String country,
    required String phone,
    double? gpsLat,
    double? gpsLng,
    List<String>? openingHours,
  }) async {
    await _apiClient.post(
      '/onboarding/clinic',
      data: {
        'clinic_name': clinicName,
        'address': address,
        'country': country,
        'phone': phone,
        if (gpsLat != null) 'gps_lat': gpsLat,
        if (gpsLng != null) 'gps_lng': gpsLng,
        if (openingHours != null) 'opening_hours': openingHours,
      },
    );
    await _storage.setSetupCompleted(true);
  }

  /// Onboarding fournisseur (SUPPLIER).
  Future<void> onboardingSupplier({
    required String companyName,
    required String country,
    String? description,
    String? address,
    String? coverageRegion,
    String? phone,
  }) async {
    await _apiClient.post(
      '/onboarding/supplier',
      data: {
        'company_name': companyName,
        'country': country,
        if (description != null) 'description': description,
        if (address != null) 'address': address,
        if (coverageRegion != null) 'coverage_region': coverageRegion,
        if (phone != null) 'phone': phone,
      },
    );
    await _storage.setSetupCompleted(true);
  }

  // =========================================================================
  // 🛠️ Helpers
  // =========================================================================

  /// Sauvegarde les données d'authentification.
  Future<void> _saveAuthData(AuthResponse authResponse) async {
    if (authResponse.accessToken != null) {
      await _secureStorage.saveAccessToken(authResponse.accessToken!);
    }
    if (authResponse.refreshToken != null) {
      await _secureStorage.saveRefreshToken(authResponse.refreshToken!);
    }
    if (authResponse.user != null) {
      await _storage.setUserId(authResponse.user!.id);
      await _storage.setUserRole(authResponse.user!.role);
      await _storage.setUserEmail(authResponse.user!.email);
      await _storage.setEmailVerified(authResponse.user!.isEmailVerified);
      await _storage.setSetupCompleted(authResponse.user!.isSetupCompleted);
      await _storage.setPinSet(authResponse.user!.isPinSet);

      if (authResponse.user!.clinicId != null) {
        await _storage.setClinicId(authResponse.user!.clinicId!);
      }
      if (authResponse.user!.supplierId != null) {
        await _storage.setSupplierId(authResponse.user!.supplierId!);
      }
    }
    await _storage.setLoggedIn(true);
  }
}