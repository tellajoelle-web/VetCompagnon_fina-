import 'package:vetcompagnon/core/storage/secure_storage_service.dart';
import 'package:vetcompagnon/core/storage/storage_service.dart';

/// Lightweight helper for app-lifecycle / onboarding flags backed by
/// [StorageService] (SharedPreferences) and [SecureStorageService].
class SessionService {
  SessionService(this._secure, this._prefs);

  final SecureStorageService _secure;
  final StorageService _prefs;

  /// `true` when the onboarding flow has already been completed.
  Future<bool> isOnboardingCompleted() async {
    return await _prefs.getBool(StorageService.onboardingCompleted) ?? false;
  }

  /// Marks the onboarding flow as completed (or not).
  Future<void> setOnboardingCompleted(bool v) async {
    await _prefs.saveBool(StorageService.onboardingCompleted, v);
  }

  /// `true` when this is the first time the app is launched.
  Future<bool> isFirstLaunch() async {
    return await _prefs.getBool(StorageService.isFirstLaunch) ?? true;
  }

  /// Records that the first-launch handling has been done.
  Future<void> setFirstLaunchDone() async {
    await _prefs.saveBool(StorageService.isFirstLaunch, false);
  }

  /// Clears all secure-storage entries (tokens, etc.). Called on logout.
  Future<void> clearAll() => _secure.clear();
}
