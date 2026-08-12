import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'warehouse_provider.dart';

/// Enterprise AsyncNotifier for fetching and managing Warehouse Statistics.
class WarehouseStatisticsNotifier extends AsyncNotifier<Map<String, int>> {

  @override
  Future<Map<String, int>> build() async {
    return _fetchStatistics();
  }

  Future<Map<String, int>> _fetchStatistics() async {
    final repository = ref.watch(warehouseRepositoryProvider);
    return await repository.getWarehouseStatistics();
  }

  /// Refreshes the statistics manually (e.g., when a new warehouse is added).
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchStatistics());
  }
}

final warehouseStatisticsProvider = AsyncNotifierProvider<WarehouseStatisticsNotifier, Map<String, int>>(
  WarehouseStatisticsNotifier.new,
);