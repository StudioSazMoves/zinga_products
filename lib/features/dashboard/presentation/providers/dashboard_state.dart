/// Enterprise Dashboard State Model
/// Holds all key performance indicators (KPIs) and metrics.
class DashboardState {
  final int totalSales;
  final int totalProducts;
  final int totalOrders;
  final int totalCustomers;
  final double totalRevenue;
  final int pendingOrders;
  final int lowStockAlerts;
  final double todaysPerformance; // Percentage (e.g., +12.5 or -3.4)

  const DashboardState({
    this.totalSales = 0,
    this.totalProducts = 0,
    this.totalOrders = 0,
    this.totalCustomers = 0,
    this.totalRevenue = 0.0,
    this.pendingOrders = 0,
    this.lowStockAlerts = 0,
    this.todaysPerformance = 0.0,
  });

  /// CopyWith method for immutable state updates
  DashboardState copyWith({
    int? totalSales,
    int? totalProducts,
    int? totalOrders,
    int? totalCustomers,
    double? totalRevenue,
    int? pendingOrders,
    int? lowStockAlerts,
    double? todaysPerformance,
  }) {
    return DashboardState(
      totalSales: totalSales ?? this.totalSales,
      totalProducts: totalProducts ?? this.totalProducts,
      totalOrders: totalOrders ?? this.totalOrders,
      totalCustomers: totalCustomers ?? this.totalCustomers,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      pendingOrders: pendingOrders ?? this.pendingOrders,
      lowStockAlerts: lowStockAlerts ?? this.lowStockAlerts,
      todaysPerformance: todaysPerformance ?? this.todaysPerformance,
    );
  }
}