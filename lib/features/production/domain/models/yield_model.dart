// lib/features/production/domain/models/yield_model.dart

import 'package:equatable/equatable.dart';

/// Evaluates production efficiency and yield performance metrics.
class YieldModel extends Equatable {
  final String yieldId;
  final String productionOrderId;
  final double plannedQuantity;
  final double actualAcceptedQuantity;
  final double yieldPercentage;
  final String remarks;
  final DateTime calculatedDate;

  const YieldModel({
    required this.yieldId,
    required this.productionOrderId,
    required this.plannedQuantity,
    required this.actualAcceptedQuantity,
    required this.yieldPercentage,
    this.remarks = '',
    required this.calculatedDate,
  });

  factory YieldModel.calculate({
    required String yieldId,
    required String productionOrderId,
    required double plannedQuantity,
    required double actualAcceptedQuantity,
    String remarks = '',
  }) {
    double percentage = 0.0;
    if (plannedQuantity > 0) {
      percentage = (actualAcceptedQuantity / plannedQuantity) * 100;
    }
    return YieldModel(
      yieldId: yieldId,
      productionOrderId: productionOrderId,
      plannedQuantity: plannedQuantity,
      actualAcceptedQuantity: actualAcceptedQuantity,
      yieldPercentage: percentage,
      remarks: remarks,
      calculatedDate: DateTime.now(),
    );
  }

  YieldModel copyWith({
    String? yieldId,
    String? productionOrderId,
    double? plannedQuantity,
    double? actualAcceptedQuantity,
    double? yieldPercentage,
    String? remarks,
    DateTime? calculatedDate,
  }) {
    return YieldModel(
      yieldId: yieldId ?? this.yieldId,
      productionOrderId: productionOrderId ?? this.productionOrderId,
      plannedQuantity: plannedQuantity ?? this.plannedQuantity,
      actualAcceptedQuantity: actualAcceptedQuantity ?? this.actualAcceptedQuantity,
      yieldPercentage: yieldPercentage ?? this.yieldPercentage,
      remarks: remarks ?? this.remarks,
      calculatedDate: calculatedDate ?? this.calculatedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'yieldId': yieldId,
      'productionOrderId': productionOrderId,
      'plannedQuantity': plannedQuantity,
      'actualAcceptedQuantity': actualAcceptedQuantity,
      'yieldPercentage': yieldPercentage,
      'remarks': remarks,
      'calculatedDate': calculatedDate.toIso8601String(),
    };
  }

  factory YieldModel.fromJson(Map<String, dynamic> json) {
    return YieldModel(
      yieldId: json['yieldId'] as String? ?? '',
      productionOrderId: json['productionOrderId'] as String? ?? '',
      plannedQuantity: (json['plannedQuantity'] as num?)?.toDouble() ?? 0.0,
      actualAcceptedQuantity: (json['actualAcceptedQuantity'] as num?)?.toDouble() ?? 0.0,
      yieldPercentage: (json['yieldPercentage'] as num?)?.toDouble() ?? 0.0,
      remarks: json['remarks'] as String? ?? '',
      calculatedDate: json['calculatedDate'] != null ? DateTime.parse(json['calculatedDate'] as String) : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    yieldId,
    productionOrderId,
    plannedQuantity,
    actualAcceptedQuantity,
    yieldPercentage,
    remarks,
    calculatedDate,
  ];
}