// lib/core/optimization/cache_manager.dart

import 'package:flutter/foundation.dart';

/// Enterprise Caching Manager for local state, images, and API responses.
class EnterpriseCacheManager {
  static final Map<String, dynamic> _memoryCache = {};

  const EnterpriseCacheManager._();

  /// Stores data in enterprise memory cache.
  static void set(String key, dynamic value) {
    _memoryCache[key] = value;
  }

  /// Retrieves data from enterprise memory cache.
  static T? get<T>(String key) {
    return _memoryCache[key] as T?;
  }

  /// Clears expired or outdated cache items.
  static void clear() {
    _memoryCache.clear();
    if (kDebugMode) {
      print('Enterprise memory cache cleared successfully.');
    }
  }
}