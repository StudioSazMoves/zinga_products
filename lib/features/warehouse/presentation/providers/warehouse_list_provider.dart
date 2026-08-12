import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/warehouse_model.dart';
import 'warehouse_provider.dart';
import 'warehouse_filter_provider.dart';
import 'warehouse_search_provider.dart';

/// Enterprise AsyncNotifier for managing the Warehouse List.
/// Handles Loading, Error, Success, Search, Filter, Sort, and Pagination states natively.
class WarehouseListNotifier extends AsyncNotifier<List<WarehouseModel>> {
  bool _hasMore = true;
  bool get hasMore => _hasMore;

  static const int _paginationLimit = 20;

  @override
  Future<List<WarehouseModel>> build() async {
    return _fetchInitialData();
  }

  /// Fetches the initial data based on current Search and Filter states.
  Future<List<WarehouseModel>> _fetchInitialData() async {
    _hasMore = true; // Reset pagination flag on new fetch

    final repository = ref.watch(warehouseRepositoryProvider);
    final searchQuery = ref.watch(warehouseSearchProvider);
    final filters = ref.watch(warehouseFilterProvider);

    // 1. Handle Active Search
    if (searchQuery.isNotEmpty) {
      final results = await repository.searchWarehouses(searchQuery);
      _hasMore = false; // Usually search returns all relevant results (no pagination)
      return results;
    }

    // 2. Handle Complex Filtering
    if (filters.type != null || filters.status != null) {
      final filteredResults = await repository.filterWarehouses(
        type: filters.type,
        status: filters.status,
      );
      _hasMore = false; // Filtered results might not be paginated initially
      return filteredResults;
    }

    // 3. Default Paginated Fetch (Sorted)
    final paginatedResults = await repository.getWarehousesPaginated(
      limit: _paginationLimit,
      sortBy: filters.sortBy,
      ascending: filters.ascending,
    );

    _hasMore = paginatedResults.length == _paginationLimit;
    return paginatedResults;
  }

  /// Pagination: Loads the next batch of data and appends it to the list.
  Future<void> loadMore() async {
    if (!_hasMore || state.isLoading || state.hasError) return;

    final currentData = state.value ?? [];
    if (currentData.isEmpty) return;

    // Get the last document ID for cursor-based pagination
    final lastDocumentId = currentData.last.id;
    final repository = ref.read(warehouseRepositoryProvider);
    final filters = ref.read(warehouseFilterProvider);

    try {
      final nextBatch = await repository.getWarehousesPaginated(
        limit: _paginationLimit,
        lastDocumentId: lastDocumentId,
        sortBy: filters.sortBy,
        ascending: filters.ascending,
      );

      _hasMore = nextBatch.length == _paginationLimit;
      state = AsyncValue.data([...currentData, ...nextBatch]);
    } catch (e, stack) {
      // If pagination fails, we maintain the current data but show an error
      state = AsyncValue.error(e, stack);
    }
  }

  /// Pull-to-refresh implementation to reload data forcefully.
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchInitialData());
  }
}

final warehouseListProvider = AsyncNotifierProvider<WarehouseListNotifier, List<WarehouseModel>>(
  WarehouseListNotifier.new,
);