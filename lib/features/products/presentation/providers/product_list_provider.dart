// lib/features/products/presentation/providers/product_list_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/product_model.dart';
import 'product_provider.dart'; // To access repository
import 'product_search_provider.dart';
import 'product_filter_provider.dart';

/// Manages the Enterprise list of products with Search, Filter, Sort, and Pagination.
final productListProvider = AsyncNotifierProvider<ProductListNotifier, List<ProductModel>>(() {
  return ProductListNotifier();
});

class ProductListNotifier extends AsyncNotifier<List<ProductModel>> {
  static const int _pageSize = 50;
  bool _hasMore = true;
  int _currentOffset = 0;

  bool get hasMore => _hasMore;

  @override
  Future<List<ProductModel>> build() async {
    // Watch dependencies: if search or filters change, this list automatically rebuilds!
    final searchQuery = ref.watch(productSearchProvider);
    final filters = ref.watch(productFilterProvider);

    _currentOffset = 0;
    _hasMore = true;

    return _fetchProducts(
      query: searchQuery,
      filters: filters,
      offset: _currentOffset,
    );
  }

  Future<List<ProductModel>> _fetchProducts({
    required String query,
    required ProductFilterState filters,
    required int offset,
  }) async {
    final repository = ref.read(productRepositoryProvider);

    final results = await repository.getProducts(
      searchQuery: query,
      categoryId: filters.categoryId,
      statuses: filters.statuses,
      sortBy: filters.sortBy,
      sortOrder: filters.sortOrder,
      limit: _pageSize,
      offset: offset,
    );

    if (results.length < _pageSize) {
      _hasMore = false;
    }

    return results;
  }

  /// Pagination: Loads the next batch of products for infinite scrolling.
  Future<void> loadMore() async {
    if (state.isLoading || !_hasMore) return;

    final searchQuery = ref.read(productSearchProvider);
    final filters = ref.read(productFilterProvider);
    _currentOffset += _pageSize;

    state = const AsyncValue.loading();

    try {
      final newItems = await _fetchProducts(
        query: searchQuery,
        filters: filters,
        offset: _currentOffset,
      );

      final currentItems = state.value ?? [];
      state = AsyncValue.data([...currentItems, ...newItems]);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Forces a complete refresh of the product list.
  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}