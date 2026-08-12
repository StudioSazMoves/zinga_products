// lib/features/production/domain/models/production_status.dart

/// Represents the enterprise lifecycle status of a Production Order.
enum ProductionStatus {
  planned,
  scheduled,
  approved,
  inProgress,
  paused,
  completed,
  cancelled;

  String toJson() => name;

  static ProductionStatus fromJson(String json) {
    return ProductionStatus.values.firstWhere(
          (e) => e.name.toLowerCase() == json.toLowerCase(),
      orElse: () => ProductionStatus.planned,
    );
  }
}