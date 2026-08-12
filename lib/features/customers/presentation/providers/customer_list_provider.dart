// lib/features/customers/presentation/providers/customer_list_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/customer_model.dart';
import '../../domain/repositories/customer_repository.dart';
import '../../data/repositories/customer_repository_impl.dart';
import 'customer_search_provider.dart';
import 'customer_filter_provider.dart';

/// Dependency Injection for the Customer Repository.
/// Moved here to break the Circular Dependency (Import Loop).
final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepositoryImpl();
});

/// Manages the Enterprise list of customers with Search, Filter, Sort, and Pagination.
final customerListProvider = AsyncNotifierProvider<CustomerListNotifier, List<CustomerModel>>(() {
  return CustomerListNotifier();
});

class CustomerListNotifier extends AsyncNotifier<List<CustomerModel>> {
  static const int _pageSize = 50;
  bool _hasMore = true;
  int _currentOffset = 0;

  bool get hasMore => _hasMore;

  @override
  Future<List<CustomerModel>> build() async {
    final searchQuery = ref.watch(customerSearchProvider);
    final filters = ref.watch(customerFilterProvider);

    _currentOffset = 0;
    _hasMore = true;

    return _fetchCustomers(
      query: searchQuery,
      filters: filters,
      offset: _currentOffset,
    );
  }

  Future<List<CustomerModel>> _fetchCustomers({
    required String query,
    required CustomerFilterState filters,
    required int offset,
  }) async {
    final repository = ref.read(customerRepositoryProvider);

    final results = await repository.getCustomers(
      searchQuery: query,
      customerType: filters.customerType,
      customerGroup: filters.customerGroup,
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

    final searchQuery = ref.read(customerSearchProvider);
    final filters = ref.read(customerFilterProvider);
    _currentOffset += _pageSize;

    state = const AsyncValue.loading();

    try {
      final newItems = await _fetchCustomers(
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

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}