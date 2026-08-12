// lib/features/customers/presentation/providers/customer_search_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Global enterprise provider for managing the customer search query state.
final customerSearchProvider = NotifierProvider<CustomerSearchNotifier, String>(() {
  return CustomerSearchNotifier();
});

/// Notifier to handle search input with clean architecture.
class CustomerSearchNotifier extends Notifier<String> {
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