import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class LocalCacheService {
  static const String _cacheDirectoryName = 'vetcompagnon_cache';

  /// Returns the cache directory, creating it if it does not exist.
  Future<Directory> _cacheDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${appDir.path}/$_cacheDirectoryName');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Serialises [data] to JSON and writes it to `<cacheDir>/<key>.json`.
  Future<void> saveData(String key, Map<String, dynamic> data) async {
    try {
      final dir = await _cacheDir();
      final file = File('${dir.path}/$key.json');
      final encoded = jsonEncode(data);
      await file.writeAsString(encoded);
    } catch (e) {
      // Silently fail.
    }
  }

  /// Reads and deserialises `<cacheDir>/<key>.json`.
  /// Returns `null` when the file does not exist or on error.
  Future<Map<String, dynamic>?> loadData(String key) async {
    try {
      final dir = await _cacheDir();
      final file = File('${dir.path}/$key.json');
      if (!await file.exists()) return null;
      final contents = await file.readAsString();
      return jsonDecode(contents) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Deletes every `.json` file inside the cache directory.
  Future<void> clearCache() async {
    try {
      final dir = await _cacheDir();
      if (await dir.exists()) {
        await for (final entity in dir.list()) {
          if (entity is File && entity.path.endsWith('.json')) {
            await entity.delete();
          }
        }
      }
    } catch (e) {
      // Silently fail.
    }
  }

  /// Returns the age of the cached file for [key], or `null` if the file
  /// does not exist / cannot be read.
  Future<Duration?> cacheAge(String key) async {
    try {
      final dir = await _cacheDir();
      final file = File('${dir.path}/$key.json');
      if (!await file.exists()) return null;
      final stat = await file.stat();
      return DateTime.now().difference(stat.modified);
    } catch (e) {
      return null;
    }
  }
}
