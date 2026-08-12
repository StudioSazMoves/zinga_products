// lib/features/recipes/domain/models/ingredient_model.dart

import 'package:equatable/equatable.dart';

/// Represents an individual ingredient used in a manufacturing recipe or formula.
class IngredientModel extends Equatable {
  final String ingredientId;
  final String ingredientCode;
  final String ingredientName;
  final double requiredQuantity;
  final String unit;
  final double tolerancePercentage;
  final String remarks;

  const IngredientModel({
    required this.ingredientId,
    required this.ingredientCode,
    required this.ingredientName,
    required this.requiredQuantity,
    this.unit = 'kg',
    this.tolerancePercentage = 0.5,
    this.remarks = '',
  });

  IngredientModel copyWith({
    String? ingredientId,
    String? ingredientCode,
    String? ingredientName,
    double? requiredQuantity,
    String? unit,
    double? tolerancePercentage,
    String? remarks,
  }) {
    return IngredientModel(
      ingredientId: ingredientId ?? this.ingredientId,
      ingredientCode: ingredientCode ?? this.ingredientCode,
      ingredientName: ingredientName ?? this.ingredientName,
      requiredQuantity: requiredQuantity ?? this.requiredQuantity,
      unit: unit ?? this.unit,
      tolerancePercentage: tolerancePercentage ?? this.tolerancePercentage,
      remarks: remarks ?? this.remarks,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ingredientId': ingredientId,
      'ingredientCode': ingredientCode,
      'ingredientName': ingredientName,
      'requiredQuantity': requiredQuantity,
      'unit': unit,
      'tolerancePercentage': tolerancePercentage,
      'remarks': remarks,
    };
  }

  factory IngredientModel.fromJson(Map<String, dynamic> json) {
    return IngredientModel(
      ingredientId: json['ingredientId'] as String? ?? '',
      ingredientCode: json['ingredientCode'] as String? ?? '',
      ingredientName: json['ingredientName'] as String? ?? '',
      requiredQuantity: (json['requiredQuantity'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? 'kg',
      tolerancePercentage: (json['tolerancePercentage'] as num?)?.toDouble() ?? 0.5,
      remarks: json['remarks'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    ingredientId,
    ingredientCode,
    ingredientName,
    requiredQuantity,
    unit,
    tolerancePercentage,
    remarks,
  ];
}