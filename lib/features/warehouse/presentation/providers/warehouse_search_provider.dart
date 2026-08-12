import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Manages the state of the Warehouse Search Query synchronously.
class WarehouseSearchNotifier extends Notifier<String> {
  @override
  String build() {
    return ''; // Initial search query is empty
  }

  /// Updates the search query and triggers a state change.
  void updateQuery(String query) {
    if (state != query) {
      state = query;
    }
  }

  /// Clears the search query.
  void clearSearch() {
    if (state.isNotEmpty) {
      state = '';
    }
  }
}

final warehouseSearchProvider = NotifierProvider<WarehouseSearchNotifier, String>(
  WarehouseSearchNotifier.new,
);