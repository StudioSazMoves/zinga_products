// lib/features/production/domain/models/production_batch_model.dart

import 'package:equatable/equatable.dart';

/// Represents a production batch with FIFO/FEFO expiry compliance.
class ProductionBatchModel extends Equatable {
  final String batchId;
  final String batchNumber;
  final String productId;
  final String productName;
  final double quantity;
  final String unit;
  final DateTime manufacturingDate;
  final DateTime expiryDate;
  final String warehouseId;
  final String status; // e.g., Active, Quarantined, Recalled, Depleted
  final String createdBy;

  const ProductionBatchModel({
    required this.batchId,
    required this.batchNumber,
    required this.productId,
    required this.productName,
    required this.quantity,
    this.unit = 'units',
    required this.manufacturingDate,
    required this.expiryDate,
    required this.warehouseId,
    this.status = 'Active',
    required this.createdBy,
  });

  bool get isExpired => DateTime.now().isAfter(expiryDate);

  ProductionBatchModel copyWith({
    String? batchId,
    String? batchNumber,
    String? productId,
    String? productName,
    double? quantity,
    String? unit,
    DateTime? manufacturingDate,
    DateTime? expiryDate,
    String? warehouseId,
    String? status,
    String? createdBy,
  }) {
    return ProductionBatchModel(
      batchId: batchId ?? this.batchId,
      batchNumber: batchNumber ?? this.batchNumber,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      manufacturingDate: manufacturingDate ?? this.manufacturingDate,
      expiryDate: expiryDate ?? this.expiryDate,
      warehouseId: warehouseId ?? this.warehouseId,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'batchId': batchId,
      'batchNumber': batchNumber,
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unit': unit,
      'manufacturingDate': manufacturingDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'warehouseId': warehouseId,
      'status': status,
      'createdBy': createdBy,
    };
  }

  factory ProductionBatchModel.fromJson(Map<String, dynamic> json) {
    return ProductionBatchModel(
      batchId: json['batchId'] as String? ?? '',
      batchNumber: json['batchNumber'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? 'units',
      manufacturingDate: json['manufacturingDate'] != null ? DateTime.parse(json['manufacturingDate'] as String) : DateTime.now(),
      expiryDate: json['expiryDate'] != null ? DateTime.parse(json['expiryDate'] as String) : DateTime.now().add(const Duration(days: 365)),
      warehouseId: json['warehouseId'] as String? ?? '',
      status: json['status'] as String? ?? 'Active',
      createdBy: json['createdBy'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    batchId,
    batchNumber,
    productId,
    productName,
    quantity,
    unit,
    manufacturingDate,
    expiryDate,
    warehouseId,
    status,
    createdBy,
  ];
}