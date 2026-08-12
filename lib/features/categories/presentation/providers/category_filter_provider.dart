// category_filter_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/category_status.dart';
import '../../domain/models/category_type.dart';

enum CategorySortField { name, displayOrder, createdDate }
enum SortOrder { ascending, descending }

class CategoryFilterState {
  final CategoryStatus? status;
  final CategoryType? type;
  final bool? isFeatured;
  final CategorySortField sortField;
  final SortOrder sortOrder;

  const CategoryFilterState({
    this.status,
    this.type,
    this.isFeatured,
    this.sortField = CategorySortField.displayOrder,
    this.sortOrder = SortOrder.ascending,
  });

  CategoryFilterState copyWith({
    CategoryStatus? status,
    bool clearStatus = false,
    CategoryType? type,
    bool clearType = false,
    bool? isFeatured,
    bool clearIsFeatured = false,
    CategorySortField? sortField,
    SortOrder? sortOrder,
  }) {
    return CategoryFilterState(
      status: clearStatus ? null : (status ?? this.status),
      type: clearType ? null : (type ?? this.type),
      isFeatured: clearIsFeatured ? null : (isFeatured ?? this.isFeatured),
      sortField: sortField ?? this.sortField,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

/// Enterprise Notifier for Category Filtering and Sorting state management.
class CategoryFilterNotifier extends Notifier<CategoryFilterState> {
  @override
  CategoryFilterState build() => const CategoryFilterState();

  void setStatus(CategoryStatus? status) {
    if (status == null) {
      state = state.copyWith(clearStatus: true);
    } else {
      state = state.copyWith(status: status);
    }
  }

  void setType(CategoryType? type) {
    if (type == null) {
      state = state.copyWith(clearType: true);
    } else {
      state = state.copyWith(type: type);
    }
  }

  void setFeatured(bool? isFeatured) {
    if (isFeatured == null) {
      state = state.copyWith(clearIsFeatured: true);
    } else {
      state = state.copyWith(isFeatured: isFeatured);
    }
  }

  void setSorting(CategorySortField field, SortOrder order) {
    state = state.copyWith(sortField: field, sortOrder: order);
  }

  void resetFilters() {
    state = const CategoryFilterState();
  }
}

final categoryFilterProvider = NotifierProvider<CategoryFilterNotifier, CategoryFilterState>(CategoryFilterNotifier.new);