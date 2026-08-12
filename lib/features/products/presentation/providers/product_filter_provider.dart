// lib/features/products/presentation/providers/product_filter_provider.dart

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/product_repository.dart';

class ProductFilterState extends Equatable {
  final String? categoryId;
  final List<String>? statuses;
  final ProductSortField sortBy;
  final SortOrder sortOrder;

  const ProductFilterState({
    this.categoryId,
    this.statuses,
    this.sortBy = ProductSortField.dateCreated,
    this.sortOrder = SortOrder.descending,
  });

  ProductFilterState copyWith({
    String? categoryId,
    List<String>? statuses,
    ProductSortField? sortBy,
    SortOrder? sortOrder,
  }) {
    return ProductFilterState(
      categoryId: categoryId ?? this.categoryId,
      statuses: statuses ?? this.statuses,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  List<Object?> get props => [categoryId, statuses, sortBy, sortOrder];
}

final productFilterProvider = NotifierProvider<ProductFilterNotifier, ProductFilterState>(() {
  return ProductFilterNotifier();
});

class ProductFilterNotifier extends Notifier<ProductFilterState> {
  @override
  ProductFilterState build() => const ProductFilterState();

  void setCategory(String? categoryId) {
    state = state.copyWith(categoryId: categoryId);
  }

  void setStatuses(List<String>? statuses) {
    state = state.copyWith(statuses: statuses);
  }

  void setSort(ProductSortField sortBy, SortOrder sortOrder) {
    state = state.copyWith(sortBy: sortBy, sortOrder: sortOrder);
  }

  void reset() {
    state = const ProductFilterState();
  }
}