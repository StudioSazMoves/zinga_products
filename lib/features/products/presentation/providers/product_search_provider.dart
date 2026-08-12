// lib/features/products/presentation/providers/product_search_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Global provider for product search query state.
final productSearchProvider = NotifierProvider<ProductSearchNotifier, String>(() {
  return ProductSearchNotifier();
});

class ProductSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  /// Updates the search query (triggering debounced UI updates).
  void updateQuery(String query) {
    state = query;
  }

  /// Clears the search field.
  void clear() {
    state = '';
  }
}