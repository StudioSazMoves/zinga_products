/// Defines the categorization of Enterprise Warehouses.
enum WarehouseType {
  mainWarehouse,
  factoryWarehouse,
  rawMaterialWarehouse,
  finishedGoodsWarehouse,
  exportWarehouse,
  wholesaleWarehouse,
  retailWarehouse,
  coldStorage,
  temporaryWarehouse,
  returnsWarehouse
}

/// Extension to handle enterprise formatting and JSON serialization.
extension WarehouseTypeExtension on WarehouseType {
  String get toJsonString => name;

  static WarehouseType fromJsonString(String value) {
    return WarehouseType.values.firstWhere(
          (e) => e.name == value,
      orElse: () => WarehouseType.mainWarehouse, // Fallback safety
    );
  }

  /// Returns a human-readable display name for UI purposes.
  String get displayName {
    switch (this) {
      case WarehouseType.mainWarehouse: return 'Main Warehouse';
      case WarehouseType.factoryWarehouse: return 'Factory Warehouse';
      case WarehouseType.rawMaterialWarehouse: return 'Raw Material Warehouse';
      case WarehouseType.finishedGoodsWarehouse: return 'Finished Goods Warehouse';
      case WarehouseType.exportWarehouse: return 'Export Warehouse';
      case WarehouseType.wholesaleWarehouse: return 'Wholesale Warehouse';
      case WarehouseType.retailWarehouse: return 'Retail Warehouse';
      case WarehouseType.coldStorage: return 'Cold Storage';
      case WarehouseType.temporaryWarehouse: return 'Temporary Warehouse';
      case WarehouseType.returnsWarehouse: return 'Returns Warehouse';
    }
  }
}