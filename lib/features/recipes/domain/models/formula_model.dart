// lib/features/recipes/domain/models/formula_model.dart

import 'package:equatable/equatable.dart';
import 'ingredient_model.dart';

/// Represents the precise chemical or botanical formula composition.
class FormulaModel extends Equatable {
  final String formulaId;
  final String formulaCode;
  final String formulaName;
  final String version;
  final List<IngredientModel> ingredients;
  final double totalBatchWeight;
  final String unit;
  final String activeCompoundsNotes;

  const FormulaModel({
    required this.formulaId,
    required this.formulaCode,
    required this.formulaName,
    required this.version,
    required this.ingredients,
    required this.totalBatchWeight,
    this.unit = 'kg',
    this.activeCompoundsNotes = '',
  });

  FormulaModel copyWith({
    String? formulaId,
    String? formulaCode,
    String? formulaName,
    String? version,
    List<IngredientModel>? ingredients,
    double? totalBatchWeight,
    String? unit,
    String? activeCompoundsNotes,
  }) {
    return FormulaModel(
      formulaId: formulaId ?? this.formulaId,
      formulaCode: formulaCode ?? this.formulaCode,
      formulaName: formulaName ?? this.formulaName,
      version: version ?? this.version,
      ingredients: ingredients ?? this.ingredients,
      totalBatchWeight: totalBatchWeight ?? this.totalBatchWeight,
      unit: unit ?? this.unit,
      activeCompoundsNotes: activeCompoundsNotes ?? this.activeCompoundsNotes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'formulaId': formulaId,
      'formulaCode': formulaCode,
      'formulaName': formulaName,
      'version': version,
      'ingredients': ingredients.map((i) => i.toJson()).toList(),
      'totalBatchWeight': totalBatchWeight,
      'unit': unit,
      'activeCompoundsNotes': activeCompoundsNotes,
    };
  }

  factory FormulaModel.fromJson(Map<String, dynamic> json) {
    return FormulaModel(
      formulaId: json['formulaId'] as String? ?? '',
      formulaCode: json['formulaCode'] as String? ?? '',
      formulaName: json['formulaName'] as String? ?? '',
      version: json['version'] as String? ?? '1.0.0',
      ingredients: (json['ingredients'] as List<dynamic>?)
          ?.map((i) => IngredientModel.fromJson(i as Map<String, dynamic>))
          .toList() ??
          [],
      totalBatchWeight: (json['totalBatchWeight'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? 'kg',
      activeCompoundsNotes: json['activeCompoundsNotes'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    formulaId,
    formulaCode,
    formulaName,
    version,
    ingredients,
    totalBatchWeight,
    unit,
    activeCompoundsNotes,
  ];
}