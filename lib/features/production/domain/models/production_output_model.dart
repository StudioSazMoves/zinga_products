// lib/features/production/domain/models/production_output_model.dart

import 'package:equatable/equatable.dart';
import 'quality_result_model.dart';

/// Encapsulates total production output including accepted and rejected quantities.
class ProductionOutputModel extends Equatable {
  final String outputId;
  final String productionOrderId;
  final double totalProducedQuantity;
  final QualityResultModel qualityResult;
  final String unit;
  final DateTime recordedDate;

  const ProductionOutputModel({
    required this.outputId,
    required this.productionOrderId,
    required this.totalProducedQuantity,
    required this.qualityResult,
    this.unit = 'units',
    required this.recordedDate,
  });

  ProductionOutputModel copyWith({
    String? outputId,
    String? productionOrderId,
    double? totalProducedQuantity,
    QualityResultModel? qualityResult,
    String? unit,
    DateTime? recordedDate,
  }) {
    return ProductionOutputModel(
      outputId: outputId ?? this.outputId,
      productionOrderId: productionOrderId ?? this.productionOrderId,
      totalProducedQuantity: totalProducedQuantity ?? this.totalProducedQuantity,
      qualityResult: qualityResult ?? this.qualityResult,
      unit: unit ?? this.unit,
      recordedDate: recordedDate ?? this.recordedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'outputId': outputId,
      'productionOrderId': productionOrderId,
      'totalProducedQuantity': totalProducedQuantity,
      'qualityResult': qualityResult.toJson(),
      'unit': unit,
      'recordedDate': recordedDate.toIso8601String(),
    };
  }

  factory ProductionOutputModel.fromJson(Map<String, dynamic> json) {
    return ProductionOutputModel(
      outputId: json['outputId'] as String? ?? '',
      productionOrderId: json['productionOrderId'] as String? ?? '',
      totalProducedQuantity: (json['totalProducedQuantity'] as num?)?.toDouble() ?? 0.0,
      qualityResult: json['qualityResult'] != null
          ? QualityResultModel.fromJson(json['qualityResult'] as Map<String, dynamic>)
          : QualityResultModel(
        inspectionId: '',
        batchNumber: '',
        acceptedQuantity: 0.0,
        rejectedQuantity: 0.0,
        inspectionStatus: 'Pending',
        inspectorName: '',
        inspectionDate: DateTime.now(),
      ),
      unit: json['unit'] as String? ?? 'units',
      recordedDate: json['recordedDate'] != null ? DateTime.parse(json['recordedDate'] as String) : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    outputId,
    productionOrderId,
    totalProducedQuantity,
    qualityResult,
    unit,
    recordedDate,
  ];
}