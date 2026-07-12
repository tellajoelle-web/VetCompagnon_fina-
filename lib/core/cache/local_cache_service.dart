/// Service de cache local basé sur SQLite.
///
/// Permet de mettre en cache des réponses API pour :
/// - Améliorer l'expérience utilisateur (chargement instantané)
/// - Fonctionner en mode hors connexion
/// - Réduire la charge serveur
///
/// Structure :
/// - Clé unique par requête
/// - Données JSON sérialisées
/// - TTL (Time To Live) configurable
/// - Invalidation automatique ou manuelle
library;

import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../errors/exceptions.dart';

/// Service de cache local SQLite.
class LocalCacheService {
  static const String _dbName = 'vetcompagnon_cache.db';
  static const String _tableName = 'cache_entries';
  static const int _dbVersion = 1;

  Database? _database;

  /// Initialise la base de données cache.
  Future<void> init() async {
    if (_database != null) return;

    try {
      final directory = await getApplicationDocumentsDirectory();
      final path = p.join(directory.path, _dbName);

      _database = await openDatabase(
        path,
        version: _dbVersion,
        onCreate: _createDatabase,
      );
    } catch (e) {
      throw CacheException(
        message: 'Impossible d\'initialiser le cache local.',
        code: 'CACHE_INIT_ERROR',
      );
    }
  }

  /// Crée la structure de la base de données.
  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        key TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        expires_at INTEGER NOT NULL
      )
    ''');

    // Index pour accélérer la recherche par expiration
    await db.execute('''
      CREATE INDEX idx_expires_at ON $_tableName(expires_at)
    ''');
  }

  Database get _db {
    if (_database == null) {
      throw const CacheException(
        message: 'Cache non initialisé. Appelez init() au démarrage.',
        code: 'CACHE_NOT_INITIALIZED',
      );
    }
    return _database!;
  }

  // =========================================================================
  // 🔍 Lecture
  // =========================================================================

  /// Récupère une valeur du cache.
  ///
  /// Retourne `null` si :
  /// - La clé n'existe pas
  /// - La valeur a expiré
  Future<T?> get<T>(String key) async {
    try {
      await _cleanExpired();

      final results = await _db.query(
        _tableName,
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );

      if (results.isEmpty) return null;

      final row = results.first;
      final data = row['data'] as String;
      final expiresAt = row['expires_at'] as int;

      // Vérifie l'expiration
      if (DateTime.now().millisecondsSinceEpoch > expiresAt) {
        await delete(key);
        return null;
      }

      // Désérialise selon le type attendu
      final decoded = jsonDecode(data);
      if (T == String) return decoded as T;
      if (T == Map<String, dynamic>) return decoded as T;
      if (T == List<dynamic>) return decoded as T;
      return decoded as T;
    } catch (e) {
      return null;
    }
  }

  /// Vérifie si une clé existe et n'a pas expiré.
  Future<bool> containsKey(String key) async {
    final value = await get<dynamic>(key);
    return value != null;
  }

  // =========================================================================
  // ✏️ Écriture
  // =========================================================================

  /// Stocke une valeur dans le cache avec un TTL.
  ///
  /// [ttl] : durée de vie en secondes (défaut : 5 minutes)
  Future<void> set(
      String key,
      dynamic value, {
        int ttlSeconds = 300,
      }) async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final expiresAt = now + (ttlSeconds * 1000);
      final data = jsonEncode(value);

      await _db.insert(
        _tableName,
        {
          'key': key,
          'data': data,
          'created_at': now,
          'expires_at': expiresAt,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw const CacheException(
        message: 'Impossible d\'écrire dans le cache.',
        code: 'CACHE_WRITE_ERROR',
      );
    }
  }

  /// Stocke une réponse API paginée.
  Future<void> setPaginatedResponse(
      String key,
      Map<String, dynamic> response, {
        int ttlSeconds = 300,
      }) async {
    await set(key, response, ttlSeconds: ttlSeconds);
  }

  // =========================================================================
  // 🗑️ Suppression
  // =========================================================================

  /// Supprime une entrée spécifique du cache.
  Future<void> delete(String key) async {
    try {
      await _db.delete(
        _tableName,
        where: 'key = ?',
        whereArgs: [key],
      );
    } catch (e) {
      throw const CacheException(
        message: 'Impossible de supprimer l\'entrée du cache.',
        code: 'CACHE_DELETE_ERROR',
      );
    }
  }

  /// Supprime toutes les entrées correspondant à un préfixe.
  ///
  /// Utile pour invalider le cache d'un module entier
  /// (ex: 'animals_*' pour tous les animaux).
  Future<void> deleteByPrefix(String prefix) async {
    try {
      await _db.delete(
        _tableName,
        where: 'key LIKE ?',
        whereArgs: ['$prefix%'],
      );
    } catch (e) {
      throw const CacheException(
        message: 'Impossible de supprimer les entrées du cache.',
        code: 'CACHE_DELETE_ERROR',
      );
    }
  }

  /// Vide entièrement le cache.
  Future<void> clear() async {
    try {
      await _db.delete(_tableName);
    } catch (e) {
      throw const CacheException(
        message: 'Impossible de vider le cache.',
        code: 'CACHE_CLEAR_ERROR',
      );
    }
  }

  /// Supprime toutes les entrées expirées.
  Future<void> _cleanExpired() async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      await _db.delete(
        _tableName,
        where: 'expires_at < ?',
        whereArgs: [now],
      );
    } catch (_) {
      // Ignore les erreurs de nettoyage
    }
  }

  // =========================================================================
  // 🔌 Cycle de vie
  // =========================================================================

  /// Ferme la base de données.
  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  /// Retourne des statistiques sur le cache.
  Future<CacheStats> getStats() async {
    try {
      final totalResult =
      await _db.rawQuery('SELECT COUNT(*) as count FROM $_tableName');
      final total = totalResult.first['count'] as int? ?? 0;

      final expiredResult = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM $_tableName WHERE expires_at < ?',
        [DateTime.now().millisecondsSinceEpoch],
      );
      final expired = expiredResult.first['count'] as int? ?? 0;

      return CacheStats(total: total, expired: expired);
    } catch (e) {
      return const CacheStats(total: 0, expired: 0);
    }
  }
}

/// Statistiques du cache.
class CacheStats {
  final int total;
  final int expired;

  const CacheStats({required this.total, required this.expired});

  int get active => total - expired;

  @override
  String toString() =>
      'CacheStats(total: $total, active: $active, expired: $expired)';
}