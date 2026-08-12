// lib/features/suppliers/presentation/providers/supplier_search_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Global enterprise provider for managing the supplier search query state.
final supplierSearchProvider = NotifierProvider<SupplierSearchNotifier, String>(() {
  return SupplierSearchNotifier();
});

/// Notifier to handle search input with clean architecture.
class SupplierSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  /// Updates the current search query, triggering debounced UI updates.
  void updateQuery(String query) {
    state = query;
  }

  /// Clears the search field and resets the state.
  void clear() {
    state = '';
  }
}