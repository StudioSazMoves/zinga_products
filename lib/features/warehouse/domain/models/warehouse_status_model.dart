/// Defines the operational lifecycle status of an Enterprise Warehouse.
enum WarehouseStatus {
  active,
  inactive,
  maintenance,
  closed,
  archived
}

/// Extension to handle enterprise formatting and JSON serialization.
extension WarehouseStatusExtension on WarehouseStatus {
  String get toJsonString => name;

  static WarehouseStatus fromJsonString(String value) {
    return WarehouseStatus.values.firstWhere(
          (e) => e.name == value,
      orElse: () => WarehouseStatus.inactive, // Fallback safety
    );
  }

  /// Returns a human-readable display name for UI purposes.
  String get displayName {
    switch (this) {
      case WarehouseStatus.active: return 'Active';
      case WarehouseStatus.inactive: return 'Inactive';
      case WarehouseStatus.maintenance: return 'Under Maintenance';
      case WarehouseStatus.closed: return 'Closed';
      case WarehouseStatus.archived: return 'Archived';
    }
  }
}