// lib/features/suppliers/presentation/providers/supplier_list_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/supplier_model.dart';
import 'supplier_provider.dart';
import 'supplier_search_provider.dart';
import 'supplier_filter_provider.dart';

/// Manages the Enterprise list of suppliers with Search, Filter, Sort, and Pagination.
final supplierListProvider = AsyncNotifierProvider<SupplierListNotifier, List<SupplierModel>>(SupplierListNotifier.new);

class SupplierListNotifier extends AsyncNotifier<List<SupplierModel>> {
  static const int _pageSize = 50;
  bool _hasMore = true;
  int _currentOffset = 0;

  bool get hasMore => _hasMore;

  @override
  Future<List<SupplierModel>> build() async {
    final searchQuery = ref.watch(supplierSearchProvider);
    final filters = ref.watch(supplierFilterProvider);

    _currentOffset = 0;
    _hasMore = true;

    return _fetchSuppliers(
      query: searchQuery,
      filters: filters,
      offset: _currentOffset,
    );
  }

  Future<List<SupplierModel>> _fetchSuppliers({
    required String query,
    required SupplierFilterState filters,
    required int offset,
  }) async {
    final repository = ref.read(supplierRepositoryProvider);

    final results = await repository.getSuppliers(
      searchQuery: query,
      supplierType: filters.supplierType,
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

  Future<void> loadMore() async {
    if (state.isLoading || !_hasMore) return;

    final searchQuery = ref.read(supplierSearchProvider);
    final filters = ref.read(supplierFilterProvider);
    _currentOffset += _pageSize;

    state = const AsyncValue<List<SupplierModel>>.loading();

    try {
      final newItems = await _fetchSuppliers(
        query: searchQuery,
        filters: filters,
        offset: _currentOffset,
      );

      final currentItems = state.value ?? [];
      state = AsyncValue<List<SupplierModel>>.data([...currentItems, ...newItems]);
    } catch (e, stack) {
      state = AsyncValue<List<SupplierModel>>.error(e, stack);
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}