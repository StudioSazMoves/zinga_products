// lib/features/products/domain/services/search/product_filter_engine.dart

import '../../models/product_model.dart';
import '../../models/product_status.dart';

/// Advanced Filtering Logic for Enterprise Products.
class ProductFilterEngine {
  const ProductFilterEngine._();

  /// Applies multiple filters sequentially to a list of products.
  static List<ProductModel> applyFilters({
    required List<ProductModel> products,
    String? categoryId,
    String? brand,
    List<ProductStatus>? statuses,
    bool excludeSoftDeleted = true,
  }) {
    return products.where((product) {
      // 1. Soft Delete Check
      if (excludeSoftDeleted && product.status == ProductStatus.discontinued) {
        return false;
      }

      // 2. Category Filter
      if (categoryId != null && categoryId.isNotEmpty && product.categoryId != categoryId) {
        return false;
      }

      // 3. Brand Filter
      if (brand != null && brand.isNotEmpty && product.brand != brand) {
        return false;
      }

      // 4. Status Filter
      if (statuses != null && statuses.isNotEmpty && !statuses.contains(product.status)) {
        return false;
      }

      return true;
    }).toList();
  }
}