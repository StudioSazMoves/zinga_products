// lib/features/products/domain/services/search/product_cache_service.dart

import '../../models/product_model.dart';

class CacheEntry<T> {
  final T data;
  final DateTime expiry;

  CacheEntry({required this.data, required this.expiry});
  bool get isExpired => DateTime.now().isAfter(expiry);
}

class ProductCacheService {
  static const Duration defaultTTL = Duration(minutes: 15);

  final Map<String, CacheEntry<ProductModel>> _productCache = {};
  final Map<String, CacheEntry<List<ProductModel>>> _queryCache = {};

  final int maxQueryCacheSize = 100;

  void setProduct(ProductModel product) {
    _productCache[product.productId] = CacheEntry(
      data: product,
      expiry: DateTime.now().add(defaultTTL),
    );
  }

  ProductModel? getProduct(String productId) {
    final entry = _productCache[productId];
    if (entry != null && !entry.isExpired) {
      return entry.data;
    }
    if (entry != null) _productCache.remove(productId);
    return null;
  }

  void setQueryResult(String queryKey, List<ProductModel> results) {
    if (_queryCache.length >= maxQueryCacheSize) {
      _queryCache.remove(_queryCache.keys.first);
    }
    _queryCache[queryKey] = CacheEntry(
      data: results,
      expiry: DateTime.now().add(const Duration(minutes: 5)),
    );
  }

  List<ProductModel>? getQueryResult(String queryKey) {
    final entry = _queryCache[queryKey];
    if (entry != null && !entry.isExpired) {
      return entry.data;
    }
    if (entry != null) _queryCache.remove(queryKey);
    return null;
  }

  void invalidateProduct(String productId) {
    _productCache.remove(productId);
    _queryCache.clear();
  }

  void clearAll() {
    _productCache.clear();
    _queryCache.clear();
  }
}