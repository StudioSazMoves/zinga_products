// lib/features/suppliers/data/services/supplier_cache_service.dart

import '../../domain/models/supplier_model.dart';

/// Enterprise Performance Cache Service for Search and Query results.
class SupplierCacheService {
  final Map<String, List<SupplierModel>> _searchCache = {};
  final int _maxCacheSize;

  SupplierCacheService([this._maxCacheSize = 50]);

  /// Retrieves cached search results if available.
  List<SupplierModel>? get(String cacheKey) {
    return _searchCache[cacheKey];
  }

  /// Stores search results in cache with size limit control.
  void put(String cacheKey, List<SupplierModel> results) {
    if (_searchCache.length >= _maxCacheSize) {
      // Remove the oldest cache entry (FIFO)
      final oldestKey = _searchCache.keys.first;
      _searchCache.remove(oldestKey);
    }
    _searchCache[cacheKey] = results;
  }

  /// Clears the entire search cache (e.g., when a supplier is added or updated).
  void invalidate() {
    _searchCache.clear();
  }
}