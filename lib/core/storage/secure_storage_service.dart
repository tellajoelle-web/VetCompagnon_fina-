/// Service de stockage sécurisé pour les tokens JWT et données sensibles.
///
/// Utilise `flutter_secure_storage` pour un chiffrement AES-256 natif
/// (KeyStore Android / Keychain iOS).
library;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../config/app_config.dart';

/// Service de stockage sécurisé des tokens et données sensibles.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
      const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
        iOptions: IOSOptions(
          accessibility: KeychainAccessibility.first_unlock_this_device,
        ),
      );

  // =========================================================================
  // 🔐 Tokens d'authentification
  // =========================================================================

  /// Sauvegarde le token d'accès.
  Future<void> saveAccessToken(String token) async {
    await _storage.write(
      key: AppConfig.keyAccessToken,
      value: token,
    );
  }

  /// Récupère le token d'accès.
  Future<String?> getAccessToken() async {
    return await _storage.read(key: AppConfig.keyAccessToken);
  }

  /// Supprime le token d'accès.
  Future<void> deleteAccessToken() async {
    await _storage.delete(key: AppConfig.keyAccessToken);
  }

  /// Sauvegarde le refresh token.
  Future<void> saveRefreshToken(String token) async {
    await _storage.write(
      key: AppConfig.keyRefreshToken,
      value: token,
    );
  }

  /// Récupère le refresh token.
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: AppConfig.keyRefreshToken);
  }

  /// Supprime le refresh token.
  Future<void> deleteRefreshToken() async {
    await _storage.delete(key: AppConfig.keyRefreshToken);
  }

  /// Sauvegarde le token de session PIN.
  Future<void> savePinSessionToken(String token) async {
    await _storage.write(
      key: AppConfig.keyPinSessionToken,
      value: token,
    );
  }

  /// Récupère le token de session PIN.
  Future<String?> getPinSessionToken() async {
    return await _storage.read(key: AppConfig.keyPinSessionToken);
  }

  /// Supprime le token de session PIN.
  Future<void> deletePinSessionToken() async {
    await _storage.delete(key: AppConfig.keyPinSessionToken);
  }

  // =========================================================================
  // 🗑️ Nettoyage complet
  // =========================================================================

  /// Supprime toutes les données sensibles (déconnexion complète).
  Future<void> clearAll() async {
    await Future.wait([
      deleteAccessToken(),
      deleteRefreshToken(),
      deletePinSessionToken(),
    ]);
  }

  /// Vérifie si des tokens existent.
  Future<bool> hasTokens() async {
    final accessToken = await getAccessToken();
    final refreshToken = await getRefreshToken();
    return accessToken != null && refreshToken != null;
  }
}