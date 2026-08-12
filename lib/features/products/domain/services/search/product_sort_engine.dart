// lib/features/products/domain/services/search/product_sort_engine.dart

import '../../models/product_model.dart';

enum SortField { name, sku, dateCreated, dateUpdated }
enum SortDirection { ascending, descending }

/// High-performance Sorting Logic for Enterprise Products.
class ProductSortEngine {
  const ProductSortEngine._();

  /// Sorts a list of products in place based on given criteria.
  static void sort(
      List<ProductModel> products, {
        SortField field = SortField.dateCreated,
        SortDirection direction = SortDirection.descending,
      }) {
    products.sort((a, b) {
      int comparison = 0;

      switch (field) {
        case SortField.name:
          comparison = a.productNameEnglish.compareTo(b.productNameEnglish);
          break;
        case SortField.sku:
          comparison = a.sku.compareTo(b.sku);
          break;
        case SortField.dateCreated:
          comparison = a.createdDate.compareTo(b.createdDate);
          break;
        case SortField.dateUpdated:
          final dateA = a.updatedDate ?? a.createdDate;
          final dateB = b.updatedDate ?? b.createdDate;
          comparison = dateA.compareTo(dateB);
          break;
      }

      return direction == SortDirection.ascending ? comparison : -comparison;
    });
  }
}