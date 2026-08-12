// lib/features/production/domain/models/material_return_model.dart

import 'package:equatable/equatable.dart';

/// Represents unused or damaged raw materials returned from the production floor to the warehouse.
class MaterialReturnItemModel extends Equatable {
  final String rawMaterialId;
  final String materialName;
  final double quantityReturned;
  final bool isDamaged;
  final String unit;
  final String reason;

  const MaterialReturnItemModel({
    required this.rawMaterialId,
    required this.materialName,
    required this.quantityReturned,
    this.isDamaged = false,
    this.unit = 'kg',
    this.reason = '',
  });

  MaterialReturnItemModel copyWith({
    String? rawMaterialId,
    String? materialName,
    double? quantityReturned,
    bool? isDamaged,
    String? unit,
    String? reason,
  }) {
    return MaterialReturnItemModel(
      rawMaterialId: rawMaterialId ?? this.rawMaterialId,
      materialName: materialName ?? this.materialName,
      quantityReturned: quantityReturned ?? this.quantityReturned,
      isDamaged: isDamaged ?? this.isDamaged,
      unit: unit ?? this.unit,
      reason: reason ?? this.reason,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rawMaterialId': rawMaterialId,
      'materialName': materialName,
      'quantityReturned': quantityReturned,
      'isDamaged': isDamaged,
      'unit': unit,
      'reason': reason,
    };
  }

  factory MaterialReturnItemModel.fromJson(Map<String, dynamic> json) {
    return MaterialReturnItemModel(
      rawMaterialId: json['rawMaterialId'] as String? ?? '',
      materialName: json['materialName'] as String? ?? '',
      quantityReturned: (json['quantityReturned'] as num?)?.toDouble() ?? 0.0,
      isDamaged: json['isDamaged'] as bool? ?? false,
      unit: json['unit'] as String? ?? 'kg',
      reason: json['reason'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    rawMaterialId,
    materialName,
    quantityReturned,
    isDamaged,
    unit,
    reason,
  ];
}

class MaterialReturnModel extends Equatable {
  final String returnId;
  final String productionOrderId;
  final String warehouseId;
  final List<MaterialReturnItemModel> items;
  final String returnedBy;
  final String acceptedBy;
  final DateTime returnDate;
  final String notes;

  const MaterialReturnModel({
    required this.returnId,
    required this.productionOrderId,
    required this.warehouseId,
    required this.items,
    required this.returnedBy,
    required this.acceptedBy,
    required this.returnDate,
    this.notes = '',
  });

  MaterialReturnModel copyWith({
    String? returnId,
    String? productionOrderId,
    String? warehouseId,
    List<MaterialReturnItemModel>? items,
    String? returnedBy,
    String? acceptedBy,
    DateTime? returnDate,
    String? notes,
  }) {
    return MaterialReturnModel(
      returnId: returnId ?? this.returnId,
      productionOrderId: productionOrderId ?? this.productionOrderId,
      warehouseId: warehouseId ?? this.warehouseId,
      items: items ?? this.items,
      returnedBy: returnedBy ?? this.returnedBy,
      acceptedBy: acceptedBy ?? this.acceptedBy,
      returnDate: returnDate ?? this.returnDate,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'returnId': returnId,
      'productionOrderId': productionOrderId,
      'warehouseId': warehouseId,
      'items': items.map((i) => i.toJson()).toList(),
      'returnedBy': returnedBy,
      'acceptedBy': acceptedBy,
      'returnDate': returnDate.toIso8601String(),
      'notes': notes,
    };
  }

  factory MaterialReturnModel.fromJson(Map<String, dynamic> json) {
    return MaterialReturnModel(
      returnId: json['returnId'] as String? ?? '',
      productionOrderId: json['productionOrderId'] as String? ?? '',
      warehouseId: json['warehouseId'] as String? ?? '',
      items: (json['items'] as List<dynamic>?)
          ?.map((i) => MaterialReturnItemModel.fromJson(i as Map<String, dynamic>))
          .toList() ??
          [],
      returnedBy: json['returnedBy'] as String? ?? '',
      acceptedBy: json['acceptedBy'] as String? ?? '',
      returnDate: json['returnDate'] != null ? DateTime.parse(json['returnDate'] as String) : DateTime.now(),
      notes: json['notes'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    returnId,
    productionOrderId,
    warehouseId,
    items,
    returnedBy,
    acceptedBy,
    returnDate,
    notes,
  ];
}