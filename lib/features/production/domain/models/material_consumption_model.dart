// lib/features/production/domain/models/material_consumption_model.dart

import 'package:equatable/equatable.dart';
import 'material_waste_type.dart';

/// Encapsulates raw material consumption, waste, and shrinkage metrics during manufacturing.
class MaterialConsumptionModel extends Equatable {
  final String consumptionId;
  final String rawMaterialId;
  final String materialName;
  final double quantityIssued;
  final double quantityConsumed;
  final double quantityWasted;
  final MaterialWasteType wasteType;
  final String unit;
  final String remarks;

  const MaterialConsumptionModel({
    required this.consumptionId,
    required this.rawMaterialId,
    required this.materialName,
    required this.quantityIssued,
    required this.quantityConsumed,
    this.quantityWasted = 0.0,
    this.wasteType = MaterialWasteType.processWaste,
    this.unit = 'kg',
    this.remarks = '',
  });

  double get totalAccountedQuantity => quantityConsumed + quantityWasted;

  MaterialConsumptionModel copyWith({
    String? consumptionId,
    String? rawMaterialId,
    String? materialName,
    double? quantityIssued,
    double? quantityConsumed,
    double? quantityWasted,
    MaterialWasteType? wasteType,
    String? unit,
    String? remarks,
  }) {
    return MaterialConsumptionModel(
      consumptionId: consumptionId ?? this.consumptionId,
      rawMaterialId: rawMaterialId ?? this.rawMaterialId,
      materialName: materialName ?? this.materialName,
      quantityIssued: quantityIssued ?? this.quantityIssued,
      quantityConsumed: quantityConsumed ?? this.quantityConsumed,
      quantityWasted: quantityWasted ?? this.quantityWasted,
      wasteType: wasteType ?? this.wasteType,
      unit: unit ?? this.unit,
      remarks: remarks ?? this.remarks,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'consumptionId': consumptionId,
      'rawMaterialId': rawMaterialId,
      'materialName': materialName,
      'quantityIssued': quantityIssued,
      'quantityConsumed': quantityConsumed,
      'quantityWasted': quantityWasted,
      'wasteType': wasteType.toJson(),
      'unit': unit,
      'remarks': remarks,
    };
  }

  factory MaterialConsumptionModel.fromJson(Map<String, dynamic> json) {
    return MaterialConsumptionModel(
      consumptionId: json['consumptionId'] as String? ?? '',
      rawMaterialId: json['rawMaterialId'] as String? ?? '',
      materialName: json['materialName'] as String? ?? '',
      quantityIssued: (json['quantityIssued'] as num?)?.toDouble() ?? 0.0,
      quantityConsumed: (json['quantityConsumed'] as num?)?.toDouble() ?? 0.0,
      quantityWasted: (json['quantityWasted'] as num?)?.toDouble() ?? 0.0,
      wasteType: json['wasteType'] != null ? MaterialWasteType.fromJson(json['wasteType'] as String) : MaterialWasteType.processWaste,
      unit: json['unit'] as String? ?? 'kg',
      remarks: json['remarks'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    consumptionId,
    rawMaterialId,
    materialName,
    quantityIssued,
    quantityConsumed,
    quantityWasted,
    wasteType,
    unit,
    remarks,
  ];
}