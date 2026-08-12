// lib/features/products/presentation/providers/product_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/product_model.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/repositories/product_repository_impl.dart';
import 'product_list_provider.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl();
});

final productProvider = AsyncNotifierProvider<ProductNotifier, void>(() {
  return ProductNotifier();
});

class ProductNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> createProduct(ProductModel product) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(productRepositoryProvider);
      await repo.createProduct(product);
      state = const AsyncValue.data(null);

      ref.invalidate(productListProvider);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateProduct(ProductModel product) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(productRepositoryProvider);
      await repo.updateProduct(product);
      state = const AsyncValue.data(null);
      ref.invalidate(productListProvider);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteProduct(String productId, String deletedBy) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(productRepositoryProvider);
      await repo.deleteProduct(productId, deletedBy);
      state = const AsyncValue.data(null);
      ref.invalidate(productListProvider);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  // මෙන්න මේකයි මිස් වෙලා තිබුණේ!
  Future<void> duplicateProduct(String productId, String newSku, String createdBy) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(productRepositoryProvider);
      await repo.duplicateProduct(productId, newSku, createdBy);
      state = const AsyncValue.data(null);
      ref.invalidate(productListProvider);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}