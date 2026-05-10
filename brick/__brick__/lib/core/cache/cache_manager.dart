// CACHE_FILE
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class CacheManager {
  Future<void> put(String key, String data, {Duration? maxAge});
  Future<String?> get(String key);
  Future<void> remove(String key);
  Future<void> clearAll();
  Future<bool> has(String key);

  /// Generate a deterministic cache key from request details.
  static String cacheKey(RequestOptions options) {
    final method = options.method.toUpperCase();
    final uri = options.uri.toString();
    final bodyHash =
        options.data != null ? _stableHash(options.data as Object) : '';
    return '$method|$uri|$bodyHash';
  }

  static String _stableHash(Object data) {
    try {
      return jsonEncode(data).hashCode.toRadixString(16);
    } on Object catch (_) {
      return data.toString().hashCode.toRadixString(16);
    }
  }
}

class SharedPrefsCacheManager implements CacheManager {
  SharedPrefsCacheManager({required SharedPreferences prefs}) : _prefs = prefs;

  final SharedPreferences _prefs;

  static const String _dataPrefix = 'cache_data_';
  static const String _expiryPrefix = 'cache_expiry_';

  @override
  Future<void> put(
    String key,
    String data, {
    Duration? maxAge,
  }) async {
    final ttl = maxAge ?? const Duration(minutes: 5);
    final expiresAt = DateTime.now().add(ttl).millisecondsSinceEpoch;
    await _prefs.setString('$_dataPrefix$key', data);
    await _prefs.setInt('$_expiryPrefix$key', expiresAt);
  }

  @override
  Future<String?> get(String key) async {
    final expiry = _prefs.getInt('$_expiryPrefix$key');
    if (expiry == null) return null;

    if (DateTime.now().millisecondsSinceEpoch > expiry) {
      await remove(key);
      return null;
    }

    return _prefs.getString('$_dataPrefix$key');
  }

  @override
  Future<void> remove(String key) async {
    await _prefs.remove('$_dataPrefix$key');
    await _prefs.remove('$_expiryPrefix$key');
  }

  @override
  Future<void> clearAll() async {
    final keys = _prefs.getKeys().where(
          (k) => k.startsWith(_dataPrefix) || k.startsWith(_expiryPrefix),
        );
    for (final k in keys.toList()) {
      await _prefs.remove(k);
    }
  }

  @override
  Future<bool> has(String key) async {
    final data = await get(key);
    return data != null;
  }
}
