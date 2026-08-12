// lib/features/products/presentation/providers/product_statistics_provider.dart

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/product_status.dart';
import 'product_list_provider.dart';

class ProductStatistics extends Equatable {
  final int totalProducts;
  final int activeProducts;
  final int draftProducts;
  final int outOfStockProducts;

  const ProductStatistics({
    required this.totalProducts,
    required this.activeProducts,
    required this.draftProducts,
    required this.outOfStockProducts,
  });

  @override
  List<Object?> get props => [totalProducts, activeProducts, draftProducts, outOfStockProducts];
}

/// Automatically computes dashboard statistics based on the current product list in memory.
final productStatisticsProvider = Provider<ProductStatistics>((ref) {
  final productListState = ref.watch(productListProvider);

  // If loading or error, return zeros
  final products = productListState.value ?? [];

  int active = 0;
  int draft = 0;
  int outOfStock = 0;

  for (final product in products) {
    if (product.status == ProductStatus.active) {
      active++;
    } else if (product.status == ProductStatus.draft) {
      draft++;
    } else if (product.status == ProductStatus.outOfStock) {
      outOfStock++;
    }
  }

  return ProductStatistics(
    totalProducts: products.length,
    activeProducts: active,
    draftProducts: draft,
    outOfStockProducts: outOfStock,
  );
});