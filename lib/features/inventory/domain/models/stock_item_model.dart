import 'package:equatable/equatable.dart';

/// Represents the current stock snapshot of a specific product in a specific warehouse.
/// Designed for Multi-Warehouse scaling.
class StockItemModel extends Equatable {
  final String id;
  final String productId;
  final String warehouseId; // Multi-Warehouse Support
  final String sku;
  final String? batchNumber;

  // Stock Quantities
  final double quantityAvailable;
  final double quantityReserved;
  final double quantityDamaged;
  final double quantityReturned;

  // Thresholds
  final double minStockLevel;
  final double maxStockLevel;
  final double reorderPoint;

  final DateTime lastUpdated;
  final String updatedBy;

  const StockItemModel({
    required this.id,
    required this.productId,
    required this.warehouseId,
    required this.sku,
    this.batchNumber,
    this.quantityAvailable = 0.0,
    this.quantityReserved = 0.0,
    this.quantityDamaged = 0.0,
    this.quantityReturned = 0.0,
    this.minStockLevel = 0.0,
    this.maxStockLevel = 0.0,
    this.reorderPoint = 0.0,
    required this.lastUpdated,
    required this.updatedBy,
  });

  StockItemModel copyWith({
    String? id,
    String? productId,
    String? warehouseId,
    String? sku,
    String? batchNumber,
    double? quantityAvailable,
    double? quantityReserved,
    double? quantityDamaged,
    double? quantityReturned,
    double? minStockLevel,
    double? maxStockLevel,
    double? reorderPoint,
    DateTime? lastUpdated,
    String? updatedBy,
  }) {
    return StockItemModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      warehouseId: warehouseId ?? this.warehouseId,
      sku: sku ?? this.sku,
      batchNumber: batchNumber ?? this.batchNumber,
      quantityAvailable: quantityAvailable ?? this.quantityAvailable,
      quantityReserved: quantityReserved ?? this.quantityReserved,
      quantityDamaged: quantityDamaged ?? this.quantityDamaged,
      quantityReturned: quantityReturned ?? this.quantityReturned,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      maxStockLevel: maxStockLevel ?? this.maxStockLevel,
      reorderPoint: reorderPoint ?? this.reorderPoint,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  factory StockItemModel.fromJson(Map<String, dynamic> json) {
    return StockItemModel(
      id: json['id'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      warehouseId: json['warehouseId'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      batchNumber: json['batchNumber'] as String?,
      quantityAvailable: (json['quantityAvailable'] as num?)?.toDouble() ?? 0.0,
      quantityReserved: (json['quantityReserved'] as num?)?.toDouble() ?? 0.0,
      quantityDamaged: (json['quantityDamaged'] as num?)?.toDouble() ?? 0.0,
      quantityReturned: (json['quantityReturned'] as num?)?.toDouble() ?? 0.0,
      minStockLevel: (json['minStockLevel'] as num?)?.toDouble() ?? 0.0,
      maxStockLevel: (json['maxStockLevel'] as num?)?.toDouble() ?? 0.0,
      reorderPoint: (json['reorderPoint'] as num?)?.toDouble() ?? 0.0,
      lastUpdated: json['lastUpdated'] != null ? DateTime.parse(json['lastUpdated'] as String) : DateTime.now(),
      updatedBy: json['updatedBy'] as String? ?? 'SYSTEM',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'warehouseId': warehouseId,
      'sku': sku,
      'batchNumber': batchNumber,
      'quantityAvailable': quantityAvailable,
      'quantityReserved': quantityReserved,
      'quantityDamaged': quantityDamaged,
      'quantityReturned': quantityReturned,
      'minStockLevel': minStockLevel,
      'maxStockLevel': maxStockLevel,
      'reorderPoint': reorderPoint,
      'lastUpdated': lastUpdated.toIso8601String(),
      'updatedBy': updatedBy,
    };
  }

  @override
  List<Object?> get props => [
    id, productId, warehouseId, sku, batchNumber,
    quantityAvailable, quantityReserved, quantityDamaged,
    quantityReturned, minStockLevel, maxStockLevel,
    reorderPoint, lastUpdated, updatedBy
  ];
}