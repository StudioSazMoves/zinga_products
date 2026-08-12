// category_list_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/category_model.dart';

/// Enterprise AsyncNotifier for Category Pagination, Loading, Refreshing, and Caching support.
class CategoryListNotifier extends AsyncNotifier<List<CategoryModel>> {
  int _currentPage = 1;
  bool _hasMore = true;
  final int _pageSize = 20;

  bool get hasMore => _hasMore;

  @override
  Future<List<CategoryModel>> build() async {
    return _fetchCategories(page: 1);
  }

  Future<List<CategoryModel>> _fetchCategories({required int page}) async {
    // TODO: Implement actual repository fetch with pagination (_pageSize, page)
    return [];
  }

  Future<void> loadMore() async {
    if (!_hasMore || state.isLoading) return;

    final currentState = state.value ?? [];

    try {
      _currentPage++;
      final nextPageItems = await _fetchCategories(page: _currentPage);

      if (nextPageItems.length < _pageSize) {
        _hasMore = false;
      }

      // Update state with combined items without triggering internal warnings
      state = AsyncValue.data([...currentState, ...nextPageItems]);
    } catch (e, st) {
      _currentPage--; // Revert page increment on failure
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async {
    _currentPage = 1;
    _hasMore = true;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      return _fetchCategories(page: 1);
    });
  }
}

final categoryListProvider = AsyncNotifierProvider<CategoryListNotifier, List<CategoryModel>>(CategoryListNotifier.new);