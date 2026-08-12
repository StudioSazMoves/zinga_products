// lib/features/products/domain/services/search/product_search_engine.dart

import '../../models/product_model.dart';
import '../../models/product_status.dart';
import 'product_cache_service.dart';
import 'product_index_service.dart';
import 'product_filter_engine.dart';
import 'product_sort_engine.dart';

class ProductSearchEngine {
  final ProductCacheService cacheService;
  final ProductIndexService indexService;

  List<ProductModel> _masterData = [];

  ProductSearchEngine({
    required this.cacheService, // Fixed initializing formal
    required this.indexService, // Fixed initializing formal
  });

  void initializeData(List<ProductModel> data) {
    _masterData = data;
    indexService.buildIndex(data);
    cacheService.clearAll();
  }

  List<String> getSuggestions(String query, {int limit = 5}) {
    if (query.trim().isEmpty) return [];
    final results = indexService.searchTokens(query);
    return results.map((p) => p.productNameEnglish).take(limit).toList();
  }

  ProductModel? searchByBarcodeOrSku(String exactValue) {
    try {
      return _masterData.firstWhere((p) =>
      p.sku == exactValue ||
          p.variants.any((v) => v.barcode?.barcodeValue == exactValue)
      );
    } catch (_) {
      return null;
    }
  }

  List<ProductModel> performSearch({
    String? query,
    String? categoryId,
    String? brand,
    List<ProductStatus>? statuses,
    SortField sortField = SortField.dateCreated,
    SortDirection sortDirection = SortDirection.descending,
    int offset = 0,
    int limit = 50,
  }) {
    final cacheKey = '${query}_${categoryId}_${brand}_${statuses?.join(',')}_${sortField.name}_${sortDirection.name}';

    final cachedResult = cacheService.getQueryResult(cacheKey);
    if (cachedResult != null) {
      return _paginate(cachedResult, offset, limit);
    }

    List<ProductModel> results;

    if (query != null && query.trim().isNotEmpty) {
      results = indexService.searchTokens(query);
    } else {
      results = List.from(_masterData);
    }

    results = ProductFilterEngine.applyFilters(
      products: results,
      categoryId: categoryId,
      brand: brand,
      statuses: statuses,
    );

    ProductSortEngine.sort(results, field: sortField, direction: sortDirection);

    cacheService.setQueryResult(cacheKey, results);

    return _paginate(results, offset, limit);
  }

  Future<List<ProductModel>> semanticSearch(String naturalLanguageQuery) async {
    throw UnimplementedError('AI Search is ready for future implementation.');
  }

  List<ProductModel> _paginate(List<ProductModel> items, int offset, int limit) {
    if (offset >= items.length) return [];
    return items.skip(offset).take(limit).toList();
  }
}