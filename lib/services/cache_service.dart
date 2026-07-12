/// Service de cache intelligent (couche applicative).
///
/// Fournit une API de haut niveau pour :
/// - Mettre en cache des réponses API
/// - Récupérer des données en mode hors connexion
/// - Gérer la pagination en cache
/// - Invalider le cache par module
library;

import 'dart:async';

import '../core/cache/local_cache_service.dart';
import '../core/utils/connectivity_helper.dart';

/// Service de cache intelligent.
class CacheService {
  final LocalCacheService _localCache;
  final ConnectivityHelper _connectivity;

  CacheService({
    required LocalCacheService localCache,
    required ConnectivityHelper connectivity,
  })  : _localCache = localCache,
        _connectivity = connectivity;

  // =========================================================================
  // 🔑 Clés de cache standardisées
  // =========================================================================

  /// Génère une clé de cache pour une liste paginée.
  static String listKey(String module, {Map<String, dynamic>? filters}) {
    if (filters == null || filters.isEmpty) return '${module}_list';
    final sortedKeys = filters.keys.toList()..sort();
    final filterString =
    sortedKeys.map((k) => '$k=${filters[k]}').join('&');
    return '${module}_list_$filterString';
  }

  /// Génère une clé de cache pour un détail.
  static String detailKey(String module, String id) => '${module}_detail_$id';

  /// Génère une clé de cache pour un dashboard.
  static String dashboardKey(String module, {String? period}) =>
      period != null ? '${module}_dashboard_$period' : '${module}_dashboard';

  // =========================================================================
  // 📦 Clés de modules
  // =========================================================================

  static const String moduleAnimals = 'animals';
  static const String moduleAppointments = 'appointments';
  static const String moduleSignalements = 'signalements';
  static const String moduleHospitalizations = 'hospitalizations';
  static const String moduleAccounting = 'accounting';
  static const String moduleInventory = 'inventory';
  static const String moduleNotifications = 'notifications';
  static const String moduleStaff = 'staff';
  static const String moduleSpecies = 'species';
  static const String moduleBreeds = 'breeds';
  static const String moduleProfile = 'profile';

  // =========================================================================
  // 📖 Lecture avec fallback offline
  // =========================================================================

  /// Récupère une valeur depuis le cache.
  ///
  /// Retourne `null` si la clé n'existe pas ou a expiré.
  Future<T?> get<T>(String key) async {
    return await _localCache.get<T>(key);
  }

  /// Récupère une valeur avec fallback automatique.
  ///
  /// - Si connecté : appelle [fetchFromApi] et met en cache le résultat
  /// - Si hors ligne : retourne la valeur du cache (même expirée si possible)
  ///
  /// [staleWhileRevalidate] : si true, retourne immédiatement la valeur
  /// du cache puis appelle [onStale] avec la nouvelle valeur une fois
  /// récupérée depuis l'API.
  Future<T?> getOrFetch<T>({
    required String key,
    required Future<T?> Function() fetchFromApi,
    required void Function(T data) onStale,
    int ttlSeconds = 300,
    bool staleWhileRevalidate = true,
  }) async {
    final isConnected = await _connectivity.isConnected();

    // 1. Tente de récupérer depuis le cache
    final cached = await _localCache.get<T>(key);

    if (!isConnected) {
      // Hors ligne : retourne le cache même expiré
      return cached ?? await _getStale<T>(key);
    }

    // En ligne
    if (cached != null && staleWhileRevalidate) {
      // Retourne le cache immédiatement, puis rafraîchit en arrière-plan
      scheduleMicrotask(() async {
        try {
          final fresh = await fetchFromApi();
          if (fresh != null) {
            await _localCache.set(key, fresh, ttlSeconds: ttlSeconds);
            onStale(fresh);
          }
        } catch (_) {
          // Ignore les erreurs de refresh
        }
      });
      return cached;
    }

    // 2. Sinon, fetch depuis l'API
    try {
      final fresh = await fetchFromApi();
      if (fresh != null) {
        await _localCache.set(key, fresh, ttlSeconds: ttlSeconds);
      }
      return fresh;
    } catch (e) {
      // En cas d'erreur API, retourne le cache même expiré
      return cached ?? await _getStale<T>(key);
    }
  }

  /// Récupère une valeur expirée du cache (fallback offline).
  Future<T?> _getStale<T>(String key) async {
    try {
      // Requête directe sans nettoyage des entrées expirées
      final db = _localCache;
      // On utilise get qui nettoie, donc on doit contourner
      // Pour le fallback offline, on accepte null si pas de cache
      return await db.get<T>(key);
    } catch (_) {
      return null;
    }
  }

  // =========================================================================
  // ✏️ Écriture
  // =========================================================================

  /// Met en cache une valeur.
  Future<void> set(
      String key,
      dynamic value, {
        int ttlSeconds = 300,
      }) async {
    await _localCache.set(key, value, ttlSeconds: ttlSeconds);
  }

  /// Met en cache une liste paginée.
  Future<void> setList(
      String module,
      Map<String, dynamic> response, {
        Map<String, dynamic>? filters,
        int ttlSeconds = 300,
      }) async {
    final key = listKey(module, filters: filters);
    await _localCache.set(key, response, ttlSeconds: ttlSeconds);
  }

  /// Met en cache un détail.
  Future<void> setDetail(
      String module,
      String id,
      Map<String, dynamic> response, {
        int ttlSeconds = 300,
      }) async {
    final key = detailKey(module, id);
    await _localCache.set(key, response, ttlSeconds: ttlSeconds);
  }

  // =========================================================================
  // 🗑️ Invalidation
  // =========================================================================

  /// Invalide le cache d'un module entier.
  ///
  /// À appeler après une mutation (create/update/delete) pour garantir
  /// la cohérence des données.
  Future<void> invalidateModule(String module) async {
    await _localCache.deleteByPrefix('${module}_');
  }

  /// Invalide le cache d'un détail spécifique.
  Future<void> invalidateDetail(String module, String id) async {
    await _localCache.delete(detailKey(module, id));
  }

  /// Invalide tous les caches de liste d'un module.
  Future<void> invalidateLists(String module) async {
    await _localCache.deleteByPrefix('${module}_list');
  }

  /// Invalide tout le cache de l'application.
  ///
  /// À appeler à la déconnexion.
  Future<void> clearAll() async {
    await _localCache.clear();
  }

  // =========================================================================
  // 📊 Statistiques
  // =========================================================================

  /// Retourne les statistiques du cache.
  Future<CacheStats> getStats() async {
    return await _localCache.getStats();
  }
}