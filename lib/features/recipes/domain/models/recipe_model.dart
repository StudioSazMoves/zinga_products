// lib/features/recipes/domain/models/recipe_model.dart

import 'package:equatable/equatable.dart';
import 'formula_model.dart';
import 'recipe_step_model.dart';

/// Master Enterprise Recipe Model for ZINGA PRODUCTS Herbal Manufacturing.
class RecipeModel extends Equatable {
  final String recipeId;
  final String recipeCode;
  final String recipeName;
  final String version;
  final String productId;
  final String productName;
  final FormulaModel formula;
  final List<RecipeStepModel> steps;
  final double estimatedYieldQuantity;
  final String yieldUnit;
  final List<String> qualityParameters;
  final String description;
  final bool isActive;
  final String createdBy;
  final DateTime createdDate;
  final DateTime? updatedDate;

  const RecipeModel({
    required this.recipeId,
    required this.recipeCode,
    required this.recipeName,
    required this.version,
    required this.productId,
    required this.productName,
    required this.formula,
    required this.steps,
    required this.estimatedYieldQuantity,
    this.yieldUnit = 'units',
    this.qualityParameters = const [],
    this.description = '',
    this.isActive = true,
    required this.createdBy,
    required this.createdDate,
    this.updatedDate,
  });

  RecipeModel copyWith({
    String? recipeId,
    String? recipeCode,
    String? recipeName,
    String? version,
    String? productId,
    String? productName,
    FormulaModel? formula,
    List<RecipeStepModel>? steps,
    double? estimatedYieldQuantity,
    String? yieldUnit,
    List<String>? qualityParameters,
    String? description,
    bool? isActive,
    String? createdBy,
    DateTime? createdDate,
    DateTime? updatedDate,
  }) {
    return RecipeModel(
      recipeId: recipeId ?? this.recipeId,
      recipeCode: recipeCode ?? this.recipeCode,
      recipeName: recipeName ?? this.recipeName,
      version: version ?? this.version,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      formula: formula ?? this.formula,
      steps: steps ?? this.steps,
      estimatedYieldQuantity: estimatedYieldQuantity ?? this.estimatedYieldQuantity,
      yieldUnit: yieldUnit ?? this.yieldUnit,
      qualityParameters: qualityParameters ?? this.qualityParameters,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdBy: createdBy ?? this.createdBy,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recipeId': recipeId,
      'recipeCode': recipeCode,
      'recipeName': recipeName,
      'version': version,
      'productId': productId,
      'productName': productName,
      'formula': formula.toJson(),
      'steps': steps.map((s) => s.toJson()).toList(),
      'estimatedYieldQuantity': estimatedYieldQuantity,
      'yieldUnit': yieldUnit,
      'qualityParameters': qualityParameters,
      'description': description,
      'isActive': isActive,
      'createdBy': createdBy,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
    };
  }

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      recipeId: json['recipeId'] as String? ?? '',
      recipeCode: json['recipeCode'] as String? ?? '',
      recipeName: json['recipeName'] as String? ?? '',
      version: json['version'] as String? ?? '1.0.0',
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      formula: json['formula'] != null
          ? FormulaModel.fromJson(json['formula'] as Map<String, dynamic>)
          : FormulaModel(formulaId: '', formulaCode: '', formulaName: '', version: '1.0.0', ingredients: const [], totalBatchWeight: 0.0),
      steps: (json['steps'] as List<dynamic>?)
          ?.map((s) => RecipeStepModel.fromJson(s as Map<String, dynamic>))
          .toList() ??
          [],
      estimatedYieldQuantity: (json['estimatedYieldQuantity'] as num?)?.toDouble() ?? 0.0,
      yieldUnit: json['yieldUnit'] as String? ?? 'units',
      qualityParameters: (json['qualityParameters'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      description: json['description'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
      createdBy: json['createdBy'] as String? ?? '',
      createdDate: json['createdDate'] != null ? DateTime.parse(json['createdDate'] as String) : DateTime.now(),
      updatedDate: json['updatedDate'] != null ? DateTime.parse(json['updatedDate'] as String) : null,
    );
  }

  @override
  List<Object?> get props => [
    recipeId,
    recipeCode,
    recipeName,
    version,
    productId,
    productName,
    formula,
    steps,
    estimatedYieldQuantity,
    yieldUnit,
    qualityParameters,
    description,
    isActive,
    createdBy,
    createdDate,
    updatedDate,
  ];
}