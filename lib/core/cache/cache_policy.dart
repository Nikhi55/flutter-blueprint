// CACHE_FILE
import 'package:dio/dio.dart';

enum CachePolicy {
  /// Try cache first, fall back to network on miss/expiry. Default.
  cacheFirst,

  /// Always try network first, fall back to cache only on network failure.
  networkFirst,

  /// Skip cache entirely — always hit the network, never store.
  networkOnly,

  /// Only serve from cache. Fails if cache miss/expired.
  cacheOnly,
}

/// Keys used in [RequestOptions.extra] to configure per-request caching.
class CacheKeys {
  CacheKeys._();

  static const String policy = 'cachePolicy';
  static const String maxAge = 'cacheMaxAge';
}

extension CacheOptions on RequestOptions {
  /// Reads the cache policy from `extra`, defaults to [CachePolicy.cacheFirst].
  CachePolicy get cachePolicy {
    final value = extra[CacheKeys.policy];
    if (value is CachePolicy) return value;
    return CachePolicy.cacheFirst;
  }

  /// Reads the cache TTL from `extra`, defaults to 5 minutes.
  Duration get cacheMaxAge {
    final value = extra[CacheKeys.maxAge];
    if (value is Duration) return value;
    return const Duration(minutes: 5);
  }
}
