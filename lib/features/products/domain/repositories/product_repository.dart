// lib/features/products/domain/repositories/product_repository.dart

import '../models/product_model.dart';

/// Defines the sort options available for product queries.
enum ProductSortField { name, dateCreated, price, stock }
enum SortOrder { ascending, descending }

/// Abstract contract for Enterprise Product Data Operations.
abstract class ProductRepository {

  /// Creates a new product with audit trails.
  Future<ProductModel> createProduct(ProductModel product);

  /// Updates an existing product.
  Future<ProductModel> updateProduct(ProductModel product);

  /// Soft deletes a product (Removes from active views, keeps in DB).
  Future<void> deleteProduct(String productId, String deletedBy);

  /// Archives a seasonal or temporary product.
  Future<void> archiveProduct(String productId, String archivedBy);

  /// Restores an archived or soft-deleted product.
  Future<void> restoreProduct(String productId, String restoredBy);

  /// Duplicates an existing product for rapid data entry.
  Future<ProductModel> duplicateProduct(String productId, String newSku, String createdBy);

  /// Retrieves a single product by ID.
  Future<ProductModel?> getProductById(String productId);

  /// Advanced Search, Filter, Sort, and Pagination for Enterprise Dashboards.
  Future<List<ProductModel>> getProducts({
    String? searchQuery,
    String? categoryId,
    String? brand,
    List<String>? statuses, // Active, Draft, etc.
    ProductSortField sortBy = ProductSortField.dateCreated,
    SortOrder sortOrder = SortOrder.descending,
    int limit = 50,
    int offset = 0,
  });

  /// Synchronizes local offline changes with the cloud DB.
  Future<void> syncOfflineData();
}