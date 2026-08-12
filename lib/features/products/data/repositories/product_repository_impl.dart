// lib/features/products/data/repositories/product_repository_impl.dart

import '../../domain/models/product_model.dart';
import '../../domain/models/product_status.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/validators/product_validator.dart';
import '../../domain/exceptions/product_exception.dart';
import '../mock/mock_data.dart'; // Mock Data Import එක

class ProductRepositoryImpl implements ProductRepository {

  final Map<String, ProductModel> _memoryCache = {};
  final List<ProductModel> _offlineQueue = [];

  // Constructor එක ඇතුළේ Dummy Data ටික Cache එකට දාන කොටස
  ProductRepositoryImpl() {
    for (final product in dummyProducts) {
      _memoryCache[product.productId] = product;
    }
  }

  @override
  Future<ProductModel> createProduct(ProductModel product) async {
    ProductValidator.validate(product);

    final newProduct = product.copyWith(
      createdDate: DateTime.now(),
      updatedDate: DateTime.now(),
    );

    try {
      _memoryCache[newProduct.productId] = newProduct;
      return newProduct;
    } catch (e) {
      _offlineQueue.add(newProduct);
      _memoryCache[newProduct.productId] = newProduct;
      return newProduct;
    }
  }

  @override
  Future<ProductModel> updateProduct(ProductModel product) async {
    ProductValidator.validate(product);

    final updatedProduct = product.copyWith(
      updatedDate: DateTime.now(),
    );

    _memoryCache[updatedProduct.productId] = updatedProduct;
    return updatedProduct;
  }

  @override
  Future<void> deleteProduct(String productId, String deletedBy) async {
    final product = await getProductById(productId);
    if (product == null) throw ProductNotFoundException(productId);

    final deletedProduct = product.copyWith(
      status: ProductStatus.discontinued,
      updatedBy: deletedBy,
      updatedDate: DateTime.now(),
    );

    await updateProduct(deletedProduct);
  }

  @override
  Future<void> archiveProduct(String productId, String archivedBy) async {
    final product = await getProductById(productId);
    if (product == null) throw ProductNotFoundException(productId);

    final archivedProduct = product.copyWith(
      status: ProductStatus.archived,
      updatedBy: archivedBy,
      updatedDate: DateTime.now(),
    );

    await updateProduct(archivedProduct);
  }

  @override
  Future<void> restoreProduct(String productId, String restoredBy) async {
    final product = await getProductById(productId);
    if (product == null) throw ProductNotFoundException(productId);

    final restoredProduct = product.copyWith(
      status: ProductStatus.active,
      updatedBy: restoredBy,
      updatedDate: DateTime.now(),
    );

    await updateProduct(restoredProduct);
  }

  @override
  Future<ProductModel> duplicateProduct(String productId, String newSku, String createdBy) async {
    final existingProduct = await getProductById(productId);
    if (existingProduct == null) throw ProductNotFoundException(productId);

    final duplicate = existingProduct.copyWith(
      productId: 'PROD_${DateTime.now().millisecondsSinceEpoch}',
      sku: newSku,
      productNameEnglish: '${existingProduct.productNameEnglish} (Copy)',
      status: ProductStatus.draft,
      createdBy: createdBy,
      createdDate: DateTime.now(),
      updatedBy: null,
      updatedDate: null,
    );

    return await createProduct(duplicate);
  }

  @override
  Future<ProductModel?> getProductById(String productId) async {
    if (_memoryCache.containsKey(productId)) {
      return _memoryCache[productId];
    }
    return null;
  }

  @override
  Future<List<ProductModel>> getProducts({
    String? searchQuery,
    String? categoryId,
    String? brand,
    List<String>? statuses,
    ProductSortField sortBy = ProductSortField.dateCreated,
    SortOrder sortOrder = SortOrder.descending,
    int limit = 50,
    int offset = 0,
  }) async {
    List<ProductModel> results = _memoryCache.values.toList();

    if (statuses == null) {
      results = results.where((p) => p.status != ProductStatus.discontinued).toList();
    } else {
      results = results.where((p) => statuses.contains(p.status.name)).toList();
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      results = results.where((p) =>
      p.productNameEnglish.toLowerCase().contains(query) ||
          p.sku.toLowerCase().contains(query)
      ).toList();
    }

    if (categoryId != null) {
      results = results.where((p) => p.categoryId == categoryId).toList();
    }

    results.sort((a, b) {
      int comparison;
      switch (sortBy) {
        case ProductSortField.name:
          comparison = a.productNameEnglish.compareTo(b.productNameEnglish);
          break;
        case ProductSortField.dateCreated:
          comparison = a.createdDate.compareTo(b.createdDate);
          break;
        default:
          comparison = 0;
      }
      return sortOrder == SortOrder.ascending ? comparison : -comparison;
    });

    if (offset >= results.length) return [];
    return results.skip(offset).take(limit).toList();
  }

  @override
  Future<void> syncOfflineData() async {
    if (_offlineQueue.isEmpty) return;

    try {
      _offlineQueue.clear();
    } catch (e) {
      throw ProductSyncException('Failed to sync ${_offlineQueue.length} items to cloud.');
    }
  }
}