// category_statistics_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/category_status.dart';
import 'category_list_provider.dart';

class CategoryStatistics {
  final int totalCategories;
  final int activeCategories;
  final int inactiveCategories;
  final int featuredCategories;

  const CategoryStatistics({
    this.totalCategories = 0,
    this.activeCategories = 0,
    this.inactiveCategories = 0,
    this.featuredCategories = 0,
  });
}

/// Computes live aggregate statistics from the category list provider.
final categoryStatisticsProvider = Provider<AsyncValue<CategoryStatistics>>((ref) {
  final categoryListAsync = ref.watch(categoryListProvider);

  // Explicitly mapping and casting types to resolve the type assignment error
  return categoryListAsync.when(
    data: (categories) {
      final total = categories.length;
      final active = categories.where((c) => c.status == CategoryStatus.active).length;
      final inactive = categories.where((c) => c.status == CategoryStatus.inactive).length;
      final featured = categories.where((c) => c.isFeatured).length;

      return AsyncValue.data(
        CategoryStatistics(
          totalCategories: total,
          activeCategories: active,
          inactiveCategories: inactive,
          featuredCategories: featured,
        ),
      );
    },
    loading: () => const AsyncValue.loading(),
    error: (stack, error) => AsyncValue.error(stack, error),
  );
});