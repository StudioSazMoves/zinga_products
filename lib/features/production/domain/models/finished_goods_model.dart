// lib/features/production/domain/models/finished_goods_model.dart

import 'package:equatable/equatable.dart';

/// Represents finished goods produced from a manufacturing order.
class FinishedGoodsModel extends Equatable {
  final String finishedGoodsId;
  final String batchNumber;
  final String productId;
  final String productName;
  final double quantity;
  final String unit;
  final DateTime manufacturingDate;
  final DateTime expiryDate;
  final String warehouseId;
  final String createdBy;

  const FinishedGoodsModel({
    required this.finishedGoodsId,
    required this.batchNumber,
    required this.productId,
    required this.productName,
    required this.quantity,
    this.unit = 'units',
    required this.manufacturingDate,
    required this.expiryDate,
    required this.warehouseId,
    required this.createdBy,
  });

  FinishedGoodsModel copyWith({
    String? finishedGoodsId,
    String? batchNumber,
    String? productId,
    String? productName,
    double? quantity,
    String? unit,
    DateTime? manufacturingDate,
    DateTime? expiryDate,
    String? warehouseId,
    String? createdBy,
  }) {
    return FinishedGoodsModel(
      finishedGoodsId: finishedGoodsId ?? this.finishedGoodsId,
      batchNumber: batchNumber ?? this.batchNumber,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      manufacturingDate: manufacturingDate ?? this.manufacturingDate,
      expiryDate: expiryDate ?? this.expiryDate,
      warehouseId: warehouseId ?? this.warehouseId,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'finishedGoodsId': finishedGoodsId,
      'batchNumber': batchNumber,
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unit': unit,
      'manufacturingDate': manufacturingDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'warehouseId': warehouseId,
      'createdBy': createdBy,
    };
  }

  factory FinishedGoodsModel.fromJson(Map<String, dynamic> json) {
    return FinishedGoodsModel(
      finishedGoodsId: json['finishedGoodsId'] as String? ?? '',
      batchNumber: json['batchNumber'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? 'units',
      manufacturingDate: json['manufacturingDate'] != null ? DateTime.parse(json['manufacturingDate'] as String) : DateTime.now(),
      expiryDate: json['expiryDate'] != null ? DateTime.parse(json['expiryDate'] as String) : DateTime.now().add(const Duration(days: 365)),
      warehouseId: json['warehouseId'] as String? ?? '',
      createdBy: json['createdBy'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    finishedGoodsId,
    batchNumber,
    productId,
    productName,
    quantity,
    unit,
    manufacturingDate,
    expiryDate,
    warehouseId,
    createdBy,
  ];
}