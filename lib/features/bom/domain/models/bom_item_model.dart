// lib/features/bom/domain/models/bom_item_model.dart

import 'package:equatable/equatable.dart';
import 'bom_constants.dart';

/// Encapsulates individual raw material line items within a Bill of Materials.
class BomItemModel extends Equatable {
  final String rawMaterialId;
  final String materialName;
  final double quantity;
  final String unit;
  final double wastePercentage;
  final bool isOptionalMaterial;
  final String remarks;

  const BomItemModel({
    required this.rawMaterialId,
    required this.materialName,
    required this.quantity,
    this.unit = BomConstants.defaultUnit,
    this.wastePercentage = 0.0,
    this.isOptionalMaterial = false,
    this.remarks = '',
  });

  /// Computes total required quantity including manufacturing waste allowance.
  double get totalQuantityWithWaste {
    return quantity * (1 + (wastePercentage / 100));
  }

  BomItemModel copyWith({
    String? rawMaterialId,
    String? materialName,
    double? quantity,
    String? unit,
    double? wastePercentage,
    bool? isOptionalMaterial,
    String? remarks,
  }) {
    return BomItemModel(
      rawMaterialId: rawMaterialId ?? this.rawMaterialId,
      materialName: materialName ?? this.materialName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      wastePercentage: wastePercentage ?? this.wastePercentage,
      isOptionalMaterial: isOptionalMaterial ?? this.isOptionalMaterial,
      remarks: remarks ?? this.remarks,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rawMaterialId': rawMaterialId,
      'materialName': materialName,
      'quantity': quantity,
      'unit': unit,
      'wastePercentage': wastePercentage,
      'isOptionalMaterial': isOptionalMaterial,
      'remarks': remarks,
    };
  }

  factory BomItemModel.fromJson(Map<String, dynamic> json) {
    return BomItemModel(
      rawMaterialId: json['rawMaterialId'] as String? ?? '',
      materialName: json['materialName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? BomConstants.defaultUnit,
      wastePercentage: (json['wastePercentage'] as num?)?.toDouble() ?? 0.0,
      isOptionalMaterial: json['isOptionalMaterial'] as bool? ?? false,
      remarks: json['remarks'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    rawMaterialId,
    materialName,
    quantity,
    unit,
    wastePercentage,
    isOptionalMaterial,
    remarks,
  ];
}