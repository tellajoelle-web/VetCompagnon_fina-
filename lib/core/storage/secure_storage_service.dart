import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );

  // --- Keys ---
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userRole = 'user_role';
  static const String pinSessionToken = 'pin_session_token';
  static const String isPinSet = 'is_pin_set';

  /// Saves a [value] under the given [key].
  Future<void> save(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      // Silently fail — callers can check with get() afterwards.
    }
  }

  /// Reads the value for [key]. Returns `null` on error or if not found.
  Future<String?> get(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      return null;
    }
  }

  /// Deletes the entry for [key].
  Future<void> remove(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      // Silently fail.
    }
  }

  /// Deletes **all** entries from secure storage.
  Future<void> clear() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      // Silently fail.
    }
  }

  /// Returns `true` when an entry for [key] exists.
  Future<bool> has(String key) async {
    try {
      return await _storage.containsKey(key: key);
    } catch (e) {
      return false;
    }
  }
}
