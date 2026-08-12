import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'dashboard_state.dart';

/// Exposes the Dashboard State to the UI securely.
final dashboardProvider = StateNotifierProvider<DashboardNotifier, AsyncValue<DashboardState>>((ref) {
  return DashboardNotifier();
});

class DashboardNotifier extends StateNotifier<AsyncValue<DashboardState>> {
  DashboardNotifier() : super(const AsyncValue.loading()) {
    fetchDashboardMetrics();
  }

  /// Simulates fetching enterprise metrics from the backend API
  Future<void> fetchDashboardMetrics() async {
    state = const AsyncValue.loading();

    try {
      // TODO: Replace with actual Repository Call in production
      await Future.delayed(const Duration(milliseconds: 1500)); // Fake network delay

      // Dummy Enterprise Data for UI Development
      final data = const DashboardState(
        totalRevenue: 1254300.50,
        totalSales: 18450,
        totalOrders: 1250,
        totalCustomers: 8430,
        totalProducts: 450,
        pendingOrders: 42,
        lowStockAlerts: 15,
        todaysPerformance: 12.5, // 12.5% increase today
      );

      state = AsyncValue.data(data);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// Manual refresh functionality for the user
  Future<void> refresh() async {
    await fetchDashboardMetrics();
  }
}