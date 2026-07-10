import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  SharedPreferences? _prefs;

  /// Lazily initialised [SharedPreferences] instance.
  Future<SharedPreferences> get _instance async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // --- Keys ---
  static const String isFirstLaunch = 'is_first_launch';
  static const String selectedLanguage = 'selected_language';
  static const String onboardingCompleted = 'onboarding_completed';
  static const String cachedAnimals = 'cached_animals';
  static const String cachedSpecies = 'cached_species';
  static const String cachedBreeds = 'cached_breeds';
  static const String lastSyncDate = 'last_sync_date';
  static const String fcmToken = 'fcm_token';

  // --- Bool ---

  Future<bool> saveBool(String key, bool value) async {
    try {
      final prefs = await _instance;
      return await prefs.setBool(key, value);
    } catch (e) {
      return false;
    }
  }

  Future<bool?> getBool(String key) async {
    try {
      final prefs = await _instance;
      return prefs.getBool(key);
    } catch (e) {
      return null;
    }
  }

  // --- String ---

  Future<bool> saveString(String key, String value) async {
    try {
      final prefs = await _instance;
      return await prefs.setString(key, value);
    } catch (e) {
      return false;
    }
  }

  Future<String?> getString(String key) async {
    try {
      final prefs = await _instance;
      return prefs.getString(key);
    } catch (e) {
      return null;
    }
  }

  // --- Int ---

  Future<bool> saveInt(String key, int value) async {
    try {
      final prefs = await _instance;
      return await prefs.setInt(key, value);
    } catch (e) {
      return false;
    }
  }

  Future<int?> getInt(String key) async {
    try {
      final prefs = await _instance;
      return prefs.getInt(key);
    } catch (e) {
      return null;
    }
  }

  // --- Remove / Clear ---

  Future<bool> remove(String key) async {
    try {
      final prefs = await _instance;
      return await prefs.remove(key);
    } catch (e) {
      return false;
    }
  }

  Future<bool> clear() async {
    try {
      final prefs = await _instance;
      return await prefs.clear();
    } catch (e) {
      return false;
    }
  }
}
